; boss.asm - jefes. Cuerpo dibujado en el tilemap con la paleta de sprites; poses por parches de la
; nametable; barrido a ras de suelo con tiles de la fila sweep_row (con hueco opcional).
;
; BAFOMET, REY DOMADOR (acto 1)
;  1 (>= 65%) latigazo bajo avisado por el brazo (saltar) + bola de fuego apuntada
;  2 (>= 35%) dos leones de sombra y balas en arco
;  3 (<  35%) ojos rojos: latigazo bajo y proyectiles altos (agacharse), ventanas de 45 ticks
; LOCOMOTORA CARNIVORA (acto 2), asoma por un tunel sobre el puente (tiles cargados en la arena)
;  1 humo que anuncia un disparo frontal; el ojo es vulnerable
;  2 expulsa tres bombas y abre la mandibula: ventana de 60 ticks (solo entonces recibe dano)
;  3 (< 35%) ruedas en rojo: barrido bajo CON HUECO y dos proyectiles altos

lv_sweep    equ LV_HDR+352
lv_sweep2   equ LV_HDR+384
boss_th2    equ $C434
boss_th3    equ $C435
whip_cells  equ $C436       ; celdas de barrido dibujadas

AT_IDLE     equ 0
AT_WINDUP   equ 1
AT_OUT      equ 2
AT_HOLD     equ 3
AT_BACK     equ 4
AT_LIONS    equ 5
AT_ARCS     equ 6
AT_HIGH     equ 7
AT_SMOKE    equ 8
AT_SHOT     equ 9
AT_BOMBS    equ 10
AT_JAW      equ 11

; definicion de jefe: vida (solo, duo), umbrales (solo 2, 3, duo 2, 3), punto debil x w y h,
;  cuerpo x w y h, x maxima de jugadores, columna del barrido, nombre (11 car.), aviso
BD_HP1 equ 0
BD_HP2 equ 1
BD_TH  equ 2
BD_FACE equ 6
BD_BODY equ 10
BD_XLIM equ 14
BD_SWEEP equ 15
BD_NAME equ 16
BD_WARN equ 18
boss_bafomet:
    db 104,151, 68,36,98,53
    db 200,30,106,26
    db 190,48,126,34
    db 176,22
    dw txt_baf_name,txt_baf_warn
boss_loco:
    db 128,186, 83,45,121,65
    db 154,22,122,24
    db 152,96,126,34
    db 140,18
    dw txt_loco_name,txt_loco_warn
txt_baf_name:  db "BAFOMET    ",0
txt_loco_name: db "LOCOMOTORA ",0
txt_baf_warn:  db "¡CUIDADO: BAFOMET, REY DOMADOR!",0
txt_loco_warn: db "¡CUIDADO: LOCOMOTORA CARNÍVORA!",0

; bd_get: E = campo -> A
bd_get:
    push hl
    ld hl,(boss_def)
    ld d,0
    add hl,de
    ld a,(hl)
    pop hl
    ret

boss_start:
    ld a,1
    ld (arena_lock),a
    ld (boss_state),a
    ld hl,0
    ld (boss_timer),hl
    xor a
    ld (boss_pose),a
    ld (whip_cells),a
    ld (whip_len),a
    ld (atk_state),a
    ld (boss_cycle),a
    ld (gap_lo),a
    ld (gap_hi),a
    ld (smoke_t),a
    ld (boss_vuln),a
    ld e,8
    call lv_getw
    ld (boss_def),hl
    ; geometria desde la cabecera de la fase
    ld a,(lv_boss_col)
    sub ARENA_COL
    ld (boss_c0),a
    ld a,(lv_boss_row)
    add a,2
    ld (boss_r0),a
    ld a,(lv_boss_w)
    ld (boss_w),a
    ld c,a
    ld a,(lv_boss_h)
    ld (boss_h),a
    ld b,a
    xor a
.mul:
    add a,c
    djnz .mul
    ld (boss_n),a
    ld a,(lv_sweep_row)
    add a,2
    ld (sweep_row_scr),a
    ld hl,(boss_def)
    ld de,BD_FACE
    add hl,de
    ld de,boss_fx
    ld bc,10
    ldir                ; punto debil, cuerpo, x maxima, columna del barrido
    ; nadie se queda mas alla del limite de la arena
    ld ix,plr_base
    call boss_clamp
    ld ix,plr2_base
    call boss_clamp
    ; vida segun jugadores
    ld e,BD_HP1
    ld bc,BD_TH*256+BD_TH+1
    ld a,(plr2_base+P_ON)
    or a
    jr z,.hp
    ld e,BD_HP2
    ld bc,(BD_TH+2)*256+BD_TH+3
.hp:
    call bd_get
    ld (boss_hp),a
    ld (boss_hp_max),a
    ld e,b
    call bd_get
    ld (boss_th2),a
    ld e,c
    call bd_get
    ld (boss_th3),a
    ; jefe cargado tarde: subir sus tiles y dibujarlo por filas
    ld a,(lv_boss_late)
    or a
    ld a,(boss_h)
    jr z,.drawn
    ld a,(lv_boss_nt)
    ld (boss_load_n),a
    ld hl,(lv_boss_src)
    ld (boss_load_src),hl
    ld a,(lv_boss_base)
    ld l,a
    ld h,0
    add hl,hl
    add hl,hl
    add hl,hl
    add hl,hl
    add hl,hl
    ld (boss_load_dst),hl
    xor a
.drawn:
    ld (boss_rows),a
    xor a
    ld (boss_row_pose),a
    call snd_stop
    ld a,MUS_WARNING
    call snd_play
    ld e,BD_WARN
    call bd_get
    ld l,a
    ld e,BD_WARN+1
    call bd_get
    ld h,a
    jp show_msg

boss_clamp:
    ld a,(ix+P_ON)
    or a
    ret z
    ld l,(ix+P_XL)
    ld h,(ix+P_XH)
    ld de,(camx)
    or a
    sbc hl,de
    ld a,(boss_xlim)
    ld c,a
    ld a,h
    or a
    jr nz,.set
    ld a,l
    cp c
    ret c
.set:
    ld a,c
    sub 8
    ld l,a
    ld h,0
    add hl,de
    ld (ix+P_XL),l
    ld (ix+P_XH),h
    ld (ix+P_GROUND),0
    ret

; boss_load_vbl (VBlank): sube 4 tiles del jefe
boss_load_vbl:
    ld hl,(boss_load_dst)
    call vram_wr
    ld hl,(boss_load_src)
    ld b,4
.lp:
    push bc
    ld a,32
    call fast_out
    pop bc
    ld a,(boss_load_n)
    dec a
    ld (boss_load_n),a
    jr z,.end
    djnz .lp
.end:
    ld (boss_load_src),hl
    ld hl,(boss_load_dst)
    ld de,128
    add hl,de
    ld (boss_load_dst),hl
    ret

boss_update:
    ld a,(boss_state)
    or a
    ret z
    ld hl,(boss_timer)
    inc hl
    ld (boss_timer),hl
    push af
    call boss_rows_step
    pop af
    cp 1
    jr z,.intro
    cp 2
    jp z,boss_fight
    cp 3
    jp z,boss_dying
    ; 4: retirado; pasar a la pantalla de acto superado
    ld hl,(boss_timer)
    ld de,100
    or a
    sbc hl,de
    ret c
    ld a,ST_CLEAR
    jp set_state
.intro:
    ld de,220
    or a
    sbc hl,de
    ret c
    ld a,(boss_load_n)
    or a
    ret nz
    ld a,(boss_rows)
    ld hl,boss_h
    cp (hl)
    ret c               ; aun saliendo del tunel
    ld a,2
    ld (boss_state),a
    ld e,2
    call lv_get
    call snd_play
    ld hl,hud_dirty
    set 2,(hl)
    ld a,AT_IDLE
    ld (atk_state),a
    ld hl,60
    ld (atk_t),hl
    ld a,(cur_level)
    cp 1
    ld a,0
    jr nz,.v
    inc a
.v:
    ld (boss_vuln),a    ; Bafomet: rostro siempre; la locomotora y los jefes 3-5 lo deciden en su IA
    ret

; boss_rows_step: dibuja (o borra) una fila del cuerpo por fotograma hasta completar boss_h
boss_rows_step:
    ld a,(boss_load_n)
    or a
    ret nz
    ld a,(boss_rows)
    ld hl,boss_h
    cp (hl)
    ret nc
    ld a,(patch_n)
    cp 10
    ret nc
    ; fila r: celdas r*w .. r*w+w-1
    ld a,(boss_rows)
    ld c,a
    ld a,(boss_w)
    ld b,a
    xor a
.m:
    add a,c
    djnz .m             ; a = r*w (con b = w; si r = 0 da 0)
    ld e,a
    ld a,(boss_row_pose)
    cp $FF
    jr z,.blank
    call pose_ptr       ; HL = tabla de la pose
    ld d,0
    add hl,de
    jr .go
.blank:
    ld hl,0
.go:
    ld a,(boss_c0)
    ld d,a
    ld a,(boss_r0)
    add a,c
    ld e,a
    ld a,(boss_w)
    ld b,a
.lp:
    push bc
    ld a,h
    or l
    ld a,0
    ld c,0
    jr z,.t
    ld a,(hl)
    inc hl
    or a
    jr z,.t
    ld c,$08
.t:
    or a
    jr nz,.pt
    ld a,(lv_boss_late)
    or a
    ld a,0
    call nz,map_cell    ; jefe cargado tarde: lo que hay detras es el mapa de la arena
.pt:
    call patch_screen
    inc d
    pop bc
    djnz .lp
    ld hl,boss_rows
    inc (hl)
    ld a,(boss_row_pose)
    cp $FF
    ret z
    ld (boss_pose),a
    ret

; map_cell: D = columna de pantalla de la arena, E = fila de pantalla -> A = tile, C = atributo
map_cell:
    push hl
    push de
    ld a,d
    add a,ARENA_COL
    ld l,a
    ld h,0
    add hl,hl
    push de
    ld de,lv_coladdr
    add hl,de
    ld a,(hl)
    inc hl
    ld h,(hl)
    ld l,a
    pop de
    ld a,e
    sub 2
    ld e,a
    ld d,0
    add hl,de
    ld e,(hl)
    ld d,blk_attr>>8
    ld a,(de)
    ld c,a
    ld d,blk_tile>>8
    ld a,(de)
    pop de
    pop hl
    ret

; pose_ptr: A = pose -> HL = su tabla en la cabecera
pose_ptr:
    push bc
    ld c,a
    ld a,(boss_n)
    ld b,c
    ld hl,(lv_pose_addr)
    ld c,a
    ld a,b
    or a
    jr z,.x
.lp:
    ld a,l
    add a,c
    ld l,a
    jr nc,.n
    inc h
.n:
    djnz .lp
.x:
    pop bc
    ret

; acto actual -> A (1..3)
boss_act_now:
    ld a,(boss_hp)
    ld c,a
    ld a,(boss_th3)
    cp c
    ld a,3
    ret nc
    ld a,(boss_th2)
    cp c
    ld a,2
    ret nc
    dec a
    ret

boss_fight:
    call boss_act_now
    ld (boss_act),a
    ld hl,(atk_t)
    ld a,h
    or l
    jr z,.z
    dec hl
    ld (atk_t),hl
.z:
    ld a,(smoke_t)
    or a
    jr z,.s
    dec a
    ld (smoke_t),a
.s:
    ld a,(atk_state)
    add a,a
    ld e,a
    ld d,0
    ld hl,atk_tbl
    add hl,de
    ld a,(hl)
    inc hl
    ld h,(hl)
    ld l,a
    jp (hl)

atk_tbl: dw at_idle,at_windup,at_out,at_hold,at_back,at_lions,at_arcs,at_high
         dw at_smoke,at_shot,at_bombs,at_jaw,b2_run

atk_done:
    ld hl,(atk_t)
    ld a,h
    or l
    ret

set_atk:                ; A = estado, HL = duracion
    ld (atk_state),a
    ld (atk_t),hl
    ret

is_loco:                ; Z si el jefe es la locomotora
    ld a,(cur_level)
    cp 2
    ret

at_idle:
    ld a,(cur_level)
    cp 3
    jp nc,b2_idle
    ld a,(boss_act)
    cp 3
    ld a,3
    jr z,.p
    xor a
.p:
    call boss_set_pose
    call is_loco
    jr nz,.bv
    ; locomotora: ojo vulnerable fuera de la mandibula en los actos 1 y 3
    ld a,(boss_act)
    cp 2
    ld a,0
    jr z,.vv
    inc a
.vv:
    ld (boss_vuln),a
.bv:
    call atk_done
    ret nz
    ld hl,boss_cycle
    inc (hl)
    call is_loco
    jr z,loco_next
    ld a,(boss_act)
    cp 1
    jr z,.whip
    cp 2
    jr z,.a2
    ld a,(boss_cycle)
    and 1
    jr z,.whip
    ld a,AT_HIGH
    ld hl,70
    jp set_atk
.a2:
    ld a,(boss_cycle)
    and 1
    ld a,AT_LIONS
    jr z,.l
    ld a,AT_ARCS
.l:
    ld hl,100
    jp set_atk
.whip:
    xor a
    ld (gap_lo),a
    ld (gap_hi),a
    ld a,(boss_act)
    cp 3
    ld hl,40
    jr nz,.w
    ld hl,30
.w:
    ld a,AT_WINDUP
    jp set_atk

loco_next:
    ld a,(boss_act)
    cp 1
    jr z,.smoke
    cp 2
    jr z,.bombs
    ld a,(boss_cycle)
    and 1
    jr z,.sweep
    ld a,AT_HIGH
    ld hl,70
    jp set_atk
.smoke:
    ld a,36
    ld (smoke_t),a
    ld a,AT_SMOKE
    ld hl,36
    jp set_atk
.bombs:
    ld a,AT_BOMBS
    ld hl,80
    jp set_atk
.sweep:
    ; hueco de 3 columnas en uno de tres sitios
    call rand
    and 3
    cp 3
    jr c,.g
    xor a
.g:
    ld e,a
    ld d,0
    ld hl,gap_tbl
    add hl,de
    ld a,(hl)
    ld (gap_lo),a
    add a,2
    ld (gap_hi),a
    ld a,AT_WINDUP
    ld hl,36
    jp set_atk
gap_tbl: db 3,8,13

at_windup:
    ld a,1
    call boss_set_pose
    call atk_done
    ret nz
    ld a,SFX_WHIP
    call sfx_play
    xor a
    ld (whip_len),a
    ld a,AT_OUT
    ld hl,30
    jp set_atk

at_out:
    ld a,2
    call boss_set_pose
    call sweep_max
    ld c,a
    ld a,(whip_len)
    add a,8
    cp c
    jr c,.s
    ld a,c
.s:
    ld (whip_len),a
    call whip_draw_cells
    call sweep_max
    ld c,a
    ld a,(whip_len)
    cp c
    ret c
    ld a,AT_HOLD
    ld hl,10
    jp set_atk

; sweep_max: A = longitud maxima del barrido (de la columna de origen a la columna 6)
sweep_max:
    ld a,(sweep_c0)
    sub 6               ; se detiene 5 columnas (40 px) antes del borde: franja segura
    add a,a
    add a,a
    add a,a
    ret

at_hold:
    call atk_done
    ret nz
    ld a,AT_BACK
    ld hl,30
    jp set_atk

at_back:
    ld a,(whip_len)
    sub 8
    jr nc,.s
    xor a
.s:
    ld (whip_len),a
    call whip_draw_cells
    ld a,(whip_len)
    or a
    ret nz
    call is_loco
    jr z,.i
    ld a,(boss_act)
    cp 1
    call z,boss_fireball
.i:
    ld a,(boss_act)
    cp 3
    ld hl,45
    jr z,.i2
    ld hl,70
.i2:
    ld a,AT_IDLE
    jp set_atk

; dos leones de sombra
at_lions:
    ld a,2
    call boss_set_pose
    ld hl,(atk_t)
    ld a,h
    or a
    ret nz
    ld a,l
    cp 99
    jr z,.lion
    cp 50
    jr z,.lion
    or a
    ret nz
    ld a,AT_IDLE
    ld hl,40
    jp set_atk
.lion:
    ld hl,(camx)
    ld de,170
    add hl,de
    ex de,hl
    ld b,GROUND_Y
    ld c,T_SLION
    xor a
    jp ent_spawn

; balas en arco hacia los jugadores
at_arcs:
    ld a,2
    call boss_set_pose
    ld hl,(atk_t)
    ld a,h
    or a
    ret nz
    ld a,l
    cp 90
    jr z,.shot
    cp 70
    jr z,.shot
    cp 50
    jr z,.shot
    or a
    ret nz
    ld a,AT_IDLE
    ld hl,50
    jp set_atk
.shot:
    ld a,SFX_GREN
    call sfx_play
    call boss_pick_target
    ret c
    ld a,204
    sub (iy+P_SX)
    jr nc,.d
    xor a
.d:
    ld c,a
    srl a
    srl a
    ld b,a
    ld a,c
    srl a
    srl a
    srl a
    srl a
    add a,b
    ld b,a
    call rand
    and 7
    add a,b
    neg
    ld d,a
    ld e,-48
    ld hl,(camx)
    ld bc,204
    add hl,bc
    ld a,118
    ld c,2
    jp eb_new

; proyectiles altos a la altura de la cabeza (agacharse)
at_high:
    ld a,(boss_act)
    cp 3
    ld a,3
    jr z,.p
    ld a,2
.p:
    call boss_set_pose
    ld hl,(atk_t)
    ld a,h
    or a
    ret nz
    ld a,l
    cp 60
    jr z,.s1
    cp 48
    jr z,.s2
    call is_loco
    ld a,l
    jr z,.two           ; la locomotora: solo dos
    cp 36
    jr z,.s1
.two:
    or a
    ret nz
    ld a,AT_IDLE
    ld hl,45
    jp set_atk
.s1:
    ld b,144
    jr .s
.s2:
    ld b,136
.s:
    ld a,SFX_SHOOT
    call sfx_play
    ld a,(boss_fx)
    ld l,a
    ld h,0
    ld de,(camx)
    add hl,de
    ld d,-40
    ld a,(difficulty)
    or a
    jr z,.n
    ld d,-48
.n:
    ld e,0
    ld c,1
    ld a,b
    jp eb_new

boss_fireball:
    call boss_pick_target
    ret c
    ld hl,(camx)
    ld de,214
    add hl,de
    ld a,118
    jp eb_aimed

; ---- locomotora: humo y disparo frontal
at_smoke:
    ld a,1
    call boss_set_pose
    call atk_done
    ret nz
    ld a,AT_SHOT
    ld hl,16
    jp set_atk

at_shot:
    ld a,2
    call boss_set_pose
    ld hl,(atk_t)
    ld a,l
    cp 15
    jr nz,.w
    ld a,SFX_EXPLODE
    call sfx_play
    ld hl,(camx)
    ld de,154
    add hl,de
    ld d,-48
    ld a,(difficulty)
    or a
    jr z,.n
    ld d,-56
.n:
    ld e,0
    ld c,1
    ld a,148
    jp eb_new
.w:
    call atk_done
    ret nz
    ld a,AT_IDLE
    ld hl,50
    jp set_atk

; ---- locomotora: tres bombas y mandibula abierta
at_bombs:
    ld a,1
    call boss_set_pose
    ld hl,(atk_t)
    ld a,l
    cp 70
    ld d,-24
    jr z,.b
    cp 55
    ld d,-36
    jr z,.b
    cp 40
    ld d,-48
    jr z,.b
    call atk_done
    ret nz
    ld a,SFX_ROAR
    call sfx_play
    ld a,AT_JAW
    ld hl,60
    jp set_atk
.b:
    ld a,SFX_GREN
    call sfx_play
    ld a,24
    ld (smoke_t),a
    ld e,-60
    ld hl,(camx)
    ld bc,198
    add hl,bc
    ld a,116
    ld c,3
    jp eb_new

at_jaw:
    ld a,2
    call boss_set_pose
    ld a,1
    ld (boss_vuln),a    ; la mandibula abierta recibe el dano (a la altura del disparo de pie)
    ld a,136
    ld (boss_fy),a
    ld a,16
    ld (boss_fh),a
    call atk_done
    ret nz
    xor a
    ld (boss_vuln),a
    ld a,122            ; vuelve el ojo
    ld (boss_fy),a
    ld a,24
    ld (boss_fh),a
    ld a,AT_IDLE
    ld hl,45
    jp set_atk

; boss_pick_target: IY = jugador activo (alterna entre los dos); carry si ninguno
boss_pick_target:
    ld a,(boss_cycle)
    and 1
    ld iy,plr_base
    jr z,.a
    ld iy,plr2_base
.a:
    call .ok
    ret nc
    ld a,(boss_cycle)
    and 1
    ld iy,plr2_base
    jr z,.b
    ld iy,plr_base
.b:
.ok:
    ld a,(iy+P_ON)
    or a
    scf
    ret z
    ld a,(iy+P_ST)
    or a
    scf
    ret nz
    or a
    ret

; ================================================================== barrido (tiles)
; whip_draw_cells: ajusta las celdas a la longitud actual. Celda n en la columna sweep_c0 - n;
; las del hueco no se dibujan.
whip_draw_cells:
    ld a,(whip_len)
    srl a
    srl a
    srl a
    ld b,a
.grow:
    ld a,(whip_cells)
    cp b
    jr nc,.shrink
    or a
    jr z,.ft
    ld c,a
    ld a,(sweep_c0)
    sub c
    inc a
    call whip_cell_body
.ft:
    ld a,(whip_cells)
    ld c,a
    ld a,(sweep_c0)
    sub c
    call whip_cell_tip
    ld hl,whip_cells
    inc (hl)
    jr .grow
.shrink:
    ld a,(whip_cells)
    cp b
    ret z
    ret c
    dec a
    ld (whip_cells),a
    ld c,a
    ld a,(sweep_c0)
    sub c
    call whip_cell_restore
    ld a,(whip_cells)
    or a
    jr z,.shrink
    ld c,a
    ld a,(sweep_c0)
    sub c
    inc a
    call whip_cell_tip
    jr .shrink

in_gap:                 ; A = columna -> Z si esta en el hueco
    push bc
    ld c,a
    ld a,(gap_lo)
    or a
    jr z,.no
    ld b,a
    ld a,c
    cp b
    jr c,.no
    ld a,(gap_hi)
    cp c
    jr c,.no
    cp a
    pop bc
    ret
.no:
    or 1
    ld a,c
    pop bc
    ret

whip_cell_body:
    call in_gap
    jr z,whip_cell_restore
    ld hl,lv_sweep
    jr whip_cell
whip_cell_tip:
    call in_gap
    jr z,whip_cell_restore
    ld hl,lv_sweep2
whip_cell:
    ld e,a
    ld d,0
    add hl,de
    ld d,a
    ld a,(sweep_row_scr)
    ld e,a
    ld a,(hl)
    ld c,0
    jp patch_screen

whip_cell_restore:
    ld d,a
    add a,ARENA_COL
    push de
    ld d,a
    ld a,(lv_sweep_row)
    ld e,a
    call block_at
    ld h,blk_tile>>8
    ld a,(hl)
    ld h,blk_attr>>8
    ld c,(hl)
    pop de
    push af
    ld a,(sweep_row_scr)
    ld e,a
    pop af
    jp patch_screen

; block_at: D = columna del mundo, E = fila -> L = bloque
block_at:
    ld l,d
    ld h,0
    add hl,hl
    push de
    ld de,lv_coladdr
    add hl,de
    ld a,(hl)
    inc hl
    ld h,(hl)
    ld l,a
    pop de
    ld a,e
    add a,l
    ld l,a
    jr nc,.n
    inc h
.n:
    ld l,(hl)
    ret

; boss_touch: IX = jugador (caja en hb_*): barrido a ras de suelo (salvo en el hueco)
boss_touch:
    ld a,(boss_state)
    cp 2
    ret nz
    ld a,(whip_cells)
    or a
    ret z
    ; altura: la fila del barrido
    ld a,(sweep_row_scr)
    add a,a
    add a,a
    add a,a
    inc a
    ld c,a              ; y superior del fuego/latigo
    ld a,(hb_y)
    ld hl,hb_h
    add a,(hl)
    dec a               ; pies
    cp c
    ret c
    ld a,c
    add a,6
    ld c,a
    ld a,(hb_y)
    cp c
    ret nc
    ; extremo izquierdo = (sweep_c0 + 1 - celdas) * 8
    ld a,(whip_cells)
    ld c,a
    ld a,(sweep_c0)
    inc a
    sub c
    add a,a
    add a,a
    add a,a
    ld c,a
    ld a,(hb_x)
    ld hl,hb_w
    add a,(hl)
    cp c
    ret c
    ; dentro del hueco? (centro del jugador)
    ld a,(hb_w)
    srl a
    ld hl,hb_x
    add a,(hl)
    rrca
    rrca
    rrca
    and 31
    call in_gap
    ret z
    jp player_kill

; ================================================================== poses
; boss_set_pose: A = pose (0 reposo, 1 aviso, 2 ataque, 3 furia). Parchea las celdas que cambian.
boss_set_pose:
    ld c,a
    ld a,(boss_rows)
    ld hl,boss_h
    cp (hl)
    ret c               ; aun se esta dibujando
    ld a,(boss_pose)
    cp c
    ret z
    ld a,(cur_level)
    cp 3
    jr c,.diff
    ; actos 3-5: las poses cambian demasiadas celdas; se redibuja por filas (una por fotograma)
    ld a,c
    ld (boss_pose),a
    ld (boss_row_pose),a
    xor a
    ld (boss_rows),a
    ret
.diff:
    ld a,(patch_n)
    cp 8
    ret nc
    ld a,(boss_pose)
    call pose_ptr
    push hl
    ld a,c
    ld (boss_pose),a
    call pose_ptr
    ex de,hl            ; DE = nueva
    pop hl              ; HL = vieja
    ld a,(boss_c0)
    ld (tmp1),a         ; columna actual
    ld a,(boss_r0)
    ld (tmp2),a         ; fila actual
    ld a,(boss_w)
    ld (tmp3),a         ; quedan en la fila
    ld a,(boss_n)
    ld b,a
.lp:
    ld a,(de)
    cp (hl)
    jr z,.nx
    push hl
    push de
    push bc
    ld c,0
    or a
    jr z,.z
    ld c,$08
.z:
    push af
    ld a,(tmp1)
    ld d,a
    ld a,(tmp2)
    ld e,a
    pop af
    call patch_screen
    pop bc
    pop de
    pop hl
.nx:
    inc hl
    inc de
    ld a,(tmp1)
    inc a
    ld (tmp1),a
    ld a,(tmp3)
    dec a
    jr nz,.sr
    ld a,(boss_c0)
    ld (tmp1),a
    ld a,(tmp2)
    inc a
    ld (tmp2),a
    ld a,(boss_w)
.sr:
    ld (tmp3),a
    djnz .lp
    ret

; ================================================================== dano y muerte
boss_damage:
    ld a,(dmg_amount)
    ld c,a
    ld a,(boss_hp)
    sub c
    jr nc,.s
    xor a
.s:
    ld (boss_hp),a
    ld hl,hud_dirty
    set 2,(hl)
    ld a,SFX_BOSSHIT
    call sfx_play
    ld a,(boss_hp)
    or a
    ret nz
boss_die:
    ld a,3
    ld (boss_state),a
    ld hl,0
    ld (boss_timer),hl
    xor a
    ld (boss_vuln),a
    call snd_stop
    ld a,SFX_EXPLODE
    call sfx_play
    xor a
    ld (whip_len),a
    call whip_draw_cells
    call eb_clear
    call b2_clear
    ld a,120
    ld (quake_t),a
    ; 5000 puntos repartidos entre los jugadores vivos
    ld ix,plr_base
    call .alive
    ld b,a
    ld ix,plr2_base
    call .alive
    add a,b
    ld de,$0500
    cp 2
    jr c,.one
    ld de,$0250
.one:
    push de
    ld ix,plr_base
    call .alive
    call nz,add_points
    pop de
    ld ix,plr2_base
    call .alive
    jp nz,add_points
    ret
.alive:
    ld a,(ix+P_ON)
    or a
    ret z
    ld a,(ix+P_ST)
    cp 3
    ld a,0
    ret z
    inc a
    ret

boss_dying:
    ld hl,(boss_timer)
    ld a,l
    and 7
    jr nz,.nx
    ; explosiones sobre el cuerpo
    ld a,(boss_w)
    add a,a
    add a,a
    add a,a
    ld c,a
    call rand
.m:
    cp c
    jr c,.ok
    sub c
    jr .m
.ok:
    ld e,a
    ld a,(boss_c0)
    add a,a
    add a,a
    add a,a
    add a,e
    ld e,a
    ld d,0
    ld hl,(camx)
    add hl,de
    push hl
    call rand
    and 31
    ld e,a
    ld a,(boss_r0)
    add a,a
    add a,a
    add a,a
    add a,16
    add a,e
    pop hl
    call fx_new
    ld a,(boss_timer)
    and 16
    jr nz,.nx
    ld a,SFX_EXPLODE
    call sfx_play
.nx:
    ld hl,(boss_timer)
    ld de,150
    or a
    sbc hl,de
    ret c
    ld a,4
    ld (boss_state),a
    ld hl,0
    ld (boss_timer),hl
    xor a
    ld (boss_rows),a
    ld a,$FF
    ld (boss_row_pose),a
    ld hl,hud_dirty
    set 2,(hl)
    ret

boss_draw:
    ld a,(boss_state)
    cp 2
    ret nz
    ; humo de la chimenea (locomotora)
    ld a,(smoke_t)
    or a
    jr z,.nsm
    ld c,a
    ld b,0
    push bc
    ld hl,(camx)
    ld a,(lv_boss_col)
    ; x de la chimenea = esquina + 44
    ld a,(boss_c0)
    add a,a
    add a,a
    add a,a
    add a,44
    ld c,a
    pop hl
    ld a,l
    and 3
    sub 2
    add a,c
    ld c,a
    ld b,0
    ld a,l
    srl a
    ld e,a
    ld a,(boss_r0)
    add a,a
    add a,a
    add a,a
    add a,12
    add a,e
    sub 12
    ld hl,S_SMOKE
    call draw_def
.nsm:
    ld a,(atk_state)
    cp AT_WINDUP
    ret nz
    ld a,(frame_lo)
    and 4
    ret z
    ; aviso: en la mano del latigo o sobre el hueco del barrido
    ld a,(gap_lo)
    or a
    jr nz,.gap
    ld a,(sweep_c0)
    add a,a
    add a,a
    add a,a
    sub 4
    ld c,a
    ld b,0
    ld a,150
    ld hl,S_WARN
    jp draw_def
.gap:
    inc a
    add a,a
    add a,a
    add a,a
    add a,4
    ld c,a
    ld b,0
    ld a,(sweep_row_scr)
    add a,a
    add a,a
    add a,a
    sub 4
    ld hl,S_WARN
    jp draw_def
