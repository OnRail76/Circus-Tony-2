; player.asm - Tony y Zak: control, fisica, apuntado en 8 direcciones, armas, vidas y dibujo.
; Todas las rutinas reciben IX = estructura del jugador.

JUMP_V      equ $FB4D       ; -4,70 px/tick (8.8)
GRAV        equ $38         ;  0,22 px/tick^2
FALL_MAX    equ $0480       ;  4,50 px/tick

; ================================================================== colocar / reaparecer
; player_place: C = x de pantalla. Entra cayendo desde arriba.
player_place:
    ld a,(ix+P_ON)
    or a
    ret z
    ld a,(ix+P_ST)
    cp 3
    ret z
    ld hl,(camx)
    ld b,0
    add hl,bc
    call pl_spawn_at
    ld (ix+P_TIMER),0
    ret

; pl_spawn_at: HL = x del mundo. Busca, de 16 en 16 px hacia la derecha, una columna con un suelo
; que tenga hueco encima (el mas bajo: dentro de un vagon, el suelo y no el techo) y lo pone de pie.
pl_spawn_at:
    call safe_spot          ; HL = x, A = y de los pies
    ld (ix+P_XL),l
    ld (ix+P_XH),h
    ld (ix+P_Y),a
    ld (ix+P_XF),0
    ld (ix+P_YF),0
    xor a
    ld (ix+P_VYL),a
    ld (ix+P_VYH),a
    ld (ix+P_GROUND),a
    ld (ix+P_ST),a
    ld (ix+P_PRONE),a
    ld (ix+P_MOVING),a
    ld (ix+P_COOL),a
    ld (ix+P_FIRET),a
    ld (ix+P_DROP),a
    ld (ix+P_COYOTE),a
    ld (ix+P_PLAT),a
    ld (ix+P_HANG),a
    ld (ix+P_HCOOL),a
    ld (ix+P_FACE),a
    ld (ix+P_AIM),a
    ld (ix+P_DEFL),a
    ld (ix+P_DEFH),a
    ld (ix+P_INV),120
    ld (ix+P_FUP),$FF
    ld (ix+P_FRAME),$FF
    ld a,(ix+P_ID)
    inc a
    ld hl,hud_dirty
    or (hl)
    ld (hl),a
    ret

; safe_spot: HL = x -> HL = x con suelo, A = y de los pies (de abajo arriba: solido o plataforma
; con dos tiles libres encima)
safe_spot:
    ld b,12
.col:
    ld c,16+21*8
.row:
    ld a,c
    call get_cls
    or a
    jr z,.up
    ld a,c
    sub 8
    call get_cls
    or a
    jr nz,.up
    ld a,c
    sub 16
    call get_cls
    or a
    jr nz,.up
    ld a,c
    dec a               ; pies justo encima del tile
    ret
.up:
    ld a,c
    sub 8
    ld c,a
    cp 40
    jr nc,.row
    ld de,16
    add hl,de
    djnz .col
    ld a,40             ; sin suelo: cae desde arriba
    ret

; ================================================================== actualizacion
player_update:
    ld a,(ix+P_ON)
    or a
    ret z
    ld a,(ix+P_ID)
    or a
    jr nz,.j2
    ld a,(joy)
    ld b,a
    ld a,(joy_new)
    jr .js
.j2:
    ld a,(joy2)
    ld b,a
    ld a,(joy2_new)
.js:
    ld (ix+P_JOY),b
    ld (ix+P_JNEW),a
    ld a,(ix+P_ST)
    or a
    jr z,pl_active
    dec a
    jp z,pl_dying
    dec a
    jp z,pl_wait
    jp pl_out

pl_active:
    ld hl,P_COOL
    call pl_dec
    ld hl,P_INV
    call pl_dec
    ld hl,P_FIRET
    call pl_dec
    ld hl,P_DROP
    call pl_dec
    ld hl,P_COYOTE
    call pl_dec
    ld hl,P_HCOOL
    call pl_dec
    ld c,(ix+P_JOY)
    ; izquierda/derecha exclusivas: tmp1 = 0 nada, 1 izquierda, 2 derecha
    ld a,c
    rrca
    rrca
    and 3
    cp 3
    jr nz,.lr
    xor a
.lr:
    ld (tmp1),a
    cp 1
    jr nz,.f1
    ld (ix+P_FACE),1
.f1:
    cp 2
    jr nz,.f2
    ld (ix+P_FACE),0
.f2:
    ; cuerpo a tierra: en el suelo, abajo y sin lateral
    ld (ix+P_PRONE),0
    bit J_DOWN,c
    jr z,.np
    ld a,(ix+P_GROUND)
    or a
    jr z,.np
    ld a,(tmp1)
    or a
    jr nz,.np
    ld (ix+P_PRONE),1
.np:
    call pl_aim
    ld a,(ix+P_HANG)
    or a
    jr z,.nohang
    ; colgado del trapecio: 2 suelta (con abajo, se deja caer; si no, salta)
    ld (ix+P_MOVING),0
    bit J_B2,(ix+P_JNEW)
    jr z,.nojump
    ld (ix+P_HANG),0
    ld (ix+P_HCOOL),16
    bit J_DOWN,(ix+P_JOY)
    jr nz,.nojump
    jr .jump
.nohang:
    ; movimiento horizontal (1,5 px: 1 y 2 alternos)
    ld (ix+P_MOVING),0
    ld a,(ix+P_PRONE)
    or a
    jr nz,.nomove
    ld a,(tmp1)
    or a
    jr z,.nomove
    ld (ix+P_MOVING),1
    cp 1
    ld a,-1
    jr z,.dl
    ld a,1
.dl:
    ld e,a
    ld a,(frame_lo)
    and 1
    inc a
    ld b,a
    ld a,e
    call pl_move_x
.nomove:
    ; salto (o dejarse caer de una plataforma con abajo + salto)
    bit J_B2,(ix+P_JNEW)
    jr z,.nojump
    ld a,(ix+P_GROUND)
    or (ix+P_COYOTE)
    jr z,.nojump
    bit J_DOWN,(ix+P_JOY)
    jr z,.jump
    ld a,(ix+P_GROUND)
    or a
    jr z,.jump
    ld a,(ix+P_PLAT)
    or a
    jr nz,.drop
    call pl_support
    cp C_ONEWAY
    jr nz,.jump
.drop:
    ld (ix+P_PLAT),0
    ld (ix+P_DROP),10
    ld (ix+P_GROUND),0
    ld (ix+P_VYL),0
    ld (ix+P_VYH),0
    jr .nojump
.jump:
    ld (ix+P_VYL),JUMP_V&255
    ld (ix+P_VYH),JUMP_V>>8
    ld (ix+P_PLAT),0
    ld (ix+P_GROUND),0
    ld (ix+P_COYOTE),0
    ld (ix+P_PRONE),0
    ld a,SFX_JUMP
    call sfx_play
.nojump:
    ; en el aire junto a una barra: se agarra solo
    ld a,(ix+P_GROUND)
    or (ix+P_HANG)
    or (ix+P_HCOOL)
    call z,trap_grab
.ng:
    call pl_vertical
    ld a,(ix+P_ST)
    or a
    ret nz              ; ha caido a un foso
    ; disparo: se decide antes de elegir el fotograma (cuerpo a tierra dispara con su pose)
    xor a
    ld (tmp3),a
    ld a,(ix+P_COOL)
    or a
    jr nz,.nf
    bit J_B1,(ix+P_JOY)
    jr z,.nf
    call pl_can_fire
    jr z,.nf
    ld a,1
    ld (tmp3),a
    ld (ix+P_FIRET),10
.nf:
    call pl_frame
    ld a,(tmp3)
    or a
    call nz,pl_fire
    ; x de pantalla para las colisiones
    ld l,(ix+P_XL)
    ld h,(ix+P_XH)
    ld de,(camx)
    or a
    sbc hl,de
    ld (ix+P_SX),l
    ret

; pl_dec: HL = desplazamiento del campo -> decrementa si no es cero
pl_dec:
    push ix
    pop de
    add hl,de
    ld a,(hl)
    or a
    ret z
    dec (hl)
    ret

; pl_aim: calcula P_AIM con C = mando, tmp1 = lateral
pl_aim:
    ld a,(tmp1)
    ld b,a
    bit J_UP,c
    jr z,.nu
    ld a,b
    cp 1
    ld a,3
    jr z,.set
    ld a,b
    cp 2
    ld a,1
    jr z,.set
    ld a,2
    jr .set
.nu:
    bit J_DOWN,c
    jr z,.side
    ld a,b
    cp 1
    ld a,5
    jr z,.set
    ld a,b
    cp 2
    ld a,7
    jr z,.set
    ld a,(ix+P_GROUND)
    or a
    jr nz,.side
    ld a,6
    jr .set
.side:
    ld a,(ix+P_FACE)
    or a
    ld a,0
    jr z,.set
    ld a,4
.set:
    ld (ix+P_AIM),a
    ret

; pl_move_x: A = direccion (+1/-1), B = pasos (1 o 2). Una sola comprobacion de pared, en el borde
; del cuerpo tras el movimiento completo.
pl_move_x:
    ld (tmp2),a
    ld l,(ix+P_XL)
    ld h,(ix+P_XH)
    ld e,b
    ld d,0
    bit 7,a
    jr z,.r
    ; izquierda: nueva x = x - pasos; borde = nueva x - 5
    or a
    sbc hl,de
    ld (tmp16),hl
    ld de,-5
    jr .chk
.r:
    add hl,de
    ld (tmp16),hl
    ld de,4
.chk:
    add hl,de
    ld a,(ix+P_Y)
    sub 2
    call get_cls
    cp C_SOLID
    jr z,.stop1
    ld a,(ix+P_Y)
    sub 9
    call get_cls
    cp C_SOLID
    jr z,.stop1
    ld a,(ix+P_Y)
    sub 16
    call get_cls
    cp C_SOLID
    jr z,.stop1
    ; limites de pantalla (en la arena, el jefe ocupa la derecha)
    ld hl,(tmp16)
    ld de,(camx)
    or a
    sbc hl,de
    ret c
    ld a,h
    or a
    ret nz
    ld a,l
    cp 10
    ret c
    ld b,247
    ld a,(arena_lock)
    or a
    jr z,.lim
    ld a,(boss_xlim)
    ld b,a
.lim:
    ld a,l
    cp b
    ret nc
    ld hl,(tmp16)
    ld (ix+P_XL),l
    ld (ix+P_XH),h
    ret
.stop1:
    ; con 2 pasos bloqueados, intentar 1
    ld a,b
    dec a
    ret z
    ld b,1
    ld a,(tmp2)
    jr pl_move_x

; pl_support: A = clase bajo los pies (0 nada, 1 solido, 2 plataforma; las plataformas no cuentan
; mientras se deja caer)
pl_support:
    ld a,(ix+P_Y)
    inc a
pl_support_at:
    ld (tmp2),a
    ld l,(ix+P_XL)
    ld h,(ix+P_XH)
    dec hl
    dec hl
    dec hl
    call get_cls
    ld b,a
    ld de,6
    add hl,de
    ld a,(tmp2)
    call get_cls
    cp C_SOLID
    ret z
    ld c,a
    ld a,b
    cp C_SOLID
    ret z
    ld a,(ix+P_DROP)
    or a
    jr nz,.none
    ld a,b
    cp C_ONEWAY
    ret z
    ld a,c
    cp C_ONEWAY
    ret z
.none:
    xor a
    ret

; pl_vertical: gravedad, aterrizaje, techos y caida a los fosos
pl_vertical:
    ld a,(ix+P_HANG)
    or a
    jp nz,pl_hang_pos
    ld a,(ix+P_GROUND)
    or a
    jr z,.air
    ld a,(ix+P_PLAT)
    or a
    jr z,.tile
    call plat_follow
    ret nz
    jr .left
.tile:
    call pl_support
    or a
    ret nz
.left:
    ld (ix+P_GROUND),0
    ld (ix+P_VYL),0
    ld (ix+P_VYH),0
    ld (ix+P_COYOTE),5
.air:
    ld l,(ix+P_VYL)
    ld h,(ix+P_VYH)
    ld de,GRAV
    add hl,de
    bit 7,h
    jr z,.cap
    bit J_B2,(ix+P_JOY)
    jr nz,.cap
    add hl,de           ; salto corto al soltar el boton
.cap:
    bit 7,h
    jr nz,.st
    ld de,FALL_MAX
    push hl
    or a
    sbc hl,de
    pop hl
    jr c,.st
    ex de,hl
.st:
    ld (ix+P_VYL),l
    ld (ix+P_VYH),h
    ld e,(ix+P_YF)
    ld d,(ix+P_Y)
    add hl,de           ; HL = nueva y (8.8)
    bit 7,(ix+P_VYH)
    jr nz,.up
    ; cayendo: sondear bajo los pies en la nueva posicion
    push hl
    ld a,h
    inc a
    ld (tmp3+0),a
    call pl_support_at
    pop hl
    or a
    jr z,.nofloor
    ld b,a
    ld a,h
    inc a
    sub 16
    and $F8
    add a,16
    ld c,a              ; techo del tile
    ld a,b
    cp C_ONEWAY
    jr nz,.land
    ld a,(ix+P_Y)
    inc a
    cp c
    jr z,.land
    jr nc,.nofloor      ; ya estaba por debajo de la plataforma
.land:
    ld a,c
    dec a
    ld (ix+P_Y),a
    ld (ix+P_YF),0
    ld (ix+P_VYL),0
    ld (ix+P_VYH),0
    ld (ix+P_GROUND),1
    ret
.nofloor:
    ld a,h
    ld (pl_newy),a
    push hl
    call plat_land
    pop hl
    ret c
    ld a,h
    cp 200
    jr c,.sty
    cp 240
    jr nc,.sty
    ld (ix+P_Y),h
    jp player_fall_kill
.sty:
    ld (ix+P_Y),h
    ld (ix+P_YF),l
    ret
.up:
    ld a,h
    cp 34
    jr c,.bump          ; no subir por encima del marcador
    sub 18
    push hl
    ld l,(ix+P_XL)
    ld h,(ix+P_XH)
    dec hl
    dec hl
    ld b,a
    call get_cls
    cp C_SOLID
    jr z,.bpop
    inc hl
    inc hl
    inc hl
    inc hl
    ld a,b
    call get_cls
    cp C_SOLID
    jr z,.bpop
    pop hl
    jr .sty
.bpop:
    pop hl
.bump:
    ld (ix+P_VYL),0
    ld (ix+P_VYH),0
    ret

; ================================================================== fotograma
; combinacion de direccion (aim*2 + cara) -> indice de las 10 variantes del kit
c10_tbl: db 0,0, 1,1, 2,3, 4,4, 5,5, 6,6, 7,8, 9,9
g8_tbl:  db 0,1,2,3,4,5,6,0,5,7

pl_frame:
    ld a,(ix+P_AIM)
    add a,a
    add a,(ix+P_FACE)
    ld e,a
    ld d,0
    ld hl,c10_tbl
    add hl,de
    ld c,(hl)           ; c = variante 0..9
    ld a,(ix+P_GROUND)
    or a
    jr z,.air
    ld a,(ix+P_PRONE)
    or a
    jr z,.stand
    ld a,(ix+P_FIRET)
    or a
    ld a,HF_PRONE
    jr z,.pf
    ld a,HF_PRONEFIRE
.pf:
    add a,(ix+P_FACE)
    jr .set
.stand:
    ld e,c
    ld hl,g8_tbl
    add hl,de
    ld c,(hl)
    ld a,(ix+P_MOVING)
    or a
    ld a,HF_STAND
    jr z,.g
    ld a,(ix+P_ANIM)
    inc a
    cp 24
    jr c,.an
    xor a
.an:
    ld (ix+P_ANIM),a
    and $18             ; 0, 8, 16
    add a,HF_RUN
.g:
    add a,c
    jr .set
.air:
    ld a,(ix+P_HANG)
    or a
    ld a,HF_HANG
    jr nz,.ar
    bit 7,(ix+P_VYH)
    ld a,HF_RISE
    jr nz,.ar
    ld a,HF_FALL
.ar:
    add a,c
.set:
pl_set_frame:
    cp (ix+P_FRAME)
    ret z
    ld (ix+P_FRAME),a
    inc a
    ld e,(ix+P_ID)
    ld d,0
    ld hl,hero_up
    add hl,de
    ld (hl),a
    ret

; pl_entry: A = fotograma -> HL = entrada de la tabla (8 bytes)
pl_entry:
    ld l,a
    ld h,0
    add hl,hl
    add hl,hl
    add hl,hl
    ld e,(ix+P_FRL)
    ld d,(ix+P_FRH)
    add hl,de
    ret

; hero_vbl (VBlank): sube como mucho un fotograma de heroe. Carry si lo ha hecho.
hero_vbl:
    ld a,(hero_turn)
    xor 1
    ld (hero_turn),a
    call .try
    ret c
    ld a,(hero_turn)
    xor 1
.try:
    ld e,a
    ld d,0
    ld hl,hero_up
    add hl,de
    ld a,(hl)
    or a
    ret z
    ld (hl),0
    dec a
    ld ix,plr_base
    bit 0,e
    jr z,.p
    ld ix,plr2_base
.p:
    ld (ix+P_FUP),a
    call pl_entry
    ld a,(hl)
    ld (tmp1),a         ; banco
    inc hl
    ld e,(hl)
    inc hl
    ld d,(hl)
    inc hl
    ld a,(hl)
    ld (ix+P_DEFL),a
    inc hl
    ld a,(hl)
    ld (ix+P_DEFH),a
    ; VRAM = $2000 + tile*32
    ld a,(ix+P_SLOT)
    ld l,a
    ld h,0
    add hl,hl
    add hl,hl
    add hl,hl
    add hl,hl
    add hl,hl
    ld bc,VRAM_SPR
    add hl,bc
    call vram_wr
    ld a,($FFFF)
    push af
    ld a,(tmp1)
    ld ($FFFF),a
    ex de,hl
    ld a,96
    call fast_out
    ld a,96
    call fast_out
    ld a,96
    call fast_out
    pop af
    ld ($FFFF),a
    scf
    ret

; ================================================================== disparo
; limites por arma: balas activas, enfriamiento
weap_max:  db 3,4,1,1,2
weap_cool: db 8,5,9,18,14
weap_sfx:  db SFX_SHOOT,SFX_RAPID,SFX_SPREAD,SFX_LASER,SFX_GREN

; pl_can_fire: NZ si quedan balas libres para el arma actual (el abanico necesita 3 huecos)
pl_can_fire:
    call pl_slots
    ld c,0              ; activas
    ld b,6
.lp:
    ld a,(hl)
    or a
    jr z,.n
    inc c
.n:
    ld de,PB_SZ
    add hl,de
    djnz .lp
    ld a,(ix+P_WEAP)
    cp 2
    jr nz,.nm
    ld a,c              ; abanico: como mucho una rafaga en vuelo (dos a la vez)
    cp 4
    jr c,.yes
    xor a
    ret
.nm:
    ld e,a
    ld d,0
    ld hl,weap_max
    add hl,de
    ld a,c
    cp (hl)
    jr nc,.no
.yes:
    or 1
    ret
.no:
    xor a
    ret

; pl_slots: HL = primera bala del jugador
pl_slots:
    ld hl,pb_base
    ld a,(ix+P_ID)
    or a
    ret z
    ld hl,pb_base+6*PB_SZ
    ret

; pl_free_slot: HL = bala libre del jugador (Z si no hay)
pl_free_slot:
    call pl_slots
    ld b,6
.lp:
    ld a,(hl)
    or a
    jr z,.got
    ld de,PB_SZ
    add hl,de
    djnz .lp
    xor a
    ret
.got:
    or 1
    ret

pl_fire:
    ld a,(ix+P_WEAP)
    ld e,a
    ld d,0
    ld hl,weap_cool
    add hl,de
    ld a,(hl)
    ld (ix+P_COOL),a
    ld hl,weap_sfx
    add hl,de
    ld a,(hl)
    call sfx_play
    ; direccion de disparo
    ld a,(ix+P_AIM)
    ld b,a
    ld a,(ix+P_PRONE)
    or a
    jr z,.d
    ld a,(ix+P_FACE)
    or a
    ld b,0
    jr z,.d
    ld b,4
.d:
    ld a,b
    ld (tmp2),a         ; direccion 0..7
    ; boca del arma (desde el fotograma que se va a mostrar)
    ld a,(ix+P_FRAME)
    call pl_entry
    ld de,5
    add hl,de
    ld a,(hl)
    ld e,a
    rla
    sbc a,a
    ld d,a
    inc hl
    ld a,(hl)
    add a,(ix+P_Y)
    ld (spawn_y),a
    ld l,(ix+P_XL)
    ld h,(ix+P_XH)
    add hl,de
    ld (tmp16b),hl      ; x de la boca
    ld a,(ix+P_WEAP)
    or a
    jr z,.n
    dec a
    jr z,.r
    dec a
    jr z,.s
    dec a
    jr z,.l
    ; granada
    ld hl,gren_v
    ld c,5
    ld b,50
    jr .one
.n:
    ld hl,dir64
    ld c,1
    ld b,60
    jr .one
.r:
    ld hl,dir80
    ld c,2
    ld b,60
    jr .one
.l:
    ld hl,dir96
    ld c,4
    ld b,20
.one:
    ld a,(tmp2)
    add a,a
    ld e,a
    ld d,0
    add hl,de
    ld d,(hl)           ; vx
    inc hl
    ld e,(hl)           ; vy
    jp pb_new
.s:
    ; abanico: tres balas
    ld a,(tmp2)
    ld l,a
    add a,a
    add a,l
    add a,a             ; *6
    ld e,a
    ld d,0
    ld hl,spread_v
    add hl,de
    ld b,3
.sl:
    push bc
    ld d,(hl)
    inc hl
    ld e,(hl)
    inc hl
    push hl
    ld c,3
    ld b,60
    call pb_new
    pop hl
    pop bc
    djnz .sl
    ret

; velocidades en 1/16 px por tick: (vx, vy) por direccion E NE N NO O SO S SE
dir64: db 64,0,45,211,0,192,211,211,192,0,211,45,0,64,45,45
dir80: db 80,0,57,199,0,176,199,199,176,0,199,57,0,80,57,57
dir96: db 96,0,68,188,0,160,188,188,160,0,188,68,0,96,68,68
gren_v: db 72,244,52,204,0,184,204,204,184,244,204,40,0,64,52,40
spread_v:
    db 64,0,61,236,61,20
    db 45,211,29,199,57,227
    db 0,192,236,195,20,195
    db 211,211,199,227,227,199
    db 192,0,195,20,195,236
    db 211,45,227,57,199,29
    db 0,64,20,61,236,61
    db 45,45,57,29,29,57

; ================================================================== dano, muerte y reaparicion
; player_kill: impacto letal (el escudo lo absorbe; invulnerable o truco: nada)
player_kill:
    ld a,(ix+P_ST)
    or a
    ret nz
    ld a,(ix+P_INV)
    or a
    ret nz
    ld a,(cheat)
    or a
    ret nz
    ld a,(ix+P_SHIELD)
    or a
    jr z,player_die
    ld (ix+P_SHIELD),0
    ld (ix+P_INV),90
    ld a,SFX_SHIELD
    call sfx_play
    jr pl_hud
; caer a un foso: siempre mata (con el truco, rebota hacia arriba)
player_fall_kill:
    ld a,(cheat)
    or a
    jr z,player_die
    ld (ix+P_Y),60
    ld (ix+P_VYL),0
    ld (ix+P_VYH),0
    ret
player_die:
    ld (ix+P_ST),1
    ld (ix+P_TIMER),70
    ld (ix+P_VYL),$00
    ld (ix+P_VYH),$FD
    ld (ix+P_GROUND),0
    ld (ix+P_WEAP),0
    dec (ix+P_LIVES)
    ld a,SFX_DEATH
    call sfx_play
    ld a,(ix+P_FACE)
    add a,HF_HURT
    call pl_set_frame
pl_hud:
    ld a,(ix+P_ID)
    inc a
    ld hl,hud_dirty
    or (hl)
    ld (hl),a
    ret

pl_dying:
    dec (ix+P_TIMER)
    jr z,.done
    ; salto hacia atras y caida
    ld l,(ix+P_VYL)
    ld h,(ix+P_VYH)
    ld de,GRAV
    add hl,de
    ld (ix+P_VYL),l
    ld (ix+P_VYH),h
    ld e,(ix+P_YF)
    ld d,(ix+P_Y)
    add hl,de
    ld a,h
    cp 230
    jr nc,.fr
    bit 7,(ix+P_VYH)
    jr nz,.mv
    ; no atravesar el suelo
    push hl
    ld a,h
    inc a
    call pl_support_at
    pop hl
    or a
    jr nz,.fr
.mv:
    ld (ix+P_Y),h
    ld (ix+P_YF),l
.fr:
    ld a,(ix+P_TIMER)
    cp 50
    ld a,HF_HURT
    jr nc,.f
    ld a,HF_DEATH
.f:
    add a,(ix+P_FACE)
    jp pl_set_frame
.done:
    ld a,(ix+P_LIVES)
    or a
    jr z,.out
    ld (ix+P_ST),2
    ld (ix+P_TIMER),40
    ret
.out:
    ld (ix+P_ST),3
    jr pl_hud

pl_wait:
    dec (ix+P_TIMER)
    ret nz
pl_respawn:
    ; junto al compañero si esta activo; si no, al principio de la pantalla
    ld iy,plr2_base
    ld a,(ix+P_ID)
    or a
    jr z,.o
    ld iy,plr_base
.o:
    ld a,(iy+P_ON)
    or a
    jr z,.cam
    ld a,(iy+P_ST)
    or a
    jr nz,.cam
    ld l,(iy+P_XL)
    ld h,(iy+P_XH)
    ld de,-24
    add hl,de
    ; no salir por la izquierda
    push hl
    ld de,(camx)
    or a
    sbc hl,de
    pop hl
    jr nc,.go
.cam:
    ld hl,(camx)
    ld de,40
    add hl,de
.go:
    jp pl_spawn_at

; fuera de juego: en partida de 2 jugadores puede volver gastando un credito
pl_out:
    ld a,(nplayers)
    cp 2
    ret nz
    ld a,(credits)
    or a
    ret z
    bit J_B1,(ix+P_JNEW)
    ret z
    ; el compañero tiene que seguir en juego (si no, es pantalla de continuar)
    ld iy,plr2_base
    ld a,(ix+P_ID)
    or a
    jr z,.o
    ld iy,plr_base
.o:
    ld a,(iy+P_ST)
    cp 3
    ret z
    ld hl,credits
    dec (hl)
    call player_new
    jr pl_respawn

player_celebrate:
    ret

; ================================================================== dibujo
player_draw:
    ld a,(ix+P_ON)
    or a
    ret z
    ld a,(ix+P_ST)
    cp 2
    ret nc
    or a
    jr nz,.vis
    ld a,(ix+P_INV)
    and 4
    ret nz
.vis:
    ld l,(ix+P_DEFL)
    ld h,(ix+P_DEFH)
    ld a,h
    or l
    ret z
    push hl
    ld l,(ix+P_XL)
    ld h,(ix+P_XH)
    ld de,(camx)
    or a
    sbc hl,de
    ld b,h
    ld c,l
    pop hl
    ld a,(ix+P_SLOT)
    ld (dd_ofs),a
    ld a,(ix+P_Y)
    call draw_def
    xor a
    ld (dd_ofs),a
    ret

; player_box: caja de impacto en pantalla -> hb_x, hb_w, hb_y, hb_h
player_box:
    ld a,(ix+P_PRONE)
    or a
    jr nz,.pr
    ld a,(ix+P_SX)
    sub 4
    ld (hb_x),a
    ld a,9
    ld (hb_w),a
    ld a,(ix+P_Y)
    sub 17
    ld (hb_y),a
    ld a,18
    ld (hb_h),a
    ret
.pr:
    ld a,(ix+P_FACE)
    or a
    ld a,(ix+P_SX)
    jr nz,.pl
    sub 6
    jr .pw
.pl:
    sub 10
.pw:
    ld (hb_x),a
    ld a,16
    ld (hb_w),a
    ld a,(ix+P_Y)
    sub 6
    ld (hb_y),a
    ld a,7
    ld (hb_h),a
    ret

; ================================================================== puntos
; add_points: IX = jugador, DE = puntos/10 en BCD (4 cifras). Vida extra a 20000 y cada 40000.
add_points:
    push hl
    push bc
    push ix
    pop hl
    ld bc,P_SC+2
    add hl,bc
    ld a,(hl)
    add a,e
    daa
    ld (hl),a
    dec hl
    ld a,(hl)
    adc a,d
    daa
    ld (hl),a
    dec hl
    ld a,(hl)
    adc a,0
    daa
    ld (hl),a
    ; miles = BCD(P_SC) * 100 + BCD(P_SC+1)
    ld a,(ix+P_SC)
    call bcd2bin
    ld e,a
    ld d,0
    ld hl,0
    ld b,100
.mul:
    add hl,de
    djnz .mul
    ld a,(ix+P_SC+1)
    call bcd2bin
    ld e,a
    ld d,0
    add hl,de           ; HL = miles
    ; umbral = 20 + 40 * extras
    push hl
    ld a,(ix+P_EXTRA)
    ld l,a
    ld h,0
    add hl,hl
    add hl,hl
    add hl,hl
    ld d,h
    ld e,l
    add hl,hl
    add hl,hl
    add hl,de           ; *40
    ld de,20
    add hl,de
    ex de,hl
    pop hl
    or a
    sbc hl,de
    jr c,.nx
    inc (ix+P_EXTRA)
    ld a,(ix+P_LIVES)
    cp 9
    jr nc,.nx
    inc (ix+P_LIVES)
    ld a,SFX_EXTRA
    call sfx_play
.nx:
    call pl_hud
    pop bc
    pop hl
    ret

bcd2bin:
    ld b,a
    and $F0
    rrca
    ld c,a              ; decenas*8
    rrca
    rrca                ; decenas*2
    add a,c             ; decenas*10
    ld c,a
    ld a,b
    and $0F
    add a,c
    ret

; update_hiscore: IX = jugador
update_hiscore:
    ld a,(ix+P_ON)
    or a
    ret z
    push ix
    pop hl
    ld de,P_SC
    add hl,de
    push hl
    ld de,hiscore
    ld b,3
.lp:
    ld a,(de)
    cp (hl)
    jr c,.copy
    jr nz,.no
    inc hl
    inc de
    djnz .lp
.no:
    pop hl
    ret
.copy:
    pop hl
    ld de,hiscore
    ld bc,3
    ldir
    ret
