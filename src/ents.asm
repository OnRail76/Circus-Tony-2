; ents.asm - enemigos, objetos y generadores. IX = entidad en las rutinas de tipo.
; Posicion: E_XL/E_XH mundo, E_Y ancla (pies o pivote) en pantalla; fracciones en 1/16 px.

EF_SHOOT    equ 1
EF_KILL     equ 2
EF_PICK     equ 4
EF_HOOP     equ 8

; tabla de tipos (12 bytes): flags, dx, dy, ancho, alto, vida, puntos/10 BCD (2), actualizar, dibujar
ent_types:
    db EF_SHOOT|EF_KILL, -5,-13,10,13, 1
    dw $0010,imp_upd,imp_draw
    db EF_SHOOT|EF_KILL, -6,-18,12,18, 2
    dw $0010,rifle_upd,rifle_draw
    db EF_SHOOT|EF_KILL, -10,-14,20,14, 3
    dw $0040,lion_upd,lion_draw
    db EF_SHOOT, -8,-8,16,16, 4
    dw $0020,cannon_upd,cannon_draw
    db EF_HOOP, -7,-39,14,40, 0
    dw $0000,hoop_upd,hoop_draw
    db EF_SHOOT, -6,-14,12,12, 1
    dw $0010,pod_upd,pod_draw
    db EF_PICK, -7,-14,14,14, 0
    dw $0000,item_upd,item_draw
    db 0, 0,0,0,0, 0
    dw $0000,gen_upd,no_draw
    db 0, 0,0,0,0, 0
    dw $0000,mini_upd,no_draw
    db EF_SHOOT|EF_KILL, -10,-14,20,14, 3
    dw $0040,lion_upd,lion_draw
    db EF_SHOOT|EF_KILL, -5,-14,10,14, 2
    dw $0010,clown_upd,clown_draw
    db EF_SHOOT|EF_KILL, -6,-6,12,10, 1
    dw $0010,bat_upd,bat_draw
    db EF_SHOOT|EF_KILL, -6,-22,12,22, 3
    dw $0020,stilt_upd,stilt_draw
    db EF_KILL, -12,-10,24,14, 0
    dw $0000,post_upd,post_draw
    ; actos 3-5
    db EF_SHOOT|EF_KILL, -7,-22,14,22, 2
    dw $0020,puppet_upd,puppet_draw
    db 0, -16,0,32,6, 0
    dw $0000,plat_upd,plat_draw
    db 0, -12,0,24,4, 0
    dw $0000,trap_upd,trap_draw
    db EF_SHOOT|EF_KILL, -6,-6,12,12, 2
    dw $0020,octo_upd,octo_draw
    db EF_SHOOT|EF_KILL, -7,-14,14,14, 3
    dw $0030,wheel_upd,wheel_draw
    db EF_SHOOT, -14,-14,28,28, 26
    dw $0000,pcore_upd,no_draw
    db EF_SHOOT|EF_KILL, -11,2,22,12, 15
    dw $0000,blade_upd,blade_draw
    db EF_SHOOT, -18,-18,36,36, 32
    dw $0000,mask_upd,no_draw
    db EF_KILL, -10,-9,20,18, 0
    dw $0000,glove_upd,glove_draw
    db EF_KILL, -11,2,22,12, 0
    dw $0000,fblade_upd,fblade_draw
    db EF_KILL, -11,2,22,12, 0
    dw $0000,pend_upd,pend_draw_e
    db EF_KILL, -9,-48,18,48, 0
    dw $0000,tent_upd,tent_draw
    db EF_SHOOT|EF_KILL, -7,-8,14,22, 1
    dw $0010,bbomb_upd,bbomb_draw

; ent_tinfo: IX = entidad -> HL = su fila de la tabla de tipos
ent_tinfo:
    ld a,(ix+E_T)
    add a,a
    ld l,a
    ld h,0
    ld de,ent_tptr-2
    add hl,de
    ld a,(hl)
    inc hl
    ld h,(hl)
    ld l,a
    ret
ent_tptr:
    dw ent_types,ent_types+12,ent_types+24,ent_types+36,ent_types+48
    dw ent_types+60,ent_types+72,ent_types+84,ent_types+96,ent_types+108
    dw ent_types+120,ent_types+132,ent_types+144,ent_types+156
    dw ent_types+168,ent_types+180,ent_types+192,ent_types+204,ent_types+216,ent_types+228
    dw ent_types+240,ent_types+252,ent_types+264,ent_types+276,ent_types+288,ent_types+300
    dw ent_types+312

ent_flags:
    call ent_tinfo
    ld a,(hl)
    ret

; ent_box: IX = entidad -> tmp16 = izquierda (mundo), hb_w, hb_y, hb_h; A = flags. Conserva IY.
ent_box:
    call ent_tinfo
    ld a,(hl)
    push af
    inc hl
    ld a,(hl)           ; dx
    ld e,a
    rla
    sbc a,a
    ld d,a
    inc hl
    ld c,(hl)           ; dy
    inc hl
    ld a,(hl)
    ld (hb_w),a
    inc hl
    ld a,(hl)
    ld (hb_h),a
    ld a,(ix+E_Y)
    add a,c
    ld (hb_y),a
    ld l,(ix+E_XL)
    ld h,(ix+E_XH)
    add hl,de
    ld (tmp16),hl
    pop af
    ret

; ent_spawn: C = tipo, DE = x, B = y, A = parametro -> HL = entidad (Z si no hay hueco). Conserva IX, IY.
ent_spawn:
    push ix
    ld (tmp3),a
    ld ix,ent_base
    ld a,ENT_N
.lp:
    push af
    ld a,(ix+E_T)
    or a
    jr z,.got
    pop af
    push de
    ld de,ENT_SZ
    add ix,de
    pop de
    dec a
    jr nz,.lp
    pop ix
    xor a
    ret
.got:
    pop af
    push de
    push ix
    pop hl
    ld d,h
    ld e,l
    inc de
    push bc
    ld bc,ENT_SZ-1
    ld (hl),0
    ldir
    pop bc
    pop de
    ld (ix+E_T),c
    ld (ix+E_XL),e
    ld (ix+E_XH),d
    ld (ix+E_Y),b
    ld a,(tmp3)
    ld (ix+E_A),a
    call ent_tinfo
    ld de,5
    add hl,de
    ld a,(hl)
    ld (ix+E_HP),a
    push ix
    pop hl
    pop ix
    or 1
    ret

; ================================================================== bucle
upd_tbl: dw imp_upd,rifle_upd,lion_upd,cannon_upd,hoop_upd,pod_upd,item_upd,gen_upd,mini_upd,lion_upd
        dw clown_upd,bat_upd,stilt_upd,post_upd
        dw puppet_upd,plat_upd,trap_upd,octo_upd,wheel_upd,pcore_upd,blade_upd,mask_upd
        dw glove_upd,fblade_upd,pend_upd,tent_upd,bbomb_upd
drw_tbl: dw imp_draw,rifle_draw,lion_draw,cannon_draw,hoop_draw,pod_draw,item_draw,no_draw,no_draw,lion_draw
        dw clown_draw,bat_draw,stilt_draw,post_draw
        dw puppet_draw,plat_draw,trap_draw,octo_draw,wheel_draw,no_draw,blade_draw,no_draw
        dw glove_draw,fblade_draw,pend_draw_e,tent_draw,bbomb_draw

; ents_update: mueve cada entidad y deja en ebox la lista compacta de cajas de impacto visibles
ents_update:
    call erase_step
    xor a
    ld (ebox_n),a
    ld (ent_idx),a
    ld hl,ebox
    ld (ebox_p),hl
    ld ix,ent_base
.lp:
    ld a,(ix+E_T)
    or a
    jp z,.nx
    cp T_GEN
    jr z,.keep          ; generadores y minijefe: siempre
    cp T_MINI
    jr z,.keep
    ; x de pantalla y visibilidad
    ld l,(ix+E_XL)
    ld h,(ix+E_XH)
    ld de,(camx)
    or a
    sbc hl,de
    ld (ix+E_SX),l
    ld a,h
    or a
    ld a,0
    jr nz,.nv
    inc a
.nv:
    ld (ix+E_VIS),a
    ; antes del principio del nivel, fuera de margen (de -48 a 304) o caido: desaparece
    ld a,(ix+E_XH)
    or a
    jr nz,.inl
    ld a,(ix+E_XL)
    cp 12
    jr c,.del
.inl:
    ld de,48
    add hl,de
    ld a,h
    or a
    jr z,.yok
    dec a
    jr nz,.del
    ld a,l
    cp 96
    jr nc,.del
.yok:
    ld a,(ix+E_Y)
    cp 212
    jr nc,.del
    ld a,(ix+E_FL)
    or a
    jr z,.keep
    dec (ix+E_FL)
.keep:
    ld a,(ix+E_T)
    add a,a
    ld l,a
    ld h,0
    ld de,upd_tbl-2
    add hl,de
    ld a,(hl)
    inc hl
    ld h,(hl)
    ld l,a
    call call_hl
    ; caja de impacto
    ld a,(ix+E_T)
    or a
    jr z,.nx
    cp T_GEN
    jr z,.nx
    cp T_MINI
    jr z,.nx
    ld a,(ix+E_VIS)
    or a
    jr z,.nx
    call ent_box
    ld hl,(ebox_p)
    ld c,a
    ld a,(ent_idx)
    ld (hl),a
    inc hl
    ld (hl),c
    inc hl
    ld de,(tmp16)
    ld (hl),e
    inc hl
    ld (hl),d
    inc hl
    ld a,(hb_w)
    ld (hl),a
    inc hl
    ld a,(hb_y)
    ld (hl),a
    inc hl
    ld a,(hb_h)
    ld (hl),a
    inc hl
    ld (ebox_p),hl
    ld hl,ebox_n
    inc (hl)
    jr .nx
.del:
    ld (ix+E_T),0
.nx:
    ld de,ENT_SZ
    add ix,de
    ld hl,ent_idx
    inc (hl)
    ld a,(hl)
    cp ENT_N
    jp nz,.lp
    ret

; ents_draw: empieza en una entidad distinta cada fotograma (el parpadeo se reparte)
ents_draw:
    ld a,(frame_lo)
    and 15
    cp ENT_N
    jr c,.s
    sub ENT_N
.s:
    call ent_ptr
    ld b,ENT_N
.lp:
    push bc
    ld a,(ix+E_T)
    or a
    jr z,.nx
    cp T_GEN
    jr z,.nx
    cp T_MINI
    jr z,.nx
    ld a,(ix+E_FL)
    and 2
    jr nz,.nx           ; parpadeo al recibir un impacto
    ld a,(ix+E_T)
    add a,a
    ld l,a
    ld h,0
    ld de,drw_tbl-2
    add hl,de
    ld a,(hl)
    inc hl
    ld h,(hl)
    ld l,a
    ld a,(ix+E_VIS)
    or a
    jr z,.far
    ld b,0
    ld c,(ix+E_SX)
    jr .go
.far:
    push hl
    ld l,(ix+E_XL)
    ld h,(ix+E_XH)
    ld de,(camx)
    or a
    sbc hl,de
    ld b,h
    ld c,l
    pop hl
.go:
    ld a,(ix+E_Y)
    call call_hl
.nx:
    ld de,ENT_SZ
    add ix,de
    push ix
    pop hl
    ld a,h
    cp (ent_base+ENT_N*ENT_SZ)>>8
    jr nz,.w
    ld ix,ent_base
.w:
    pop bc
    djnz .lp
    ret

no_draw:
    ret

; ================================================================== utilidades de movimiento
; ent_movex: X += VX (1/16 px)
ent_movex:
    ld a,(ix+E_VX)
    ld c,a
    ld a,(ix+E_XF)
    add a,c
    ld b,a
    and 15
    ld (ix+E_XF),a
    ld a,b
    sra a
    sra a
    sra a
    sra a
    ld e,a
    rla
    sbc a,a
    ld d,a
    ld l,(ix+E_XL)
    ld h,(ix+E_XH)
    add hl,de
    ld (ix+E_XL),l
    ld (ix+E_XH),h
    ret

; ent_fall: gravedad y aterrizaje en suelo o plataforma. E_C = 1 en el suelo.
ent_fall:
    ld a,(ix+E_C)
    or a
    jr z,.air
    ; sigue habiendo suelo? (solo al cambiar de columna de tiles)
    ld l,(ix+E_XL)
    ld h,(ix+E_XH)
    ld a,l
    srl h
    rra
    srl h
    rra
    srl h
    rra
    cp (ix+E_TGT)
    ret z
    ld (ix+E_TGT),a
    ld l,(ix+E_XL)
    ld h,(ix+E_XH)
    ld a,(ix+E_Y)
    inc a
    call get_cls
    or a
    ret nz
    ld (ix+E_C),0
    ld (ix+E_VY),0
.air:
    ld a,(ix+E_VY)
    add a,4
    bit 7,a
    jr nz,.v
    cp 72
    jr c,.v
    ld a,72
.v:
    ld (ix+E_VY),a
    ld c,a
    ld a,(ix+E_YF)
    add a,c
    ld b,a
    and 15
    ld (ix+E_YF),a
    ld a,b
    sra a
    sra a
    sra a
    sra a
    add a,(ix+E_Y)
    bit 7,(ix+E_VY)
    jr nz,.set          ; subiendo
    ld b,a              ; nueva y
    inc a
    ld l,(ix+E_XL)
    ld h,(ix+E_XH)
    call get_cls
    or a
    jr z,.nb
    ld a,b
    inc a
    sub 16
    and $F8
    add a,16            ; techo del tile
    ld c,a
    ld a,(ix+E_Y)
    inc a
    cp c
    jr z,.land
    jr nc,.nb           ; ya estaba por debajo de la plataforma
.land:
    ld a,c
    dec a
    ld (ix+E_Y),a
    ld (ix+E_VY),0
    ld (ix+E_YF),0
    ld (ix+E_C),1
    ld (ix+E_TGT),$FF
    ret
.nb:
    ld a,b
.set:
    ld (ix+E_Y),a
    ret

; ent_wall: Z si hay una pared delante (segun el signo de VX)
ent_wall:
    ld l,(ix+E_XL)
    ld h,(ix+E_XH)
    ld de,7
    bit 7,(ix+E_VX)
    jr z,.r
    ld de,-7
.r:
    add hl,de
    ld a,(ix+E_Y)
    sub 6
    call get_cls
    cp C_SOLID
    ret

; ent_target: IY = jugador activo mas cercano en x (carry si no hay ninguno). HL = dx (jugador - ent)
ent_target:
    ld a,$FF
    ld (best_d),a
    ld l,(ix+E_XL)
    ld h,(ix+E_XH)
    ld (tmp16b),hl
    push ix
    ld ix,plr_base
    call .t
    ld ix,plr2_base
    call .t
    pop ix
    ld a,(best_d)
    cp $FF
    scf
    ret z
    ld de,(tmp16b)
    ld l,(iy+P_XL)
    ld h,(iy+P_XH)
    or a
    sbc hl,de
    or a
    ret
.t:
    ld a,(ix+P_ON)
    or a
    ret z
    ld a,(ix+P_ST)
    or a
    ret nz
    ld de,(tmp16b)
    ld l,(ix+P_XL)
    ld h,(ix+P_XH)
    or a
    sbc hl,de
    bit 7,h
    jr z,.p
    ld a,h
    cpl
    ld h,a
    ld a,l
    cpl
    ld l,a
    inc hl
.p:
    srl h
    rr l
    ld a,h
    or a
    ld a,254
    jr nz,.c
    ld a,l
    cp 254
    jr c,.c
    ld a,254
.c:
    ld hl,best_d
    cp (hl)
    ret nc
    ld (hl),a
    push ix
    pop iy
    ret

; ent_dir_to: A = 1 si el objetivo (IY) esta a la izquierda
ent_face_tgt:
    call ent_target
    ld a,0
    ret c
    bit 7,h
    ret z
    inc a
    ret

; ================================================================== dano
; ent_damage: IX = entidad, A = dano (kill_owner = jugador que dispara)
ent_damage:
    ld c,a
    ld a,(ix+E_HP)
    sub c
    jr c,ent_kill
    jr z,ent_kill
    ld (ix+E_HP),a
    ld (ix+E_FL),8
    ld a,SFX_HIT
    jp sfx_play

ent_kill:
    ; puntos para quien lo ha derribado
    call ent_tinfo
    ld de,6
    add hl,de
    ld e,(hl)
    inc hl
    ld d,(hl)
    call give_points
    ld l,(ix+E_XL)
    ld h,(ix+E_XH)
    ld a,(ix+E_Y)
    sub 8
    call fx_new
    ld a,SFX_KILL
    call sfx_play
    ld a,(ix+E_T)
    cp T_POD
    jr z,.pod
    cp T_PCORE
    jr z,.m2
    cp T_BLADE
    jr z,.m2
    cp T_MASK
    jr z,.m2
    cp T_CANNON
    jr nz,.x
    ld a,SFX_EXPLODE
    call sfx_play
    ld a,(ix+E_A)
    or a
    jr z,.x
    jr .mpart
.m2:
    call mini2_die
.mpart:
    ; parte del minijefe
    ld hl,mini_left
    dec (hl)
    jr nz,.x
    xor a
    ld (cam_lock),a
    ld de,$0100         ; 1000 puntos
    call give_points
    ld e,14
    call lv_getw
    call show_msg
    jr .x
.pod:
    ; el globo suelta su capsula
    ld l,(ix+E_XL)
    ld h,(ix+E_XH)
    ex de,hl
    ld a,(ix+E_Y)
    add a,16
    ld b,a
    ld c,T_ITEM
    ld a,(ix+E_A)
    ld (ix+E_T),0
    jp ent_spawn
.x:
    ld (ix+E_T),0
    ret


; give_points: DE = puntos/10 BCD para el jugador kill_owner (si esta en partida)
give_points:
    ld a,d
    or e
    ret z
    push ix
    ld ix,plr_base
    ld a,(kill_owner)
    or a
    jr z,.p
    ld ix,plr2_base
.p:
    ld a,(ix+P_ON)
    or a
    call nz,add_points
    pop ix
    ret

; ================================================================== DUENDE
imp_upd:
    ld a,(ix+E_ST)
    or a
    jr nz,.run
    inc (ix+E_ST)
    call ent_face_tgt
    or a
    ld a,20
    jr z,.d
    ld a,-20
.d:
    ld (ix+E_VX),a
    ld a,(ix+E_A)
    or a
    jr z,.run
    ld a,(ix+E_VX)      ; parametro 1: salen corriendo en sentido contrario
    neg
    ld (ix+E_VX),a
.run:
    inc (ix+E_AN)
    ld a,(ix+E_AN)
    and 3
    jr nz,.mv
    call ent_wall
    jr nz,.mv
    ld a,(ix+E_C)       ; pared: si esta en el suelo, salta
    or a
    jp z,ent_fall
    ld (ix+E_VY),-56
    ld (ix+E_C),0
    jp ent_fall
.mv:
    call ent_movex
    jp ent_fall

imp_draw:
    ld hl,imp_defs
    bit 7,(ix+E_VX)
    jr z,.r
    ld hl,imp_defs+4
.r:
anim2_draw:             ; HL = tabla de 2 definiciones, alterna cada 8 fotogramas
    push af
    bit 3,(ix+E_AN)
    jr z,.a
    inc hl
    inc hl
.a:
    ld e,(hl)
    inc hl
    ld d,(hl)
    ex de,hl
    pop af
    jp draw_def
imp_defs: dw S_IMP_E1,S_IMP_E2,S_IMP_W1,S_IMP_W2

; ================================================================== LEON (y leon de sombra del jefe)
lion_upd:
    ld a,(ix+E_ST)
    or a
    jr nz,.run
    inc (ix+E_ST)
    ld a,SFX_ROAR
    call sfx_play
    ld c,32
    ld a,(ix+E_T)
    cp T_SLION
    jr nz,.sp
    ld c,40
.sp:
    ld (ix+E_B),c
    call ent_face_tgt
    or a
    ld a,(ix+E_B)
    jr z,.d
    neg
.d:
    ld (ix+E_VX),a
.run:
    inc (ix+E_AN)
    ; salto al acercarse a un jugador (una vez)
    ld a,(ix+E_C)
    or a
    jr z,.mv
    ld a,(ix+E_DIR)
    or a
    jr nz,.mv
    ld a,(ix+E_AN)
    and 3
    jr nz,.mv
    call ent_target
    jr c,.mv
    ld de,48
    add hl,de
    ld a,h
    or a
    jr nz,.mv
    ld a,l
    cp 96
    jr nc,.mv
    ld (ix+E_VY),-64
    ld (ix+E_C),0
    ld (ix+E_DIR),1
.mv:
    call ent_movex
    jp ent_fall

lion_draw:
    ld hl,lion_defs
    bit 7,(ix+E_VX)
    jr z,anim2_draw
    ld hl,lion_defs+4
    jr anim2_draw
lion_defs: dw S_LION_E1,S_LION_E2,S_LION_W1,S_LION_W2

; ================================================================== DUENDE FUSILERO
; E_B = direccion de apuntado, E_DIR = cara (1 izquierda), E_TM temporizador
rifle_upd:
    ld a,(ix+E_ST)
    or a
    jr nz,.s1
    inc (ix+E_ST)
    call rand
    and 31
    add a,30
    ld (ix+E_TM),a
.s1:
    ; apuntar al jugador mas cercano (cada 8 fotogramas)
    ld a,(frame_lo)
    add a,(ix+E_XL)
    and 7
    jr nz,.fire_chk
    call ent_target
    ret c
    push hl
    ld a,h
    rlca
    and 1
    ld (ix+E_DIR),a
    ld a,(iy+P_Y)
    sub 9
    ld e,a
    ld d,0
    ld a,(ix+E_Y)
    sub 12
    ld l,a
    ld h,0
    ex de,hl
    or a
    sbc hl,de
    ex de,hl
    pop hl
    call dir8
    ld (ix+E_B),a
.fire_chk:
    ; disparo con aviso
    ld a,(ix+E_SX)
    cp 16
    ret c
    cp 240
    ret nc
    ld a,(ix+E_VIS)
    or a
    ret z
    dec (ix+E_TM)
    ret nz
    ld a,(ix+E_ST)
    cp 2
    jr z,.fire
    ld (ix+E_ST),2
    ld (ix+E_TM),24
    ret
.fire:
    ld (ix+E_ST),1
    call rand
    and 31
    ld c,a
    ld a,(difficulty)
    or a
    ld a,90
    jr z,.t
    ld a,66
.t:
    add a,c
    ld (ix+E_TM),a
    ; boca: ancla + direccion*8, a la altura del pecho
    ld a,(ix+E_B)
    ld b,12
    jp ent_shoot

; ent_shoot: IX = tirador, A = direccion, B = altura de la boca sobre el ancla (0 = pivote)
ent_shoot:
    ld (tmp1),a
    add a,a
    ld e,a
    ld d,0
    ld hl,dir64
    add hl,de
    ld a,(hl)           ; vx/8 = desplazamiento de la boca
    sra a
    sra a
    sra a
    ld e,a
    rla
    sbc a,a
    ld d,a
    inc hl
    ld a,(hl)
    sra a
    sra a
    sra a
    add a,(ix+E_Y)
    sub b
    ld (tmp3),a
    ld l,(ix+E_XL)
    ld h,(ix+E_XH)
    add hl,de
    ld (tmp16),hl
    ld a,(tmp1)
    jp eb_dir

rifle_draw:
    push af
    push bc
    ld a,(ix+E_B)
    add a,a
    add a,(ix+E_DIR)
    ld e,a
    ld d,0
    ld hl,c10_tbl
    add hl,de
    ld a,(hl)
    add a,a
    add a,AD_RIFLE
    ld e,a
    call act_def        ; definicion del juego de sprites de este acto
    pop bc
    pop af
    push af
    push bc
    call draw_def
    pop bc
    pop af
    ; aviso de disparo
ent_warn:
    ld d,a
    ld a,(ix+E_ST)
    cp 2
    ret nz
    ld a,(frame_lo)
    and 4
    ret z
    ld a,d
    sub 26
    ld hl,S_WARN
    jp draw_def
rifle_defs: dw S_RIFLE_E_R,S_RIFLE_NE_R,S_RIFLE_N_R,S_RIFLE_N_L,S_RIFLE_NW_L,S_RIFLE_W_L,S_RIFLE_SW_L,S_RIFLE_S_R,S_RIFLE_S_L,S_RIFLE_SE_R

; ================================================================== CAÑON (suelo; los del minijefe tienen E_A = 1)
cannon_upd:
    ld a,(ix+E_ST)
    or a
    jr nz,.s1
    inc (ix+E_ST)
    ld a,(ix+E_A)
    or a
    jr z,.hp
    ld (ix+E_HP),a      ; cañones de minijefe: E_A = vida
.hp:
    call rand
    and 63
    add a,40
    ld (ix+E_TM),a
.s1:
    ld a,(frame_lo)
    add a,(ix+E_XL)
    and 7
    jr nz,.aimed
    call ent_target
    ret c
    push hl
    ld a,(iy+P_Y)
    sub 9
    ld e,a
    ld d,0
    ld l,(ix+E_Y)
    ld h,0
    ex de,hl
    or a
    sbc hl,de
    ex de,hl
    pop hl
    ld a,h
    ld (tmp2),a
    call dir8
    ; solo la mitad superior: abajo -> horizontal hacia su lado
    cp 5
    jr c,.ok
    cp 6
    ld a,4
    jr c,.ok
    jr nz,.e
    ld a,(tmp2)
    bit 7,a
    ld a,4
    jr nz,.ok
.e:
    xor a
.ok:
    ld (ix+E_B),a
.aimed:
    ld a,(ix+E_VIS)
    or a
    ret z
    ld a,(ix+E_SX)
    cp 16
    ret c
    cp 244
    ret nc
    dec (ix+E_TM)
    ret nz
    ld a,(ix+E_ST)
    cp 2
    jr z,.fire
    ld (ix+E_ST),2
    ld (ix+E_TM),24
    ret
.fire:
    ld (ix+E_ST),1
    ld a,(ix+E_A)
    or a
    ld a,100
    jr z,.t
    ld a,64
.t:
    ld c,a
    ld a,(difficulty)
    or a
    ld a,c
    jr z,.t2
    sub 20
.t2:
    ld (ix+E_TM),a
    ld a,(ix+E_B)
    ld b,0
    call ent_shoot
    ld a,(ix+E_B)       ; los del minijefe disparan doble
    ld b,0
    ld a,(ix+E_A)
    or a
    ret z
    ld a,(ix+E_B)
    or a
    jr z,.up
    cp 4
    jr nz,.x
.up:
    ld a,(ix+E_B)
    or a
    ld a,1
    jr z,.d2
    ld a,3
.d2:
    ld b,0
    jp ent_shoot
.x:
    ret

cannon_draw:
    push af
    ld a,(ix+E_B)
    add a,a
    ld e,a
    ld d,0
    ld hl,cannon_defs
    add hl,de
    ld e,(hl)
    inc hl
    ld d,(hl)
    ex de,hl
    pop af
    push af
    push bc
    call draw_def
    pop bc
    pop af
    add a,12
    jp ent_warn
cannon_defs: dw S_CANNON_E,S_CANNON_NE,S_CANNON_N,S_CANNON_NW,S_CANNON_W

; ================================================================== ARO DE FUEGO
hoop_upd:
    ld a,(ix+E_ST)
    or a
    jr nz,.mv
    inc (ix+E_ST)
    ld a,(ix+E_A)
    or a
    ld a,-16
    jr z,.d
    ld a,16
.d:
    ld (ix+E_VX),a
.mv:
    jp ent_movex

hoop_draw:
    ld hl,S_HOOP
    jp draw_def

; hoop_touch: IX = jugador (caja en hb_*), IY = aro. Atravesar el hueco da puntos; el borde mata.
hoop_touch:
    ld a,(iy+E_Y)
    sub 33
    ld c,a              ; borde superior del hueco
    ld a,(hb_y)
    cp c
    jr c,.rim
    ld hl,hb_h
    add a,(hl)
    dec a               ; pies
    ld c,a
    ld a,(iy+E_Y)
    sub 6
    cp c
    jr c,.rim
    ; dentro del hueco: bonus una vez por jugador
    ld a,(ix+P_ID)
    inc a
    ld c,a
    ld a,(iy+E_B)
    and c
    ret nz
    ld a,(iy+E_B)
    or c
    ld (iy+E_B),a
    ld de,$0050         ; 500 puntos
    push ix
    call add_points
    pop ix
    ld a,SFX_PING
    jp sfx_play
.rim:
    jp player_kill

; ================================================================== GLOBO CON CAPSULA (E_A = objeto)
pod_upd:
    ld a,(ix+E_ST)
    or a
    jr nz,.mv
    inc (ix+E_ST)
    ld (ix+E_VX),-12
    ld a,(ix+E_Y)
    ld (ix+E_B),a
.mv:
    call ent_movex
    inc (ix+E_AN)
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
bob_tbl: db 0,1,2,3,4,4,5,5,5,5,4,4,3,2,1,0

pod_draw:
    push af
    push bc
    ld hl,S_BALLOON1
    call draw_def
    pop bc
    pop af
    add a,16
    jr item_draw

; ================================================================== CAPSULA (E_A = objeto)
item_upd:
    jp ent_fall

item_draw:
    push af
    ld a,(ix+E_A)
    add a,a
    ld e,a
    ld d,0
    ld hl,item_defs
    add hl,de
    ld e,(hl)
    inc hl
    ld d,(hl)
    ex de,hl
    pop af
    jp draw_def
item_defs: dw S_ITEM_NORMAL,S_ITEM_RAPID,S_ITEM_SPREAD,S_ITEM_LASER,S_ITEM_GRENADE,S_ITEM_SHIELD,S_ITEM_LIFE,S_ITEM_MEDAL

; item_pickup: IX = jugador, IY = capsula
item_pickup:
    ld (iy+E_T),0
    ld a,SFX_PICKUP
    call sfx_play
    ld a,(iy+E_A)
    cp I_B
    jr c,.weap
    jr z,.shield
    cp I_1
    jr z,.life
    ld de,$0050         ; medalla: 500 puntos
    jp add_points
.weap:
    ld (ix+P_WEAP),a
    jp pl_hud
.shield:
    ld (ix+P_SHIELD),1
    jp pl_hud
.life:
    ld a,(ix+P_LIVES)
    cp 9
    jp nc,pl_hud
    inc (ix+P_LIVES)
    ld a,SFX_EXTRA
    call sfx_play
    jp pl_hud

; ================================================================== GENERADOR DE DUENDES
; parametro: cantidad << 4 | lado (0 derecha, 1 izquierda, 2 alterno). E_Y = y de los pies.
gen_upd:
    ld a,(ix+E_ST)
    or a
    jr nz,.run
    inc (ix+E_ST)
    ld a,(ix+E_A)
    rrca
    rrca
    rrca
    rrca
    and 15
    ld (ix+E_B),a
    ld a,(ix+E_A)
    and 3
    ld (ix+E_DIR),a
    ld (ix+E_TM),20
    ld a,(ix+E_DIR)
    cp 2
    ret nz
    ld (ix+E_C),0
    ret
.run:
    ld a,(arena_lock)
    or a
    jr nz,.end
    dec (ix+E_TM)
    ret nz
    ld a,(ix+E_B)
    or a
    jr z,.end
    ; no mas de 6 enemigos a la vez
    call ent_count
    cp 7
    jr nc,.later
    dec (ix+E_B)
    ; lado
    ld a,(ix+E_DIR)
    cp 2
    jr nz,.side
    ld a,(ix+E_C)
    xor 1
    ld (ix+E_C),a
.side:
    ld hl,(camx)
    or a
    ld de,256+12
    jr z,.r
    ld de,-12
.r:
    add hl,de
    ex de,hl
    ld b,(ix+E_Y)
    ld c,T_IMP
    xor a
    call ent_spawn
    ld a,(difficulty)
    or a
    ld a,70
    jr z,.t
    ld a,52
.t:
    ld (ix+E_TM),a
    ret
.later:
    ld (ix+E_TM),20
    ret
.end:
    ld (ix+E_T),0
    ret

; ent_count: A = entidades activas
ent_count:
    push ix
    ld ix,ent_base
    ld bc,ENT_N*256
    ld de,ENT_SZ
.lp:
    ld a,(ix+E_T)
    or a
    jr z,.n
    inc c
.n:
    add ix,de
    djnz .lp
    ld a,c
    pop ix
    ret

; ================================================================== MINIJEFE: CAÑON DOBLE
; Bloquea la camara y monta dos cañones sobre el carro (E_Y = y del pivote de los cañones).
mini_upd:
    ld a,1
    ld (cam_lock),a
    ld hl,(camx)
    ld (cam_target),hl
    ld b,(ix+E_Y)
    ld l,(ix+E_XL)
    ld h,(ix+E_XH)
    bit 6,(ix+E_A)
    jr z,.old
    ex de,hl
    call mini2_spawn
    jr .msg
.old:
    bit 7,(ix+E_A)
    jr z,.two
    ; torreta: un cañon de 24
    ld a,1
    ld (mini_left),a
    ex de,hl
    ld c,T_CANNON
    ld a,24
    call ent_spawn
    jr .msg
.two:
    ld a,2
    ld (mini_left),a
    push hl
    ld de,16
    add hl,de
    ex de,hl
    ld c,T_CANNON
    ld a,9
    push bc
    call ent_spawn
    pop bc
    pop hl
    ld de,48
    add hl,de
    ex de,hl
    ld a,9
    call ent_spawn
.msg:
    ld e,12
    call lv_getw
    call show_msg
    ld a,SFX_ROAR
    call sfx_play
    ld (ix+E_T),0
    ret

; ================================================================== PAYASO (lanza bombas)
; E_TM = tiempo hasta el siguiente lanzamiento; E_ST 2 = lanzando
clown_upd:
    ld a,(ix+E_ST)
    or a
    jr nz,.s
    inc (ix+E_ST)
    ld (ix+E_TM),50
    call ent_face_tgt
    or a
    ld a,12
    jr z,.d
    ld a,-12
.d:
    ld (ix+E_VX),a
.s:
    inc (ix+E_AN)
    ld a,(ix+E_ST)
    cp 2
    jr z,.throw
    call ent_wall
    call nz,ent_movex
    call ent_fall
    ld a,(ix+E_VIS)
    or a
    ret z
    dec (ix+E_TM)
    ret nz
    ld (ix+E_ST),2
    ld (ix+E_TM),20
    ret
.throw:
    call ent_fall
    dec (ix+E_TM)
    ret nz
    ld (ix+E_ST),1
    ld a,(difficulty)
    or a
    ld a,110
    jr z,.t
    ld a,80
.t:
    ld (ix+E_TM),a
    ; bomba hacia el jugador mas cercano: vx = dx/4 (tope 40), vy = -56
    call ent_target
    ret c
    ld a,h
    ld (tmp2),a         ; signo
    bit 7,h
    jr z,.pos
    ld a,l
    neg
    ld l,a
    ld h,0
.pos:
    ld a,h
    or a
    ld a,l
    jr z,.sm
    ld a,255
.sm:
    srl a
    srl a
    cp 40
    jr c,.cl
    ld a,40
.cl:
    ld d,a
    ld a,(tmp2)
    bit 7,a
    jr z,.r
    ld a,d
    neg
    ld d,a
.r:
    ld e,-56
    ld l,(ix+E_XL)
    ld h,(ix+E_XH)
    ld a,(ix+E_Y)
    sub 14
    ld c,3
    push ix
    call eb_new
    pop ix
    ld a,SFX_GREN
    jp sfx_play

clown_draw:
    ld d,a
    ld a,(ix+E_ST)
    cp 2
    ld a,d
    jr z,.th
    ld e,AD_CLOWN
    jp act_anim
.th:
    ld e,AD_THROW
    bit 7,(ix+E_VX)
    jr z,.te
    ld e,AD_THROW+2
.te:
    call act_def
    jp draw_def

; ================================================================== MURCIELAGO
; vuela hacia el jugador; E_B = altura base que se acerca a la del jugador, aleteo en seno
bat_upd:
    ld a,(ix+E_ST)
    or a
    jr nz,.s
    inc (ix+E_ST)
    ld a,(ix+E_Y)
    ld (ix+E_B),a
    call ent_face_tgt
    or a
    ld a,22
    jr z,.d
    ld a,-22
.d:
    ld (ix+E_VX),a
.s:
    inc (ix+E_AN)
    call ent_movex
    ; la base baja/sube hacia el pecho del objetivo un pixel cada 2 fotogramas
    ld a,(ix+E_AN)
    and 1
    jr nz,.y
    call ent_target
    jr c,.y
    ld a,(iy+P_Y)
    sub 12
    cp (ix+E_B)
    jr z,.y
    jr c,.upb
    inc (ix+E_B)
    jr .y
.upb:
    dec (ix+E_B)
.y:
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
    sub 3
    ld (ix+E_Y),a
    ret

bat_draw:
    ld e,AD_BAT
    bit 7,(ix+E_VX)
    jr z,.e
    ld e,AD_BAT+4
.e:
    bit 2,(ix+E_AN)     ; aleteo rapido
    jr z,.f
    inc e
    inc e
.f:
    call act_def
    jp draw_def
bat_anim:
    push af
    bit 2,(ix+E_AN)     ; aleteo rapido
    jr z,.a
    inc hl
    inc hl
.a:
    ld e,(hl)
    inc hl
    ld d,(hl)
    ex de,hl
    pop af
    jp draw_def
bat_defs: dw S_BAT_E1,S_BAT_E2,S_BAT_W1,S_BAT_W2

; ================================================================== DUENDE EN ZANCOS
stilt_upd:
    ld a,(ix+E_ST)
    or a
    jr nz,.s
    inc (ix+E_ST)
    call ent_face_tgt
    or a
    ld a,10
    jr z,.d
    ld a,-10
.d:
    ld (ix+E_VX),a
.s:
    inc (ix+E_AN)
    call ent_wall
    call nz,ent_movex
    jp ent_fall

stilt_draw:
    ld e,AD_STILT
    jp act_anim
stilt_defs: dw S_STILT_E1,S_STILT_E2,S_STILT_W1,S_STILT_W2

; ================================================================== POSTE DE SEÑALES
; Aviso durante 60 ticks en el borde derecho; luego cruza la pantalla a 2,5 px/tick. Agacharse.
post_upd:
    ld a,(ix+E_ST)
    or a
    jr nz,.s
    inc (ix+E_ST)
    ld (ix+E_TM),60
.s:
    ld a,(ix+E_TM)
    or a
    jr z,.go
    dec (ix+E_TM)
    ; esperando fuera de pantalla, a la derecha
    ld hl,(camx)
    ld de,256+16
    add hl,de
    ld (ix+E_XL),l
    ld (ix+E_XH),h
    ld a,(ix+E_TM)
    cp 1
    ret nz
    ld (ix+E_VX),-40
    ld a,SFX_DENY
    jp sfx_play
.go:
    jp ent_movex

post_draw:
    ld d,a
    ld a,(ix+E_TM)
    or a
    jr z,.pole
    ; aviso parpadeante en el borde
    ld a,(frame_lo)
    and 8
    ret z
    ld bc,236
    ld a,d
    sub 12
    ld hl,S_WARN
    jp draw_def
.pole:
    ld a,d
    ld hl,S_POST
    jp draw_def
