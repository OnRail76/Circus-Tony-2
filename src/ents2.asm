; ents2.asm - actos 3-5: marionetas, plataformas de feria y dimensionales, trapecios, octolings, ruedas
; de fuego, minijefes (marioneta gigante, dos cuchillas, mascara dimensional) y los proyectiles grandes
; de los jefes (guantes, cuchillas que caen, pendulos, tentaculos y globos bomba). IX = entidad.

; ------------------------------------------------------------------ definiciones de cada acto
AD_CLOWN    equ 0       ; E1 E2 W1 W2
AD_THROW    equ 8       ; lanzando E, W
AD_BOMB     equ 12
AD_BAT      equ 14      ; E1 E2 W1 W2
AD_STILT    equ 22      ; E1 E2 W1 W2
AD_PLAT     equ 30
AD_RIFLE    equ 32      ; 10 direcciones (E NE N N' NO O SO S S' SE)
act_defs_tbl: dw ad1,ad2,ad3,ad4,ad5
ad1: dw S_CLOWN_E1,S_CLOWN_E2,S_CLOWN_W1,S_CLOWN_W2,S_CLOWN_THROW_E,S_CLOWN_THROW_W,S_BOMB
     dw S_BAT_E1,S_BAT_E2,S_BAT_W1,S_BAT_W2,S_STILT_E1,S_STILT_E2,S_STILT_W1,S_STILT_W2,S_BOMB
     dw S_RIFLE_E_R,S_RIFLE_NE_R,S_RIFLE_N_R,S_RIFLE_N_L,S_RIFLE_NW_L,S_RIFLE_W_L,S_RIFLE_SW_L,S_RIFLE_S_R,S_RIFLE_S_L,S_RIFLE_SE_R
ad2: dw S_CLOWN_E1,S_CLOWN_E2,S_CLOWN_W1,S_CLOWN_W2,S_CLOWN_THROW_E,S_CLOWN_THROW_W,S_BOMB
     dw S_BAT_E1,S_BAT_E2,S_BAT_W1,S_BAT_W2,S_STILT_E1,S_STILT_E2,S_STILT_W1,S_STILT_W2,S_BOMB
     dw S_BOMB,S_BOMB,S_BOMB,S_BOMB,S_BOMB,S_BOMB,S_BOMB,S_BOMB,S_BOMB,S_BOMB
ad3: dw S_CLOWN3_E1,S_CLOWN3_E2,S_CLOWN3_W1,S_CLOWN3_W2,S_CLOWN3_THROW_E,S_CLOWN3_THROW_W,S_BOMB3
     dw S_BOMB3,S_BOMB3,S_BOMB3,S_BOMB3,S_BOMB3,S_BOMB3,S_BOMB3,S_BOMB3,S_PLAT3
     dw S_RIFLE3_E_R,S_RIFLE3_NE_R,S_RIFLE3_N_R,S_RIFLE3_N_R,S_RIFLE3_NW_L,S_RIFLE3_W_L,S_RIFLE3_W_L,S_RIFLE3_E_R,S_RIFLE3_W_L,S_RIFLE3_E_R
ad4: dw S_BAR,S_BAR,S_BAR,S_BAR,S_BAR,S_BAR,S_BAR
     dw S_BAT4_E1,S_BAT4_E2,S_BAT4_W1,S_BAT4_W2,S_STILT4_E1,S_STILT4_E2,S_STILT4_W1,S_STILT4_W2,S_BAR
     dw S_BAR,S_BAR,S_BAR,S_BAR,S_BAR,S_BAR,S_BAR,S_BAR,S_BAR,S_BAR
ad5: dw S_CLOWN5_E1,S_CLOWN5_E2,S_CLOWN5_W1,S_CLOWN5_W2,S_CLOWN5_THROW_E,S_CLOWN5_THROW_W,S_BOMB5
     dw S_BAT5_E1,S_BAT5_E2,S_BAT5_W1,S_BAT5_W2,S_BOMB5,S_BOMB5,S_BOMB5,S_BOMB5,S_PLAT5
     dw S_BOMB5,S_BOMB5,S_BOMB5,S_BOMB5,S_BOMB5,S_BOMB5,S_BOMB5,S_BOMB5,S_BOMB5,S_BOMB5

; act_defs_init: al empezar el acto
act_defs_init:
    ld a,(cur_level)
    dec a
    add a,a
    ld e,a
    ld d,0
    ld hl,act_defs_tbl
    add hl,de
    ld a,(hl)
    inc hl
    ld h,(hl)
    ld l,a
    ld (act_defs),hl
    xor a
    ld (erase_n),a
    ret

; act_def: E = campo -> HL = definicion (conserva A y BC)
act_def:
    push af
    push de
    ld hl,(act_defs)
    ld d,0
    add hl,de
    ld a,(hl)
    inc hl
    ld h,(hl)
    ld l,a
    pop de
    pop af
    ret

; act_anim: E = campo de una tabla de 4 (E1 E2 W1 W2), segun el signo de E_VX; A = y, BC = x
act_anim:
    bit 7,(ix+E_VX)
    jr z,.e
    inc e
    inc e
    inc e
    inc e
.e:
    bit 3,(ix+E_AN)
    jr z,.f
    inc e
    inc e
.f:
    call act_def
    jp draw_def

; tablas de oscilacion (32 pasos)
sin32_24: db 0,5,9,13,17,20,22,24,24,24,22,20,17,13,9,5,0,251,247,243,239,236,234,232,232,232,234,236,239,243,247,251
car32:    db 0,0,1,3,5,7,10,13,16,19,22,25,27,29,31,32,32,32,31,29,27,25,22,19,16,13,10,7,5,3,1,0
sin32_56: db 0,11,21,31,40,47,52,55,56,55,52,47,40,31,21,11,0,245,235,225,216,209,204,201,200,201,204,209,216,225,235,245
lift32:   db 0,3,6,9,12,14,16,16,17,16,16,14,12,9,6,3,0,3,6,9,12,14,16,16,17,16,16,14,12,9,6,3
sin32_64: db 0,12,24,36,45,53,59,63,64,63,59,53,45,36,24,12,0,244,232,220,211,203,197,193,192,193,197,203,211,220,232,244
lift64:   db 0,4,9,12,16,19,21,22,22,22,21,19,16,12,9,4,0,4,9,12,16,19,21,22,22,22,21,19,16,12,9,4

; tbl_at: HL = tabla, A = indice (0..31) -> A = valor
tbl_at:
    and 31
    add a,l
    ld l,a
    jr nc,.n
    inc h
.n:
    ld a,(hl)
    ret

; pivot_set: guarda la x de aparicion como pivote (E_DIR = bajo, E_B = alto)
pivot_set:
    ld a,(ix+E_XL)
    ld (ix+E_DIR),a
    ld a,(ix+E_XH)
    ld (ix+E_B),a
    ret
; pivot_x: A = desplazamiento con signo -> X = pivote + A
pivot_x:
    ld e,a
    rla
    sbc a,a
    ld d,a
    ld l,(ix+E_DIR)
    ld h,(ix+E_B)
    add hl,de
    ld (ix+E_XL),l
    ld (ix+E_XH),h
    ret

; count_type: C = tipo -> A = cuantos hay vivos
count_type:
    push ix
    ld ix,ent_base
    ld b,ENT_N
    ld e,0
.lp:
    ld a,(ix+E_T)
    cp c
    jr nz,.n
    inc e
.n:
    push de
    ld de,ENT_SZ
    add ix,de
    pop de
    djnz .lp
    pop ix
    ld a,e
    ret

; aim_dir: HL = x del mundo, A = y, IY = jugador -> A = direccion 0..7 (y deja tmp16/tmp3 para eb_dir)
aim_dir:
    ld (tmp16),hl
    ld (tmp3),a
    ld e,(iy+P_XL)
    ld d,(iy+P_XH)
    ex de,hl
    or a
    sbc hl,de
    push hl
    ld a,(iy+P_Y)
    sub 9
    ld e,a
    ld d,0
    ld a,(tmp3)
    ld l,a
    ld h,0
    ex de,hl
    or a
    sbc hl,de
    ex de,hl
    pop hl
    jp dir8

; fan3: A = direccion central (tmp16/tmp3 = origen): tres balas
fan3:
    push af
    dec a
    and 7
    call eb_dir
    pop af
    push af
    call eb_dir
    pop af
    inc a
    and 7
    jp eb_dir

; ent_xy_world: IX -> HL = x del mundo
ent_xw:
    ld l,(ix+E_XL)
    ld h,(ix+E_XH)
    ret

; ================================================================== MARIONETA DEL TECHO
; E_B = y del techo (aparicion), E_TM temporizador. Estados: 1 arriba, 2 bajando, 3 colgando, 4 subiendo
puppet_upd:
    inc (ix+E_AN)
    ld a,(ix+E_ST)
    or a
    jr nz,.s
    ld a,(ix+E_Y)
    ld (ix+E_B),a
    add a,30
    ld (ix+E_Y),a
    ld (ix+E_ST),1
    ld (ix+E_TM),30
.s:
    ; deriva hacia el objetivo
    call ent_target
    jr c,.mv
    ld a,(ix+E_ST)
    cp 3
    jr z,.mv            ; colgando: quieta
    bit 7,h
    ld a,7
    jr z,.d
    ld a,-7
.d:
    ld (ix+E_VX),a
    call ent_movex
.mv:
    ld a,(ix+E_TM)
    or a
    jr z,.t0
    dec (ix+E_TM)
.t0:
    ld a,(ix+E_ST)
    cp 1
    jr z,.up
    cp 2
    jr z,.down
    cp 3
    jr z,.hang
    ; subiendo
    dec (ix+E_Y)
    ld a,(ix+E_B)
    add a,30
    cp (ix+E_Y)
    ret c
    ld (ix+E_ST),1
    ld (ix+E_TM),70
    ret
.up:
    ld a,(ix+E_TM)
    or a
    ret nz
    call ent_target
    ret c
    ; cerca en horizontal (32 px): se deja caer
    ld de,32
    add hl,de
    ld a,h
    or a
    ret nz
    ld a,l
    cp 64
    ret nc
    ld (ix+E_ST),2
    ld a,(iy+P_Y)
    sub 2
    cp 150
    jr c,.lim
    ld a,150
.lim:
    ld (ix+E_A),a       ; altura a la que baja
    ld a,SFX_WHIP
    jp sfx_play
.down:
    ld a,(ix+E_Y)
    add a,3
    ld (ix+E_Y),a
    cp (ix+E_A)
    ret c
    ld (ix+E_ST),3
    ld (ix+E_TM),36
    ret
.hang:
    ld a,(ix+E_TM)
    or a
    ret nz
    ld (ix+E_ST),4
    ret

puppet_draw:
    push bc
    push af
    ; hilo desde el techo hasta la cabeza (cada 8 px)
    ld d,a
    sub 22
    ld e,a              ; e = y de la cabeza
    ld a,(ix+E_B)
.str:
    cp e
    jr nc,.body
    push af
    push de
    push bc
    ld hl,S_STRING
    call draw_def
    pop bc
    pop de
    pop af
    add a,8
    jr .str
.body:
    pop af
    pop bc
    ld e,a
    ld hl,puppet_defs
    bit 7,(ix+E_VX)
    jr z,.e
    ld hl,puppet_defs+4
.e:
    ld a,e
    jp anim2_draw
puppet_defs: dw S_PUPPET_E1,S_PUPPET_E2,S_PUPPET_W1,S_PUPPET_W2

; ================================================================== PLATAFORMAS
; Suben y bajan desde su altura base (E_B). E_A: bits 0-1 fase; si el bit 7 esta puesto (plataforma
; dimensional de 32 px), bits 2-3 velocidad (0 lenta, 1 media, 2 rapida) y bits 4-5 recorrido
; (0 = 32 px, 1 = 16 px, 2 = 8 px). Sin bit 7 (carrusel): velocidad media y 32 px.
plat_upd:
    ld a,(ix+E_ST)
    or a
    jr nz,.s
    ld a,(ix+E_Y)
    ld (ix+E_B),a
    ld (ix+E_ST),3      ; siempre solida
.s:
    ld c,(ix+E_A)
    ld d,1
    ld e,0
    bit 7,c
    jr z,.go
    ld a,c
    rrca
    rrca
    and 3
    ld d,a
    ld a,c
    rrca
    rrca
    rrca
    rrca
    and 3
    ld e,a
.go:
    ld a,3
    sub d
    ld b,a
    ld a,(frame_lo)
.sh:
    srl a
    djnz .sh
    ld b,a
    ld a,c
    and 3
    add a,a
    add a,a
    add a,a
    add a,b
    ld hl,car32
    call tbl_at
    inc e
.sr:
    dec e
    jr z,.y
    srl a
    jr .sr
.y:
    add a,(ix+E_B)
    ld (ix+E_Y),a
    ret

plat_draw:
    ld e,AD_PLAT
    call act_def
    jp draw_def

; plat_land: IX = jugador cayendo, pl_newy = nueva y de los pies -> C si aterriza en una plataforma
plat_land:
    ld a,(ix+P_DROP)
    or a
    ret nz
    ld iy,ent_base
    ld b,ENT_N
.lp:
    ld a,(iy+E_T)
    cp T_PLAT
    jr nz,.nx
    bit 1,(iy+E_ST)
    jr z,.nx
    call plat_over
    jr nc,.nx
    ld a,(iy+E_Y)
    dec a
    ld c,a
    ld a,(ix+P_Y)
    cp c
    jr z,.ok
    jr nc,.nx           ; ya estaba por debajo
.ok:
    ld a,(pl_newy)
    cp c
    jr c,.nx            ; aun no llega
    ld (ix+P_Y),c
    xor a
    ld (ix+P_YF),a
    ld (ix+P_VYL),a
    ld (ix+P_VYH),a
    inc a
    ld (ix+P_GROUND),a
    ld a,ENT_N+1
    sub b
    ld (ix+P_PLAT),a
    scf
    ret
.nx:
    ld de,ENT_SZ
    add iy,de
    djnz .lp
    or a
    ret

; plat_over: IX jugador, IY plataforma -> C si los pies estan sobre ella (|dx| < 14)
plat_over:
    ld l,(ix+P_XL)
    ld h,(ix+P_XH)
    ld e,(iy+E_XL)
    ld d,(iy+E_XH)
    or a
    sbc hl,de
    ld c,14             ; carrusel: 24 px (+2 de margen por lado)
    bit 7,(iy+E_A)
    jr z,.w
    ld c,18             ; dimensional: 32 px
.w:
    ld e,c
    ld d,0
    add hl,de
    ld a,h
    or a
    ret nz              ; NC
    ld a,l
    sla c
    cp c
    ret

; plat_follow: IX = jugador sobre la plataforma P_PLAT -> NZ si sigue encima (le coloca la y)
plat_follow:
    ld a,(ix+P_PLAT)
    dec a
    call ent_iy
    ld a,(iy+E_T)
    cp T_PLAT
    jr nz,.off
    bit 1,(iy+E_ST)
    jr z,.off
    call plat_over
    jr nc,.off
    ld a,(iy+E_Y)
    dec a
    ld (ix+P_Y),a
    ld (ix+P_YF),0
    or 1
    ret
.off:
    ld (ix+P_PLAT),0
    xor a
    ret

; ent_iy: A = indice -> IY = entidad
ent_iy:
    ld l,a
    ld h,0
    add hl,hl
    add hl,hl
    ld e,l
    ld d,h
    add hl,hl
    add hl,hl
    add hl,de
    ld de,ent_base
    add hl,de
    push hl
    pop iy
    ret

; ================================================================== TRAPECIO
; barra que va y viene 24 px a cada lado del pivote; E_Y = altura de la barra
trap_upd:
    ld a,(ix+E_ST)
    or a
    jr nz,.s
    call pivot_set
    ld (ix+E_ST),1
.s:
    ld a,(ix+E_A)
    and 3
    add a,a
    add a,a
    add a,a
    ld c,a
    ld a,(frame_lo)
    rrca
    rrca
    and 63
    add a,c
    ld hl,sin32_24
    call tbl_at
    jp pivot_x

trap_draw:
    push af
    push bc
    ; cuerdas punteadas desde arriba (cada 16 px)
    ld d,a
    ld a,24
.r:
    cp d
    jr nc,.bar
    push af
    push de
    push bc
    ld hl,S_ROPE
    call draw_def
    pop bc
    pop de
    pop af
    add a,16
    jr .r
.bar:
    pop bc
    pop af
    ld hl,S_BAR
    jp draw_def

; trap_grab: IX = jugador en el aire con 2 pulsado -> se agarra a una barra cercana
trap_grab:
    ld iy,ent_base
    ld b,ENT_N
.lp:
    ld a,(iy+E_T)
    cp T_TRAP
    jr nz,.nx
    ; manos (pies - 22) a menos de 10 px de la barra
    ld a,(ix+P_Y)
    sub 22
    sub (iy+E_Y)
    add a,10
    cp 20
    jr nc,.nx
    ld l,(ix+P_XL)
    ld h,(ix+P_XH)
    ld e,(iy+E_XL)
    ld d,(iy+E_XH)
    or a
    sbc hl,de
    ld de,16
    add hl,de
    ld a,h
    or a
    jr nz,.nx
    ld a,l
    cp 32
    jr nc,.nx
    ld a,ENT_N+1
    sub b
    ld (ix+P_HANG),a
    xor a
    ld (ix+P_VYL),a
    ld (ix+P_VYH),a
    ld (ix+P_PLAT),a
    ld a,SFX_PING
    jp sfx_play
.nx:
    ld de,ENT_SZ
    add iy,de
    djnz .lp
    ret

; pl_hang_pos: IX = jugador colgado -> sigue a la barra (o se suelta si ya no esta)
pl_hang_pos:
    ld a,(ix+P_HANG)
    dec a
    call ent_iy
    ld a,(iy+E_T)
    cp T_TRAP
    jr z,.ok
    ld (ix+P_HANG),0
    ret
.ok:
    ld a,(iy+E_Y)
    add a,22
    ld (ix+P_Y),a
    xor a
    ld (ix+P_YF),a
    ld (ix+P_VYL),a
    ld (ix+P_VYH),a
    ld (ix+P_GROUND),a
    ld de,9
    ld a,(ix+P_FACE)
    or a
    jr z,.r
    ld de,-8
.r:
    ld l,(iy+E_XL)
    ld h,(iy+E_XH)
    add hl,de
    ld (ix+P_XL),l
    ld (ix+P_XH),h
    ret

; ================================================================== OCTOLING (vuela hacia el jugador)
octo_upd:
    inc (ix+E_AN)
    ld a,(ix+E_ST)
    or a
    jr nz,.s
    inc (ix+E_ST)
    ld a,(ix+E_Y)
    ld (ix+E_B),a
.s:
    ld a,(ix+E_AN)
    and 1
    jr nz,.mv
    call ent_target
    jr c,.mv
    ld a,(ix+E_VX)
    bit 7,h
    jr nz,.l
    cp 16
    jr z,.y
    inc a
    jr .vx
.l:
    cp -16
    jr z,.y
    dec a
.vx:
    ld (ix+E_VX),a
.y:
    ld a,(iy+P_Y)
    sub 14
    cp (ix+E_B)
    jr z,.mv
    jr c,.u
    inc (ix+E_B)
    jr .mv
.u:
    dec (ix+E_B)
.mv:
    call ent_movex
    ld a,(ix+E_AN)
    rrca
    rrca
    and 15
    ld e,a
    ld d,0
    ld hl,bob_tbl
    add hl,de
    ld a,(ix+E_B)
    add a,(hl)
    ld (ix+E_Y),a
    ret

octo_draw:
    ld hl,octo_defs
    bit 7,(ix+E_VX)
    jp z,anim2_draw
    ld hl,octo_defs+4
    jp anim2_draw
octo_defs: dw S_OCTO_E1,S_OCTO_E2,S_OCTO_W1,S_OCTO_W2

; ================================================================== RUEDA DE FUEGO (rueda por el suelo)
wheel_upd:
    inc (ix+E_AN)
    inc (ix+E_AN)
    ld a,(ix+E_ST)
    or a
    jr nz,.s
    inc (ix+E_ST)
    call ent_face_tgt
    or a
    ld a,26
    jr z,.d
    ld a,-26
.d:
    ld (ix+E_VX),a
.s:
    call ent_wall
    jr nz,.go
    ld a,(ix+E_VX)
    neg
    ld (ix+E_VX),a
.go:
    call ent_movex
    jp ent_fall

wheel_draw:
    ld hl,wheel_defs
    bit 7,(ix+E_VX)
    jp z,anim2_draw
    ld hl,wheel_defs+4
    jp anim2_draw
wheel_defs: dw S_WHEEL_E1,S_WHEEL_E2,S_WHEEL_W1,S_WHEEL_W2

; ================================================================== MINIJEFES (nucleos de tiles)
; minijefe de los actos 3-5 (param bit 6): 1 marioneta gigante, 2 dos cuchillas, 3 mascara
mini2_spawn:            ; IX = el disparador T_MINI, DE = x, B = y
    ld a,(ix+E_A)
    and 3
    cp 2
    jr z,.blades
    ld c,T_PCORE
    ld a,26
    jr c,.one
    ld c,T_MASK
    ld a,32
.one:
    push af
    ld a,1
    ld (mini_left),a
    pop af
    jp ent_spawn
.blades:
    ld a,2
    ld (mini_left),a
    push de
    push bc
    ld hl,-40
    add hl,de
    ex de,hl
    ld c,T_BLADE
    ld a,15
    call ent_spawn
    pop bc
    pop de
    ld hl,40
    add hl,de
    ex de,hl
    ld c,T_BLADE
    ld a,15
    call ent_spawn
    ret z
    ld de,E_TGT
    add hl,de
    ld (hl),16          ; la segunda va en contrafase
    ret

; nucleo: E_A = vida al aparecer; E_TM = siguiente ataque; E_DIR alterna los ataques
core_init:
    ld a,(ix+E_ST)
    or a
    ret nz
    inc (ix+E_ST)
    ld a,(ix+E_A)
    ld (ix+E_HP),a
    ld (ix+E_TM),60
    ret

pcore_upd:
    call core_init
    dec (ix+E_TM)
    ret nz
    ld a,(difficulty)
    or a
    ld a,75
    jr z,.t
    ld a,58
.t:
    ld (ix+E_TM),a
    ld a,(ix+E_DIR)
    xor 1
    ld (ix+E_DIR),a
    jr z,.puppet
    ; abanico de tres balas desde la boca
    call ent_target
    ret c
    call ent_xw
    ld a,(ix+E_Y)
    add a,10
    call aim_dir
    call fan3
    ld a,SFX_SHOOT
    jp sfx_play
.puppet:
    ld c,T_PUPPET
    call count_type
    cp 2
    ret nc
    call ent_target
    ret c
    ld e,(iy+P_XL)
    ld d,(iy+P_XH)
    ld b,40
    ld c,T_PUPPET
    xor a
    call ent_spawn
    ld a,SFX_ROAR
    jp sfx_play

mask_upd:
    call core_init
    dec (ix+E_TM)
    ret nz
    ld a,(difficulty)
    or a
    ld a,80
    jr z,.t
    ld a,62
.t:
    ld (ix+E_TM),a
    ld a,(ix+E_DIR)
    xor 1
    ld (ix+E_DIR),a
    call ent_xw
    ld (tmp16),hl
    ld a,(ix+E_Y)
    ld (tmp3),a
    jr z,.aim
    ; rafaga radial parcial: hacia abajo y a los lados
    ld a,3
.rl:
    push af
    call eb_dir
    pop af
    inc a
    cp 8
    jr c,.rl
    xor a
    call eb_dir
    ld a,SFX_LASER
    jp sfx_play
.aim:
    call ent_target
    ret c
    call ent_xw
    ld a,(ix+E_Y)
    call aim_dir
    call fan3
    ld a,SFX_SHOOT
    jp sfx_play

; ================================================================== CUCHILLA PENDULAR (minijefe del acto 4)
; pivote = x de aparicion, E_Y de aparicion = y del pivote (E_A guarda la vida al principio)
blade_upd:
    ld a,(ix+E_ST)
    or a
    jr nz,.s
    inc (ix+E_ST)
    ld a,(ix+E_A)
    ld (ix+E_HP),a
    call pivot_set
    ld a,(ix+E_Y)
    ld (ix+E_VY),a      ; y del pivote
.s:
    ld a,(frame_lo)
    rrca
    rrca
    and 63
    add a,(ix+E_TGT)
    ld (ix+E_AN),a
    ld hl,sin32_56
    call tbl_at
    call pivot_x
    ld a,(ix+E_AN)
    ld hl,lift32
    call tbl_at
    ld c,a
    ld a,(ix+E_VY)
    add a,84
    sub c
    ld (ix+E_Y),a
    ret

blade_draw:
    ld d,a
    ld e,(ix+E_VY)      ; y del pivote
    ld hl,S_BLADE_S
; pend_draw: HL = cuchilla, D = y, E = y del pivote, BC = x de pantalla; tres eslabones de cadena
pend_draw:
    ld (pd_def),hl
    ld (pd_bx),bc
    ld a,d
    ld (pd_by),a
    ld a,e
    ld (pd_py),a
    ld l,(ix+E_DIR)
    ld h,(ix+E_B)
    ld de,(camx)
    or a
    sbc hl,de
    ld (pd_px),hl
    ld a,1
.ch:
    ld (pd_k),a
    call chain_pt
    ld a,(pd_k)
    inc a
    cp 4
    jr c,.ch
    ld bc,(pd_bx)
    ld a,(pd_by)
    ld hl,(pd_def)
    jp draw_def

chain_pt:
    ld a,(pd_by)
    ld hl,pd_py
    sub (hl)
    srl a
    srl a
    ld e,a
    ld a,(pd_k)
    ld b,a
    xor a
.my:
    add a,e
    djnz .my
    ld hl,pd_py
    add a,(hl)
    ld (pd_y),a
    ld hl,(pd_bx)
    ld de,(pd_px)
    or a
    sbc hl,de
    sra h
    rr l
    sra h
    rr l
    ex de,hl
    ld a,(pd_k)
    ld b,a
    ld hl,(pd_px)
.mx:
    add hl,de
    djnz .mx
    ld b,h
    ld c,l
    ld a,(pd_y)
    ld hl,S_CHAIN
    jp draw_def

; ================================================================== GUANTE DE GRIN
; E_A: bit 0 = sale por la izquierda (va a la derecha); bit 1 = anticipacion corta
glove_upd:
    ld a,(ix+E_ST)
    or a
    jr nz,.s
    inc (ix+E_ST)
    ld a,30
    bit 1,(ix+E_A)
    jr z,.t
    ld a,20
.t:
    ld (ix+E_TM),a
.s:
    ld a,(ix+E_TM)
    or a
    jr z,.go
    dec (ix+E_TM)
    ret nz
    ld a,(difficulty)
    or a
    ld a,40
    jr z,.v
    ld a,48
.v:
    bit 0,(ix+E_A)
    jr nz,.r
    neg
.r:
    ld (ix+E_VX),a
    ld a,SFX_WHIP
    jp sfx_play
.go:
    jp ent_movex

glove_draw:
    ld d,a
    ld a,(ix+E_TM)
    or a
    jr z,.d
    ; anticipacion: tiembla y avisa
    ld a,(frame_lo)
    and 2
    jr z,.d
    inc bc
    inc bc
    push bc
    push de
    ld a,d
    sub 20
    ld hl,S_WARN
    call draw_def
    pop de
    pop bc
.d:
    ld a,d
    ld hl,S_GLOVE_W
    bit 0,(ix+E_A)
    jp z,draw_def
    ld hl,S_GLOVE_E
    jp draw_def

; ================================================================== CUCHILLA QUE CAE (Verdugo)
; 1 sombra en el suelo (40 ticks), 2 cae, 3 clavada
fblade_upd:
    ld a,(ix+E_ST)
    or a
    jr nz,.s
    inc (ix+E_ST)
    ld (ix+E_TM),40
    ld (ix+E_Y),30
.s:
    ld a,(ix+E_ST)
    cp 2
    jr z,.fall
    jr nc,.stuck
    dec (ix+E_TM)
    ret nz
    ld (ix+E_ST),2
    ld (ix+E_Y),24
    ret
.fall:
    ld a,(ix+E_Y)
    add a,6
    ld (ix+E_Y),a
    cp 146
    ret c
    ld (ix+E_Y),146
    ld (ix+E_ST),3
    ld (ix+E_TM),18
    ld a,SFX_DENY
    jp sfx_play
.stuck:
    dec (ix+E_TM)
    ret nz
    ld (ix+E_T),0
    ret

fblade_draw:
    ld d,a
    ld a,(ix+E_ST)
    cp 1
    jr nz,.b
    ld a,(frame_lo)
    and 4
    ret z
    ld a,157
    ld hl,S_SHADOW
    jp draw_def
.b:
    ld a,d
    ld hl,S_BLADE_S
    jp draw_def

; ================================================================== PENDULO (Verdugo, acto 3)
; E_A = lado (0 izquierda, 1 derecha); una oscilacion completa y se retira
pend_upd:
    ld a,(ix+E_ST)
    or a
    jr nz,.s
    inc (ix+E_ST)
    call pivot_set
    ld (ix+E_VY),16     ; y del pivote
    ld (ix+E_TM),128
    ld (ix+E_AN),8      ; empieza en el extremo derecho
.s:
    dec (ix+E_TM)
    jr nz,.m
    ld (ix+E_T),0
    ret
.m:
    ld a,(ix+E_TM)
    and 3
    jr nz,.p
    inc (ix+E_AN)
.p:
    ld a,(ix+E_AN)
    ld hl,sin32_64
    call tbl_at
    call pivot_x
    ld a,(ix+E_AN)
    ld hl,lift64
    call tbl_at
    ld c,a
    ld a,132
    sub c
    ld (ix+E_Y),a
    ret

pend_draw_e:
    ld d,a
    ld e,(ix+E_VY)
    ld hl,S_BLADE_S
    jp pend_draw

; ================================================================== TENTACULO (Octoking)
; 1 aviso en el suelo 45 ticks, 2 sube, 3 arriba 30 ticks, 4 baja
TENT_DOWN equ 207
tent_upd:
    ld a,(ix+E_ST)
    or a
    jr nz,.s
    inc (ix+E_ST)
    ld (ix+E_TM),45
    ld (ix+E_Y),TENT_DOWN+3
.s:
    ld a,(ix+E_ST)
    cp 2
    jr z,.up
    cp 3
    jr z,.hold
    jr nc,.down
    dec (ix+E_TM)
    ret nz
    ld (ix+E_ST),2
    ld (ix+E_Y),TENT_DOWN
    ld a,SFX_ROAR
    jp sfx_play
.up:
    ld a,(ix+E_Y)
    sub 6
    ld (ix+E_Y),a
    cp 160
    ret nc
    ld (ix+E_Y),159
    ld (ix+E_ST),3
    ld (ix+E_TM),30
    ret
.hold:
    dec (ix+E_TM)
    ret nz
    ld (ix+E_ST),4
    ret
.down:
    ld a,(ix+E_Y)
    add a,4
    ld (ix+E_Y),a
    cp TENT_DOWN
    ret c
    ld (ix+E_T),0
    ret

tent_draw:
    ld d,a
    ld a,(ix+E_ST)
    cp 1
    jr nz,.t
    ld a,(frame_lo)
    and 4
    ret z
    ld a,150
    ld hl,S_WARN
    jp draw_def
.t:
    ; dos tramos de 24 px por encima del suelo
    ld a,d
    sub 48
    cp 156
    ret nc
    push bc
    push de
    ld hl,S_TENT
    call draw_def
    pop de
    pop bc
    ld a,d
    sub 24
    cp 156
    ret nc
    ld hl,S_TENT
    jp draw_def

; ================================================================== GLOBO BOMBA (Grin)
bbomb_upd:
    ld a,(ix+E_YF)
    add a,6
    ld b,a
    and 15
    ld (ix+E_YF),a
    ld a,b
    rrca
    rrca
    rrca
    rrca
    and 15
    add a,(ix+E_Y)
    ld (ix+E_Y),a
    cp 146
    ret c
    ; toca el suelo: explota y suelta dos balas rasantes
    call ent_xw
    ld a,(ix+E_Y)
    call fx_new
    ld a,SFX_EXPLODE
    call sfx_play
    call ent_xw
    push hl
    ld a,152
    ld de,$E000         ; vx -2, vy 0
    ld c,1
    call eb_new
    pop hl
    ld a,152
    ld de,$2000
    ld c,1
    call eb_new
    ld (ix+E_T),0
    ret

bbomb_draw:
    push bc
    push af
    sub 6
    ld hl,S_BALLOON1
    call draw_def
    pop af
    pop bc
    add a,8
    ld e,AD_BOMB
    call act_def
    jp draw_def

; ================================================================== borrado del minijefe de tiles
; erase_start: borra el rectangulo de la cabecera (+40: columna 0, columna 1, fila 0, fila 1)
erase_start:
    ld a,(LV_HDR+40)
    or a
    ret z
    ld (erase_c),a
    ld a,(LV_HDR+42)
    ld (erase_r),a
    ld a,1
    ld (erase_n),a
    ret

; erase_step: hasta 8 celdas por fotograma
erase_step:
    ld a,(erase_n)
    or a
    ret z
    ld b,8
.lp:
    ld a,(patch_n)
    cp 20
    ret nc
    push bc
    ld a,(erase_c)
    ld d,a
    ld a,(erase_r)
    add a,2
    ld e,a
    ld a,(LV_HDR+61)
    ld c,0
    call patch_screen
    pop bc
    ld a,(erase_r)
    inc a
    ld (erase_r),a
    ld hl,LV_HDR+43
    cp (hl)
    jr c,.n
    jr z,.n
    ld a,(LV_HDR+42)
    ld (erase_r),a
    ld a,(erase_c)
    inc a
    ld (erase_c),a
    ld hl,LV_HDR+41
    cp (hl)
    jr c,.n
    jr z,.n
    xor a
    ld (erase_n),a
    ret
.n:
    djnz .lp
    ret

; mini2_die: IX = parte del minijefe que cae (explosiones grandes; borra el dibujo si es de tiles)
mini2_die:
    ld a,SFX_EXPLODE
    call sfx_play
    call ent_xw
    ld de,-12
    add hl,de
    ld a,(ix+E_Y)
    sub 8
    call fx_new
    call ent_xw
    ld de,12
    add hl,de
    ld a,(ix+E_Y)
    add a,4
    call fx_new
    ld a,(ix+E_T)
    cp T_BLADE
    ret z
    jp erase_start

; b2_clear: al morir el jefe, fuera todo lo que queda (salvo las capsulas)
b2_clear:
    ld hl,ent_base
    ld b,ENT_N
    ld de,ENT_SZ
.lp:
    ld a,(hl)
    cp T_ITEM
    jr z,.n
    ld (hl),0
.n:
    add hl,de
    djnz .lp
    ret
