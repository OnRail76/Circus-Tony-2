; level.asm - fase: carga, camara cooperativa, columnas, colisiones con el mapa, apariciones

CAM_MAX     equ (LV_W-32)*8
GROUND_Y    equ 16+18*8-1           ; y de los pies sobre la pista (159)
blk_tile    equ LV_BLK_TILE
blk_cls     equ LV_BLK_CLS
blk_attr    equ LV_BLK_ATTR
lv_coladdr  equ LV_COLADDR
lv_pal      equ LV_HDR
lv_ntiles   equ LV_HDR+16
lv_cps      equ LV_HDR+32
lv_boss_col equ LV_HDR+48
lv_boss_row equ LV_HDR+49
lv_boss_w   equ LV_HDR+50
lv_boss_h   equ LV_HDR+51
lv_autoscroll equ LV_HDR+52
lv_sweep_row equ LV_HDR+53
lv_anim_n   equ LV_HDR+54
lv_boss_late equ LV_HDR+55
lv_boss_nt  equ LV_HDR+56
lv_boss_src equ LV_HDR+58
lv_boss_base equ LV_HDR+60
lv_boss_pose equ LV_HDR+64
lv_pose_addr equ LV_HDR+62  ; direccion de la tabla de poses (cabecera o detras de los tiles)
bgtiles     equ LV_TILES

; ================================================================== inicio / reinicio desde el punto de control
play_init:
    call display_off
    xor a
    ld (vbl_mode),a
    ld (paused),a
    ld (cam_lock),a
    ld (arena_lock),a
    ld (mini_left),a
    ld (warn_t),a
    ld (quake_t),a
    ld (hud_dirty),a
    call snd_stop
    call page_level
    ld a,$66                ; columna izquierda oculta, 2 filas superiores fijas
    ld b,0
    call vdp_reg
    ld hl,(lv_ntiles)
    add hl,hl
    add hl,hl
    add hl,hl
    add hl,hl
    add hl,hl
    ld b,h
    ld c,l
    ld hl,bgtiles
    ld de,0
    call load_vram
    ld hl,font_game
    ld de,FONT_BASE*32
    ld bc,FONT_COUNT*32
    call load_vram
    ld hl,sprites_bin
    ld de,VRAM_SPR+SPR_STATIC_FIRST*32
    ld bc,SPR_STATIC_COUNT*32
    call load_vram
    call load_sprset
    call act_defs_init
    ; camara forzada y tiles animados del acto
    ld a,(lv_autoscroll)
    ld (scroll_spd),a
    xor a
    ld (cam_frac),a
    ld (anim_turn),a
    ld a,(lv_anim_n)
    ld (anim_n),a
    ld hl,anim_cnt
    ld b,20
.az:
    ld (hl),0
    inc hl
    djnz .az
    ld hl,0
    ld (font_ofs),hl
    xor a
    ld (text_attr),a
    ld hl,pal_spr
    call pal_spr_to_buf
    ld hl,lv_pal
    call pal_bg_to_buf
    ; color 0 de los sprites = fondo de la arena (se ve tras los jefes dibujados con tiles)
    ld a,(LV_HDR+44)
    ld e,a
    ld d,0
    ld hl,lv_pal
    add hl,de
    ld a,(hl)
    ld (pal_buf+16),a
    call upload_pal
    call reset_objects
    ; camara en el punto de control
    ld a,(checkpoint)
    ld l,a
    ld h,0
    add hl,hl
    add hl,hl
    add hl,hl
    ld (camx),hl
    call set_scroll
    call cam_col
    ld (last_lcol),a
    call spawn_seek
    ; jugadores
    ld ix,plr_base
    ld c,40
    call player_place
    ld ix,plr2_base
    ld c,64
    call player_place
    call draw_full_screen
    call hud_draw_all
    call hide_sprites
    call upload_sat
    xor a
    ld (col_pending),a
    ld (patch_n),a
    ld hl,0
    ld (hero_up),hl
    ld (msg_timer),hl
    ld e,6
    call lv_getw
    call show_msg
    ld e,1
    call lv_get
    call snd_play
    ld a,(scroll_x)
    ld b,8
    call vdp_reg
    ld a,1
    ld (vbl_mode),a
    jp display_on

; page_level: pagina el banco de la fase actual en el slot 2
page_level:
    call lv_select
    ld e,0
    call lv_get
    ld (cur_bank),a
    ld ($FFFF),a
    ret

; load_sprset: sube a VRAM los sprites propios del acto (banco SPRSET_BANK)
load_sprset:
    ld e,3
    call lv_get
    add a,a
    add a,a
    ld e,a
    ld d,0
    ld hl,sprset_tbl
    add hl,de
    ld e,(hl)
    inc hl
    ld d,(hl)
    inc hl
    inc hl
    ld a,(hl)           ; banco
    ld (tmp1),a
    dec hl
    ld a,(hl)           ; tiles (< 256)
    ex de,hl
    ld e,a
    ld d,0
    ex de,hl
    add hl,hl
    add hl,hl
    add hl,hl
    add hl,hl
    add hl,hl
    ld b,h
    ld c,l              ; bytes
    ex de,hl            ; HL = origen
    ld a,(tmp1)
    ld ($FFFF),a
    ld de,VRAM_SPR+SPR_ACT_BASE*32
    call load_vram
    ld a,(cur_bank)
    ld ($FFFF),a
    ret

; anim_vbl (VBlank): avanza los tiles animados; como mucho 3 subidas por fotograma
anim_vbl:
    ld a,(anim_n)
    or a
    ret z
    ld b,a
    ld c,3              ; subidas permitidas
    ld ix,LV_HDR+416
    ld hl,anim_cnt
    ld de,anim_frm
.lp:
    ld a,(hl)
    inc a
    cp (ix+2)
    jr c,.keep
    ld a,c
    or a
    jr z,.nx            ; sin presupuesto: espera
    dec c
    ; siguiente fotograma
    ld a,(de)
    inc a
    cp (ix+1)
    jr c,.f
    xor a
.f:
    ld (de),a
    push bc
    push de
    push hl
    ; origen = direccion + fotograma*32
    ld l,a
    ld h,0
    add hl,hl
    add hl,hl
    add hl,hl
    add hl,hl
    add hl,hl
    ld e,(ix+4)
    ld d,(ix+5)
    add hl,de
    push hl
    ; destino = tile*32
    ld l,(ix+0)
    ld h,0
    add hl,hl
    add hl,hl
    add hl,hl
    add hl,hl
    add hl,hl
    call vram_wr
    pop hl
    ld a,32
    call fast_out
    pop hl
    pop de
    pop bc
    xor a
.keep:
    ld (hl),a
.nx:
    inc hl
    inc de
    push de
    ld de,8
    add ix,de
    pop de
    djnz .lp
    ret

; reset_objects: vacia balas, entidades, efectos y jefe
reset_objects:
    call eb_clear
    ld hl,pb_base
    ld de,pb_base+1
    ld bc,fx_base+FX_N*FX_SZ-pb_base-1
    ld (hl),0
    ldir
    ld hl,boss_state
    ld de,boss_state+1
    ld bc,boss_rows_dirty-boss_state
    ld (hl),0
    ldir
    ret

; spawn_seek: salta las apariciones anteriores al punto de control
spawn_seek:
    ld hl,LV_SPAWNS
    ld a,(checkpoint)
    ld c,a
.lp:
    ld a,(hl)
    cp 255
    jr z,.x
    cp c
    jr nc,.x
    ; plataformas y trapecios que siguen a la vista desde el punto de control: se crean igualmente
    push hl
    push bc
    inc hl
    ld a,(hl)
    cp T_PLAT
    jr z,.st
    cp T_TRAP
    jr nz,.sk
.st:
    inc hl
    ld e,(hl)
    inc hl
    ld d,(hl)
    ex de,hl
    srl h
    rr l
    srl h
    rr l
    srl h
    rr l                ; columna del objeto
    ld a,l
    inc a
    inc a
    cp c
    jr c,.sk            ; quedo atras
    pop bc
    pop hl
    push hl
    push bc
    call spawn_entry
.sk:
    pop bc
    pop hl
    ld de,6
    add hl,de
    jr .lp
.x:
    ld (spawn_ptr),hl
    ret

; ================================================================== camara
; cam_col: A = camx >> 3
cam_col:
    ld hl,(camx)
    ld a,l
    srl h
    rra
    srl h
    rra
    srl h
    rra
    ret

set_scroll:
    ld a,(camx)
    neg
    ld (scroll_x),a
    ret

; camera_update: la camara sigue al jugador mas adelantado sin dejar atras al rezagado.
; Solo avanza (2 px por fotograma como mucho).
camera_update:
    ld a,(arena_lock)
    or a
    jp nz,arena_quake
    ld a,(scroll_spd)
    or a
    jr z,.follow
    ; camara forzada: avanza sola (salvo con el minijefe) y empuja a los rezagados
    ld a,(cam_lock)
    or a
    ret nz
    ld a,(scroll_spd)
    ld hl,cam_frac
    add a,(hl)
    ld (hl),a
    ret nc
    ld hl,(camx)
    ld de,CAM_MAX
    or a
    sbc hl,de
    ret nc
    ld hl,(camx)
    inc hl
    ld (camx),hl
    call set_scroll
    ld ix,plr_base
    call cam_push
    ld ix,plr2_base
    call cam_push
    ld hl,1
    ld de,(camx)
    jr .moved
.follow:
    ; max y min de x de los jugadores activos
    ld de,0             ; max
    ld bc,$FFFF         ; min
    ld ix,plr_base
    call .mm
    ld ix,plr2_base
    call .mm
    ld a,d
    or e
    ret z               ; nadie activo: la camara espera
    ; objetivo = max - 120
    ld hl,-120
    add hl,de
    jr c,.t1
    ld hl,0
.t1:
    ; no dejar al rezagado a menos de 16 px del borde: objetivo <= min - 16
    push hl
    ld h,b
    ld l,c
    ld de,-16
    add hl,de
    jr c,.t2
    ld hl,0
.t2:
    ex de,hl            ; de = min - 16
    pop hl
    call min_hl_de
    ; limite del minijefe
    ld a,(cam_lock)
    or a
    jr z,.nl
    ld de,(cam_target)
    call min_hl_de
.nl:
    ld de,CAM_MAX
    call min_hl_de
    ; solo avanza y como mucho 2 px
    ld de,(camx)
    or a
    sbc hl,de
    ret c
    ret z
    ld a,h
    or a
    jr nz,.two
    ld a,l
    cp 3
    jr c,.ok
.two:
    ld hl,2
.ok:
    add hl,de
    ld (camx),hl
    call set_scroll
.moved:
    ; columna nueva por la derecha
    call cam_col
    ld b,a
    ld a,(last_lcol)
    cp b
    jr z,.arena
    ld a,b
    ld (last_lcol),a
    add a,32
    call fill_col
.arena:
    ; arena del jefe
    ld hl,(camx)
    ld de,CAM_MAX
    or a
    sbc hl,de
    ret nz
    jp boss_start
.mm:
    ld a,(ix+P_ON)
    or a
    ret z
    ld a,(ix+P_ST)
    or a
    ret nz
    ld l,(ix+P_XL)
    ld h,(ix+P_XH)
    push hl
    or a
    sbc hl,de
    pop hl
    jr c,.nmax
    ld d,h
    ld e,l
.nmax:
    push hl
    or a
    sbc hl,bc
    pop hl
    ret nc
    ld b,h
    ld c,l
    ret

; cam_push: IX = jugador; el borde izquierdo de la camara forzada le empuja (si una pared se lo
; impide, cae aplastado)
cam_push:
    ld a,(ix+P_ON)
    or a
    ret z
    ld a,(ix+P_ST)
    or a
    ret nz
    ld hl,(camx)
    ld de,10
    add hl,de
    ld e,(ix+P_XL)
    ld d,(ix+P_XH)
    ex de,hl
    or a
    sbc hl,de
    ret nc              ; ya esta dentro
    ld (ix+P_XL),e
    ld (ix+P_XH),d
    ex de,hl
    ld de,4
    add hl,de
    ld a,(ix+P_Y)
    sub 9
    call get_cls
    cp C_SOLID
    ret nz
    jp player_die

; min_hl_de: HL = min(HL, DE) sin signo
min_hl_de:
    push hl
    or a
    sbc hl,de
    pop hl
    ret c
    ex de,hl
    ret

; temblor durante el combate y la muerte del jefe (scroll vertical)
arena_quake:
    ld a,(quake_t)
    or a
    jr z,.z
    dec a
    ld (quake_t),a
    and 2
.z:
    ld b,9
    jp vdp_reg

; ================================================================== columnas
; fill_col: A = columna del mundo -> col_buf/col_attr y col_pending
fill_col:
    ld c,a
    and 31
    inc a
    ld (col_pending),a
    ld l,c
    ld h,0
    add hl,hl
    ld de,lv_coladdr
    add hl,de
    ld e,(hl)
    inc hl
    ld d,(hl)
    ld hl,col_buf
    ld b,22
.lp:
    ld a,(de)
    inc de
    push de
    ld e,a
    ld d,blk_tile>>8
    ld a,(de)
    ld (hl),a
    ld d,blk_attr>>8
    ld a,(de)
    push hl
    ld de,22
    add hl,de
    ld (hl),a
    pop hl
    pop de
    inc hl
    djnz .lp
    ret

; draw_col_vram: escribe la columna pendiente (VBlank)
draw_col_vram:
    ld a,(col_pending)
    dec a
    add a,a
    ld l,a
    ld h,0
    ld de,VRAM_NT+2*32*2
    add hl,de
    ld de,64
    exx
    ld hl,col_buf
    ld de,col_attr
    exx
    ld b,22
.lp:
    ld a,l
    out (VDP_CTRL),a
    ld a,h
    or $40
    out (VDP_CTRL),a
    exx
    ld a,(hl)
    out (VDP_DATA),a
    ld a,(de)
    out (VDP_DATA),a
    inc hl
    inc de
    exx
    add hl,de
    djnz .lp
    xor a
    ld (col_pending),a
    ret

draw_full_screen:
    call cam_col
    ld b,33
.lp:
    push bc
    push af
    call fill_col
    call draw_col_vram
    pop af
    pop bc
    inc a
    djnz .lp
    ret

; ================================================================== parches de la nametable
; patch_screen: D = columna de pantalla (0..31 de la nametable), E = fila de pantalla, A = tile, C = atributo
patch_screen:
    push bc
    push hl
    push de
    ld b,a
    ld a,(patch_n)
    cp 24
    jr nc,.x
    push bc
    ld l,e
    ld h,0
    add hl,hl
    add hl,hl
    add hl,hl
    add hl,hl
    add hl,hl
    ld a,d
    and 31
    or l
    ld l,a
    add hl,hl
    ld de,VRAM_NT
    add hl,de
    ex de,hl
    ld a,(patch_n)
    add a,a
    add a,a
    ld l,a
    ld h,0
    ld bc,patch_q
    add hl,bc
    pop bc
    ld (hl),e
    inc hl
    ld (hl),d
    inc hl
    ld (hl),b
    inc hl
    ld (hl),c
    ld hl,patch_n
    inc (hl)
.x:
    pop de
    pop hl
    pop bc
    ret

do_patches:
    ld hl,patch_q
    ld b,a
.lp:
    ld a,(hl)
    out (VDP_CTRL),a
    inc hl
    ld a,(hl)
    or $40
    out (VDP_CTRL),a
    inc hl
    ld a,(hl)
    out (VDP_DATA),a
    inc hl
    ld a,(hl)
    out (VDP_DATA),a
    inc hl
    djnz .lp
    xor a
    ld (patch_n),a
    ret

; ================================================================== colisiones con el mapa
; get_cls: HL = x del mundo, A = y de pantalla -> A = clase. Conserva BC, DE, HL.
; (lv_coladdr esta alineada a 256: direccion de la columna = $8400 + (x >> 2) con el bit 0 a cero)
get_cls:
    sub 16
    jr c,.empty
    cp 22*8
    jr nc,.empty
    push hl
    push de
    rrca
    rrca
    rrca
    and $1F
    ld e,a
    ld a,h
    cp LV_W/32
    jr nc,.solid
    ld a,l
    srl h
    rra
    srl h
    rra
    and $FE
    ld l,a
    ld a,h
    add a,lv_coladdr>>8
    ld h,a
    ld a,(hl)
    inc l
    ld h,(hl)
    ld l,a
    ld d,0
    add hl,de
    ld l,(hl)
    ld a,l
    ld (last_blk),a
    ld h,blk_cls>>8
    ld a,(hl)
    pop de
    pop hl
    ret
.solid:
    pop de
    pop hl
    ld a,C_SOLID
    ret
.empty:
    xor a
    ret

; ground_at: HL = x del mundo, A = y de los pies + 1 -> A = clase de suelo (0 nada, 1 solido, 2 plataforma)
ground_at:
    jp get_cls

; ================================================================== apariciones
; Entrada (6 bytes): columna de camara, tipo, x (16), y, parametro. x = $FF00 borde derecho, $FF01 izquierdo.
spawner:
    ld a,(arena_lock)
    or a
    ret nz
    call cam_col
    ld c,a
    ld hl,(spawn_ptr)
.lp:
    ld a,(hl)
    cp 255
    ret z
    cp c
    jr z,.go
    ret nc
.go:
    push bc
    push hl
    call spawn_entry
    pop hl
    pop bc
    ld de,6
    add hl,de
    ld (spawn_ptr),hl
    jr .lp

; spawn_entry: HL = entrada
spawn_entry:
    inc hl
    ld a,(hl)           ; tipo
    ld (tmp1),a
    inc hl
    ld e,(hl)
    inc hl
    ld d,(hl)
    inc hl
    ld a,(hl)
    ld (spawn_y),a
    inc hl
    ld a,(hl)
    ld (tmp2),a         ; parametro
    ld a,d
    cp $FF
    jr nz,.abs
    ld hl,(camx)
    ld a,e
    or a
    ld de,256+12
    jr z,.edge
    ld de,-12
.edge:
    add hl,de
    ex de,hl
.abs:
    ld a,(tmp1)
    ld c,a
    ld a,(spawn_y)
    ld b,a
    ld a,(tmp2)
    jp ent_spawn            ; C = tipo, DE = x, B = y, A = parametro

; ================================================================== puntos de control
progress_check:
    call cam_col
    ld c,a
    ld hl,lv_cps
.cl:
    ld a,(hl)
    cp 255
    ret z
    ld b,a
    ld a,c
    cp b
    jr c,.cn
    ld a,(checkpoint)
    cp b
    jr nc,.cn
    ld a,b
    ld (checkpoint),a
.cn:
    inc hl
    jr .cl

; ================================================================== mensajes
; show_msg: HL = cadena para la fila de mensajes durante 4 s
show_msg:
    ld (msg_ptr),hl
    ld hl,240
    ld (msg_timer),hl
    ld hl,hud_dirty
    set 2,(hl)
    ret

; show_msg_now: igual pero sin limite de tiempo (pausa)
show_msg_now:
    ld (msg_ptr),hl
    ld hl,0
    ld (msg_timer),hl
    ld hl,hud_dirty
    set 2,(hl)
    ret

msg_tick:
    ld hl,(msg_timer)
    ld a,h
    or l
    ret z
    dec hl
    ld (msg_timer),hl
    ld a,h
    or l
    ret nz
    ld hl,txt_nopause
    ld (msg_ptr),hl
    ld hl,hud_dirty
    set 2,(hl)
    ret

; ================================================================== fin de partida
; check_all_out: si ningun jugador en partida sigue vivo ni puede volver -> continuar o game over
check_all_out:
    ld ix,plr_base
    call .alive
    ret nz
    ld ix,plr2_base
    call .alive
    ret nz
    ld a,(credits)
    or a
    ld a,ST_OVER
    jr z,.s
    ld a,ST_CONT
.s:
    jp set_state
.alive:                 ; NZ si el jugador esta en partida y no fuera
    ld a,(ix+P_ON)
    or a
    ret z
    ld a,(ix+P_ST)
    cp 3
    jr z,.out
    or 1
    ret
.out:
    xor a
    ret
