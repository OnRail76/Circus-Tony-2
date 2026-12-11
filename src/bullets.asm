; bullets.asm - balas de los jugadores y de los enemigos, explosiones y colisiones.
; Velocidades en 1/16 de pixel por tick (con signo); fraccion en B_XF / B_YF (0..15).

; ================================================================== movimiento comun
; move_frac_x: IY = objeto con XF, XL, XH en +1..+3 y VX en +6 (formato de bala)
bul_move:
    ld a,(iy+B_VX)
    ld c,a
    ld a,(iy+B_XF)
    add a,c
    ld b,a
    and 15
    ld (iy+B_XF),a
    ld a,b
    sra a
    sra a
    sra a
    sra a
    ld e,a
    rla
    sbc a,a
    ld d,a
    ld l,(iy+B_XL)
    ld h,(iy+B_XH)
    add hl,de
    ld (iy+B_XL),l
    ld (iy+B_XH),h
    ld a,(iy+B_VY)
    ld c,a
    ld a,(iy+B_YF)
    add a,c
    ld b,a
    and 15
    ld (iy+B_YF),a
    ld a,b
    sra a
    sra a
    sra a
    sra a
    add a,(iy+B_Y)
    ld (iy+B_Y),a
    ret

; bul_onscreen: Z si la bala sigue en pantalla (A = x de pantalla); NZ si hay que borrarla
bul_onscreen:
    ld l,(iy+B_XL)
    ld h,(iy+B_XH)
    ld de,(camx)
    or a
    sbc hl,de
    ld a,h
    or a
    ret nz
    ld a,(iy+B_Y)
    cp 12
    jr c,.out
    cp 200
    jr nc,.out
    ld a,l
    cp a
    ret
.out:
    or 1
    ret

; ================================================================== balas del jugador
; pb_new: IX = jugador, D = vx, E = vy, C = tipo, B = vida, tmp2 = direccion, tmp16b = x, spawn_y = y
pb_new:
    push de
    push bc
    call pl_free_slot
    pop bc
    pop de
    ret z
    push hl
    pop iy
    ld (iy+B_T),c
    ld (iy+B_VX),d
    ld (iy+B_VY),e
    ld (iy+B_LIFE),b
    ld hl,(tmp16b)
    ld (iy+B_XL),l
    ld (iy+B_XH),h
    ld a,(camx)
    neg
    add a,l
    ld (iy+B_SX),a
    ld a,(spawn_y)
    ld (iy+B_Y),a
    xor a
    ld (iy+B_XF),a
    ld (iy+B_YF),a
    ld a,(tmp2)
    and 3
    ld (iy+B_DIR),a
    ld a,(ix+P_ID)
    ld (iy+B_OWN),a
    ld a,c
    cp 4
    ld a,1
    jr nz,.h
    ld a,2              ; el laser atraviesa hasta 2 enemigos
.h:
    ld (iy+B_HITS),a
    ret

pb_update:
    ld iy,pb_base
    ld b,PB_N
.lp:
    ld a,(iy+B_T)
    or a
    jr z,.nx0
    push bc
    call bul_move
    ld a,(iy+B_T)
    cp 5
    jr nz,.ng
    ; granada: gravedad (suave: tiro tenso) y choque con el escenario
    ld a,(iy+B_VY)
    add a,2
    cp 80
    jr nc,.gv
    ld (iy+B_VY),a
    jr .gm
.gv:
    bit 7,a
    jr nz,.gm1
    ld a,80
.gm1:
    ld (iy+B_VY),a
.gm:
    ld l,(iy+B_XL)
    ld h,(iy+B_XH)
    ld a,(iy+B_Y)
    call get_cls
    cp C_SOLID
    jr z,.boom
.ng:
    dec (iy+B_LIFE)
    jr z,.dead
    call bul_onscreen
    ld (iy+B_SX),a
    jr z,.nx
.kill:
    ld (iy+B_T),0
.nx:
    pop bc
.nx0:
    ld de,PB_SZ
    add iy,de
    djnz .lp
    ret
.dead:
    ld a,(iy+B_T)
    cp 5
    jr nz,.kill
.boom:
    call gren_explode
    jr .kill

pb_draw:
    ld iy,pb_base
    ld b,PB_N
.lp:
    ld a,(iy+B_T)
    or a
    jr z,.nx
    ; tile: granada fija; las demas por tipo y direccion
    ld hl,S_GREN+3
    cp 5
    jr z,.d
    ld hl,bul_tiles-4
    ld e,a
    ld d,0
    add hl,de
    add hl,de
    add hl,de
    add hl,de
    ld a,(iy+B_DIR)
    and 3
    ld e,a
    add hl,de
.d:
    ld c,(hl)
    ld a,(iy+B_SX)
    sub 4
    jr c,.nx
    ld e,a
    ld a,(iy+B_Y)
    sub 5
    cp 15
    jr c,.nx
    ld d,a
    call put_spr
.nx:
    ld de,PB_SZ
    add iy,de
    djnz .lp
    ret

; put_spr: E = x, D = y - 1, C = tile. Conserva B, IY.
put_spr:
    ld hl,(spr_yp)
    ld a,l
    cp (sat_y+64)&255
    ret z
    ld (hl),d
    inc l
    ld (spr_yp),hl
    ld hl,(spr_xp)
    ld (hl),e
    inc l
    ld (hl),c
    inc l
    ld (spr_xp),hl
    ret

; bul_tiles (generada en sprdefs.inc): tile por tipo (N, R, S, L) y direccion 0..3
bul_defs: dw S_BUL_E,S_BUL_NE,S_BUL_N,S_BUL_NW
spr_defs: dw S_SPR_E,S_SPR_NE,S_SPR_N,S_SPR_NW
las_defs: dw S_LAS_E,S_LAS_NE,S_LAS_N,S_LAS_NW

; gren_explode: IY = granada. Explosion de radio 40: 4 de dano a todo lo que alcance y borra
; las balas enemigas cercanas.
gren_explode:
    ld l,(iy+B_XL)
    ld h,(iy+B_XH)
    ld a,(iy+B_Y)
    push hl
    push af
    call fx_new
    pop af
    pop hl
    push hl
    push af
    ld de,-16
    add hl,de
    add a,6
    call fx_new         ; explosion grande: tres estallidos
    pop af
    pop hl
    push hl
    push af
    ld de,16
    add hl,de
    sub 6
    call fx_new
    ld a,SFX_EXPLODE
    call sfx_play
    ld a,(iy+B_OWN)
    ld (kill_owner),a
    pop af
    pop hl
    ld (tmp16),hl
    ld (tmp3),a
    ; jefe: todo el cuerpo con 32 px de margen, si esta en su ventana de vulnerabilidad
    ld a,4
    ld (dmg_amount),a
    ld a,(boss_state)
    cp 2
    jr nz,.ents
    ld a,(boss_vuln)
    or a
    jr z,.ents
    ld de,(camx)
    or a
    sbc hl,de
    ld a,h
    or a
    jr nz,.ents
    ld a,l
    add a,32
    jr c,.ents
    ld hl,boss_bx
    sub (hl)
    ld c,a
    inc hl
    ld a,(hl)
    add a,64
    ld b,a
    ld a,c
    cp b
    jr nc,.ents
    inc hl
    ld a,(tmp3)
    add a,32
    sub (hl)
    ld c,a
    inc hl
    ld a,(hl)
    add a,64
    ld b,a
    ld a,c
    cp b
    jr nc,.ents
    call boss_damage
.ents:
    ; balas enemigas dentro del radio: destruidas
    push iy
    ld iy,eb_base
    ld b,EB_N
.bl:
    ld a,(iy+B_T)
    or a
    jr z,.bn
    ld l,(iy+B_XL)
    ld h,(iy+B_XH)
    ld de,(tmp16)
    or a
    sbc hl,de
    ld de,40
    add hl,de
    ld a,h
    or a
    jr nz,.bn
    ld a,l
    cp 80
    jr nc,.bn
    ld a,(iy+B_Y)
    ld hl,tmp3
    sub (hl)
    add a,40
    cp 80
    jr nc,.bn
    ld (iy+B_T),0
.bn:
    ld de,EB_SZ
    add iy,de
    djnz .bl
    pop iy
    push ix
    ld ix,ent_base
    ld b,ENT_N
.el:
    push bc
    ld a,(ix+E_T)
    or a
    jr z,.en
    call ent_flags
    bit 0,a
    jr z,.en
    ; |dx| < 40
    ld l,(ix+E_XL)
    ld h,(ix+E_XH)
    ld de,(tmp16)
    or a
    sbc hl,de
    ld de,40
    add hl,de
    ld a,h
    or a
    jr nz,.en
    ld a,l
    cp 80
    jr nc,.en
    ; de 40 px por encima a 48 por debajo (el ancla de los enemigos esta a sus pies)
    ld a,(tmp3)
    sub (ix+E_Y)
    add a,48
    cp 88
    jr nc,.en
    ld a,4
    call ent_damage
.en:
    ld de,ENT_SZ
    add ix,de
    pop bc
    djnz .el
    pop ix
    ret

; ================================================================== balas enemigas
; eb_new: HL = x del mundo, A = y, D = vx, E = vy, C = tipo (1 recta, 2 con gravedad)
eb_new:
    push hl
    push af
    ld iy,eb_base
    ld b,EB_N
.lp:
    ld a,(iy+B_T)
    or a
    jr z,.got
    push de
    ld de,EB_SZ
    add iy,de
    pop de
    djnz .lp
    pop af
    pop hl
    ret
.got:
    pop af
    pop hl
    push af
    ld a,(camx)
    neg
    add a,l
    ld (iy+EB_SX),a
    pop af
    ld (iy+B_T),c
    ld (iy+B_XL),l
    ld (iy+B_XH),h
    ld (iy+B_Y),a
    ld (iy+B_VX),d
    ld (iy+B_VY),e
    xor a
    ld (iy+B_XF),a
    ld (iy+B_YF),a
    ret

; eb_aimed: HL = x del mundo, A = y de salida, IY = jugador objetivo -> bala en la direccion (8)
; mas cercana. Velocidad 2 px (2,4 en HARDCORE).
eb_aimed:
    ld (tmp16),hl
    ld (tmp3),a
    ld e,(iy+P_XL)
    ld d,(iy+P_XH)
    ex de,hl
    or a
    sbc hl,de           ; dx = objetivo - origen
    push hl
    ld a,(iy+P_Y)
    sub 9               ; al pecho
    ld e,a
    ld d,0
    ld a,(tmp3)
    ld l,a
    ld h,0
    ex de,hl
    or a
    sbc hl,de           ; dy
    ex de,hl
    pop hl
    call dir8
eb_dir:                 ; A = direccion, tmp16 = x, tmp3 = y
    add a,a
    ld e,a
    ld d,0
    ld hl,ebv_norm
    ld a,(difficulty)
    or a
    jr z,.n
    ld hl,ebv_hard
.n:
    add hl,de
    ld d,(hl)
    inc hl
    ld e,(hl)
    ld hl,(tmp16)
    ld a,(tmp3)
    ld c,1
    jp eb_new

ebv_norm: db 32,0,23,233,0,224,233,233,224,0,233,23,0,32,23,23
ebv_hard: db 38,0,27,229,0,218,229,229,218,0,229,27,0,38,27,27

; dir8: HL = dx, DE = dy (16 bits con signo) -> A = direccion 0..7 (E NE N NO O SO S SE)
dir8:
    ld c,0              ; bit0: dx<0, bit1: dy<0
    bit 7,h
    jr z,.ax
    ld a,h
    cpl
    ld h,a
    ld a,l
    cpl
    ld l,a
    inc hl
    set 0,c
.ax:
    bit 7,d
    jr z,.ay
    ld a,d
    cpl
    ld d,a
    ld a,e
    cpl
    ld e,a
    inc de
    set 1,c
.ay:
    ; horizontal si 2|dy| < |dx|
    push hl
    push de
    ex de,hl
    add hl,hl
    ex de,hl
    or a
    sbc hl,de
    pop de
    pop hl
    jr c,.nh
    jr z,.nh
    bit 0,c
    ld a,0
    ret z
    ld a,4
    ret
.nh:
    ; vertical si 2|dx| < |dy|
    add hl,hl
    ex de,hl
    or a
    sbc hl,de
    jr c,.diag
    jr z,.diag
    bit 1,c
    ld a,6
    ret z
    ld a,2
    ret
.diag:
    ld a,c
    ld hl,diag_tbl
    ld e,a
    ld d,0
    add hl,de
    ld a,(hl)
    ret
diag_tbl: db 7,5,1,3        ; (dx>=0,dy>=0) SE, (dx<0,dy>=0) SO, (dx>=0,dy<0) NE, (dx<0,dy<0) NO

eb_update:
    ld iy,eb_base
    ld b,EB_N
.lp:
    ld a,(iy+B_T)
    or a
    jr z,.nx0
    push bc
    cp 2
    jr c,.mv
    ld c,a
    ld a,(iy+B_VY)
    add a,2
    cp 64
    jr c,.g
    bit 7,a
    jr nz,.g
    ld a,64
.g:
    ld (iy+B_VY),a
    ld a,c
    cp 3
    jr nz,.mv
    ; bomba: explota al tocar suelo o plataforma (o un techo al subir)
    call bul_move
    ld l,(iy+B_XL)
    ld h,(iy+B_XH)
    ld a,(iy+B_Y)
    bit 7,(iy+B_VY)
    jr z,.dn
    sub 4
    call get_cls
    cp C_SOLID
    jr nz,.chk
    jr .boom
.dn:
    add a,4
    call get_cls
    or a
    jr z,.chk
.boom:
    ld l,(iy+B_XL)
    ld h,(iy+B_XH)
    ld a,(iy+B_Y)
    call fx_new
    ld a,SFX_EXPLODE
    call sfx_play
    ld (iy+B_T),0
    jr .nx
.mv:
    call bul_move
.chk:
    call bul_onscreen
    ld (iy+EB_SX),a
    jr z,.nx
    ld (iy+B_T),0
.nx:
    pop bc
.nx0:
    ld de,EB_SZ
    add iy,de
    djnz .lp
    ret

eb_draw:
    ld iy,eb_base
    ld b,EB_N
.lp:
    ld a,(S_EBUL+3)
    ld c,a
    ld a,(iy+B_T)
    or a
    jr z,.nx
    cp 3
    jr z,.bomb
    ld a,(iy+EB_SX)
    sub 4
    jr c,.nx
    ld e,a
    ld a,(iy+B_Y)
    sub 5
    cp 15
    jr c,.nx
    ld d,a
    call put_spr
.nx:
    ld de,EB_SZ
    add iy,de
    djnz .lp
    ret
.bomb:
    push bc
    ld c,(iy+EB_SX)
    ld b,0
    ld a,(iy+B_Y)
    ld e,AD_BOMB
    call act_def
    call draw_def
    pop bc
    jr .nx

eb_clear:
    ld hl,eb_base
    ld de,eb_base+1
    ld bc,EB_N*EB_SZ-1
    ld (hl),0
    ldir
    ret

; ================================================================== explosiones
; fx_new: HL = x del mundo, A = y (centro)
fx_new:
    push bc
    push de
    push iy
    ld iy,fx_base
    ld b,FX_N
.lp:
    ld c,a
    ld a,(iy+0)
    or a
    ld a,c
    jr z,.got
    ld de,FX_SZ
    add iy,de
    djnz .lp
    jr .x
.got:
    ld (iy+0),18
    ld (iy+1),l
    ld (iy+2),h
    ld (iy+3),a
.x:
    pop iy
    pop de
    pop bc
    ret

fx_update:
    ld hl,fx_base
    ld b,FX_N
    ld de,FX_SZ
.lp:
    ld a,(hl)
    or a
    jr z,.n
    dec (hl)
.n:
    add hl,de
    djnz .lp
    ret

fx_draw:
    ld iy,fx_base
    ld b,FX_N
.lp:
    ld a,(iy+0)
    or a
    jr z,.nx0
    push bc
    ld hl,S_EXPL3
    cp 7
    jr c,.d
    ld hl,S_EXPL2
    cp 13
    jr c,.d
    ld hl,S_EXPL1
.d:
    push hl
    ld l,(iy+1)
    ld h,(iy+2)
    ld de,(camx)
    or a
    sbc hl,de
    ld b,h
    ld c,l
    pop hl
    ld a,(iy+3)
    call draw_def
    pop bc
.nx0:
    ld de,FX_SZ
    add iy,de
    djnz .lp
    ret

; ================================================================== colisiones
; con 2 jugadores, cada uno comprueba sus choques en fotogramas alternos (las balas enemigas van
; a 2,4 px por fotograma como mucho: no atraviesan un cuerpo de 9 px en dos fotogramas)
collisions:
    call col_bullets
    ld a,(nplayers)
    cp 2
    jr z,.two
    ld ix,plr_base
    jp col_player
.two:
    ld a,(frame_lo)
    rrca
    ld ix,plr_base
    jp nc,col_player
    ld ix,plr2_base
    jp col_player

; col_bullets: balas de los jugadores contra el jefe y los enemigos
; (el laser recuerda el ultimo enemigo tocado en los bits 2-5 de B_DIR para no repetirlo)
col_bullets:
    ld iy,pb_base
    ld b,PB_N
.lp:
    push bc
    ld a,(iy+B_T)
    or a
    jp z,.nx
    ld a,(iy+B_SX)
    ld (hb_x),a         ; x de pantalla de la bala
    ld a,(iy+B_OWN)
    ld (kill_owner),a
    ld a,(iy+B_T)
    ld e,a
    ld d,0
    ld hl,bul_dmg-1
    add hl,de
    ld a,(hl)
    ld (dmg_amount),a
    ; jefe: punto debil (si esta activo) o cuerpo, que detiene la bala sin dano
    ld a,(boss_state)
    cp 2
    jr nz,.ents
    ld a,(boss_vuln)
    or a
    jr z,.body
    ld hl,boss_fx
    ld a,(hb_x)
    sub (hl)
    inc hl
    cp (hl)
    jr nc,.body
    inc hl
    ld a,(iy+B_Y)
    sub (hl)
    inc hl
    cp (hl)
    jr nc,.body
.bhit:
    ld a,(iy+B_T)
    cp 5
    jr z,.gboss
    call boss_damage
    ld (iy+B_T),0
    jp .nx
.gboss:
    call gren_explode   ; la granada estalla contra el jefe
    ld (iy+B_T),0
    jp .nx
.body:
    ld hl,boss_bx
    ld a,(hb_x)
    sub (hl)
    inc hl
    cp (hl)
    jr nc,.ents
    inc hl
    ld a,(iy+B_Y)
    sub (hl)
    inc hl
    cp (hl)
    jr nc,.ents
    ; en su ventana de vulnerabilidad, todo el cuerpo recibe dano
    ld a,(boss_vuln)
    or a
    jr nz,.bhit
    ld a,(iy+B_T)
    cp 5
    jr z,.gboss
    ld (iy+B_T),0
    jp .nx
.ents:
    ld a,(ebox_n)
    or a
    jr z,.nx
    ld b,a
    ld e,(iy+B_XL)
    ld d,(iy+B_XH)
    ld a,(iy+B_Y)
    ld (tmp3),a
    ld hl,ebox
.el:
    inc hl
    ld a,(hl)
    and EF_SHOOT
    jr z,.en6
    push hl
    inc hl
    ld a,e
    sub (hl)
    ld c,a
    inc hl
    ld a,d
    sbc a,(hl)
    jr nz,.miss
    inc hl
    ld a,c
    cp (hl)
    jr nc,.miss
    inc hl
    ld a,(tmp3)
    sub (hl)
    inc hl
    cp (hl)
    jr nc,.miss
    ; impacto
    pop hl
    push hl
    push bc
    push de
    dec hl
    ld a,(hl)           ; indice
    inc a
    ld c,a
    ; el laser no repite el mismo enemigo
    ld a,(iy+B_DIR)
    rrca
    rrca
    and 15
    cp c
    jr z,.cont
    ld a,(iy+B_DIR)
    and 3
    ld b,a
    ld a,c
    rlca
    rlca
    or b
    ld (iy+B_DIR),a
    ld a,c
    dec a
    call ent_ptr
    ld a,(ix+E_T)
    or a
    jr z,.cont
    ld a,(dmg_amount)
    call ent_damage
    ld a,(iy+B_T)
    cp 5
    jr nz,.ng
    call gren_explode
    ld (iy+B_T),0
    jr .gone
.ng:
    dec (iy+B_HITS)
    jr nz,.cont         ; el laser sigue
    ld (iy+B_T),0
.gone:
    pop de
    pop bc
    pop hl
    jr .nx
.cont:
    pop de
    pop bc
.miss:
    pop hl
.en6:
    ld a,l
    add a,6
    ld l,a
    djnz .el
.nx:
    ld de,PB_SZ
    add iy,de
    pop bc
    dec b
    jp nz,.lp
    ret

; ent_ptr: A = indice -> IX = entidad (conserva BC, DE)
ent_ptr:
    push de
    ld l,a
    ld h,0
    add hl,hl
    add hl,hl
    ld d,h
    ld e,l
    add hl,hl
    add hl,hl
    add hl,de           ; *20
    ld de,ent_base
    add hl,de
    push hl
    pop ix
    pop de
    ret

bul_dmg: db 1,1,1,3,4

; col_player: IX = jugador activo contra balas enemigas, enemigos, aros, objetos y latigo
col_player:
    ld a,(ix+P_ON)
    or a
    ret z
    ld a,(ix+P_ST)
    or a
    ret nz
    call player_box
    ; balas enemigas (punto en la caja)
    ld iy,eb_base
    ld b,EB_N
.bl:
    push bc
    ld a,(iy+B_T)
    or a
    jr z,.bn
    ld a,(iy+EB_SX)
    ld hl,hb_x
    sub (hl)
    ld hl,hb_w
    cp (hl)
    jr nc,.bn
    ld a,(iy+B_Y)
    ld hl,hb_y
    sub (hl)
    ld hl,hb_h
    cp (hl)
    jr nc,.bn
    ld a,(ix+P_INV)
    or a
    jr nz,.bn
    ld (iy+B_T),0
    call player_kill
.bn:
    ld de,EB_SZ
    add iy,de
    pop bc
    djnz .bl
    ; latigo del jefe
    call boss_touch
    ; enemigos y objetos (cajas cacheadas)
    ld hl,(camx)
    ld a,(hb_x)
    add a,l
    ld l,a
    jr nc,.pl
    inc h
.pl:
    ld (tmp16b),hl      ; izquierda del jugador en el mundo
    ld a,(ebox_n)
    or a
    ret z
    ld b,a
    ld hl,ebox
.el:
    inc hl
    ld a,(hl)
    and EF_KILL|EF_PICK|EF_HOOP
    jr z,.en6
    ld (tmp1),a
    push hl
    push bc
    inc hl
    ld e,(hl)
    inc hl
    ld d,(hl)
    inc hl
    ld c,(hl)           ; ancho
    inc hl
    push hl
    ; x: t = izq_ent - izq_jug + ancho - 1 < ancho + ancho_jug - 1
    ex de,hl
    ld de,(tmp16b)
    or a
    sbc hl,de
    ld e,c
    ld d,0
    add hl,de
    dec hl
    ld a,(hb_w)
    add a,c
    dec a
    ld e,a
    or a
    sbc hl,de
    pop hl
    jr nc,.no
    ; y
    ld a,(hb_y)
    ld d,a
    ld a,(hl)           ; arriba
    inc hl
    ld c,(hl)           ; alto
    sub d
    add a,c
    dec a
    ld e,a
    ld a,(hb_h)
    add a,c
    dec a
    ld d,a
    ld a,e
    cp d
    jr nc,.no
    ; contacto
    pop bc
    pop hl
    push hl
    push bc
    dec hl
    ld a,(hl)           ; indice
    push ix
    call ent_ptr
    push ix
    pop iy
    pop ix
    ld a,(iy+E_T)
    or a
    jr z,.no
    ld a,(tmp1)
    bit 2,a
    jr nz,.pick
    bit 3,a
    jr nz,.hoop
    call player_kill
    jr .no
.pick:
    call item_pickup
    jr .no
.hoop:
    call hoop_touch
.no:
    pop bc
    pop hl
    ld a,(ix+P_ST)
    or a
    ret nz              ; el jugador ha caido
.en6:
    ld a,l
    add a,6
    ld l,a
    djnz .el
    ret
