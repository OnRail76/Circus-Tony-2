; boss2.asm - jefes de los actos 3-5 (comparten dibujo, vida, barra y muerte con boss.asm)
;
; GRIN, REY PAYASO (acto 3)
;  1 guantes por raíles (bajo: saltar; medio: agacharse), anticipacion de 30 ticks; rostro vulnerable
;  2 globos bomba que bajan despacio (se pueden reventar) y abanico de balas desde la boca
;  3 (< 30%) risa rapida: dos guantes por el MISMO rail desde los dos lados (el otro rail es seguro)
; EL GRAN VERDUGO (acto 4)
;  1 cuchillas que caen donde marca una sombra; craneo vulnerable
;  2 barrido de alas a ras de suelo con hueco central y abanico de balas
;  3 (< 35%) dos pendulos alternos; el torax solo es vulnerable 50 ticks en cada uno
; OCTOKING, REY DEL ABISMO (acto 5)
;  1 tentaculos que salen del suelo tras una señal; ojos vulnerables mientras estan fuera
;  2 ojos activos: disparos curvos y octolings (maximo 2)
;  3 (< 40%) corona agrietada: la boca se abre 55 ticks con rafaga radial; alterna con tentaculos

AT_B2       equ 12
M_GLOVE     equ 0
M_FAN       equ 1
M_BLADES    equ 2
M_DIAG      equ 3
M_PEND      equ 4
M_TENT      equ 5
M_CURVE     equ 6
M_MOUTH     equ 7

boss_grin:
    db 139,202, 90,42,131,61
    db 190,46,92,48
    db 194,54,96,64
    db 168,22
    dw txt_grin_name,txt_grin_warn
boss_verdugo:
    db 162,235, 105,57,153,82
    db 198,30,100,32
    db 202,40,96,64
    db 168,22
    dw txt_verd_name,txt_verd_warn
boss_octo:
    db 232,255, 151,93,166,102
    db 174,46,98,24
    db 178,70,80,80
    db 136,18
    dw txt_octo_name,txt_octo_warn
txt_grin_name: db "GRIN       ",0
txt_verd_name: db "VERDUGO    ",0
txt_octo_name: db "OCTOKING   ",0
txt_grin_warn: db "¡CUIDADO: GRIN, REY PAYASO!",0
txt_verd_warn: db "¡CUIDADO: GRAN VERDUGO!",0
txt_octo_warn: db "¡CUIDADO: OCTOKING!",0

box_chest: db 198,30,124,28     ; torax del Verdugo
box_mouth: db 174,44,114,22     ; boca de Octoking

; b2_box: HL = caja (x, ancho, y, alto) -> punto debil
b2_box:
    ld de,boss_fx
    ld bc,4
    ldir
    ret
b2_face:                ; punto debil de la definicion
    ld hl,(boss_def)
    ld de,BD_FACE
    add hl,de
    jr b2_box

; ------------------------------------------------------------------ reposo y eleccion del ataque
b2_idle:
    ld a,(boss_act)
    cp 3
    ld a,3
    jr z,.p
    xor a
.p:
    call boss_set_pose
    call b2_vuln_rest
    call atk_done
    ret nz
    ld hl,boss_cycle
    inc (hl)
    ld a,(cur_level)
    cp 4
    jp z,verd_next
    jp nc,octo_next
    jp grin_next

; vulnerabilidad en reposo
b2_vuln_rest:
    ld a,(cur_level)
    cp 4
    jr z,.v
    jr nc,.o
    ld a,1              ; Grin: el rostro siempre
    jr .set
.v:
    ld a,(boss_act)     ; Verdugo: el craneo salvo en el acto 3
    cp 3
    ld a,0
    jr z,.set
    inc a
    jr .set
.o:
    ld a,(boss_act)     ; Octoking: los ojos en el acto 2
    cp 2
    ld a,0
    jr nz,.set
    inc a
.set:
    ld (boss_vuln),a
    ret

; b2_go: A = modo, HL = duracion, C = tick a partir del cual pasa de anticipacion a ataque
b2_go:
    ld (b2_mode),a
    ld a,c
    ld (b2_t),a
    ld a,AT_B2
    jp set_atk

; b2_rest: vuelve al reposo durante HL ticks
b2_rest:
    ld a,AT_IDLE
    jp set_atk

; ------------------------------------------------------------------ bucle de ataque
b2_run:
    ; pose: anticipacion (1) mientras atk_t > b2_t; despues ataque (2) o furia (3) en el acto 3
    ld hl,(atk_t)
    ld a,h
    or a
    jr nz,.wind
    ld a,(b2_t)
    cp l
    jr c,.wind
    ld a,(boss_act)
    cp 3
    ld a,3
    jr z,.pp
    ld a,2
    jr .pp
.wind:
    ld a,1
.pp:
    call boss_set_pose
    call atk_done
    jr nz,.ev
    call b2_face
    ld a,(boss_act)
    cp 3
    ld hl,36
    jr z,b2_rest
    ld hl,50
    jr b2_rest
.ev:
    ld a,(b2_mode)
    add a,a
    ld e,a
    ld d,0
    ld hl,b2_ev_tbl
    add hl,de
    ld a,(hl)
    inc hl
    ld h,(hl)
    ld l,a
    ld a,(atk_t)
    jp (hl)
b2_ev_tbl: dw b2_none,ev_fan,b2_none,ev_diag,ev_pend,ev_tent,ev_curve,ev_mouth
b2_none:
    ret

; ================================================================== GRIN
grin_next:
    ld a,(boss_act)
    cp 2
    jr z,.a2
    jr nc,.a3
    ; guante desde el lado del jefe por un rail al azar
    call b2_rail_pick
    ld c,T_GLOVE
    xor a
    call grin_glove
    ld a,M_GLOVE
    ld hl,64
    ld c,34
    jp b2_go
.a2:
    ld a,(boss_cycle)
    and 1
    jr z,.fan
    ; tres globos bomba en tres de cuatro calles
    call rand
    and 3
    ld (b2_side),a      ; calle libre
    ld b,0
.bl:
    ld a,b
    ld hl,b2_side
    cp (hl)
    jr z,.bn
    push bc
    ld a,b              ; x = 16 + 40 * calle
    ld e,40
    ld d,0
    ld hl,16
.mm:
    or a
    jr z,.mo
    add hl,de
    dec a
    jr .mm
.mo:
    ld de,(camx)
    add hl,de
    ex de,hl
    ld b,30
    ld c,T_BBOMB
    xor a
    call ent_spawn
    pop bc
.bn:
    inc b
    ld a,b
    cp 4
    jr c,.bl
    ld a,M_GLOVE
    ld hl,90
    ld c,60
    jp b2_go
.fan:
    ld a,M_FAN
    ld hl,64
    ld c,44
    jp b2_go
.a3:
    ; risa: dos guantes rapidos por el mismo rail, uno por cada lado; luego abanico
    call b2_rail_pick
    ld a,2
    call grin_glove
    ld a,3
    call grin_glove
    ld a,M_FAN
    ld hl,56
    ld c,40
    ld a,(difficulty)
    or a
    jr z,.n
    ld hl,48
.n:
    ld a,M_FAN
    jp b2_go

; b2_rail_pick: b2_rail = y del rail (150 bajo / 138 medio), al azar
b2_rail_pick:
    call rand
    and 1
    ld a,150
    jr z,.s
    ld a,138
.s:
    ld (b2_rail),a
    ret

; grin_glove: A = parametro (bit 0 desde la izquierda, bit 1 rapido)
grin_glove:
    ld (tmp1),a
    ld hl,184
    bit 0,a
    jr z,.x
    ld hl,12
.x:
    ld de,(camx)
    add hl,de
    ex de,hl
    ld a,(b2_rail)
    ld b,a
    ld c,T_GLOVE
    ld a,(tmp1)
    jp ent_spawn

; abanicos desde la boca de Grin (o el craneo del Verdugo) en los ticks 40 y 20
ev_fan:
    cp 40
    jr z,.f
    cp 20
    ret nz
.f:
    call boss_pick_target
    ret c
    ld hl,216
    ld a,(cur_level)
    cp 3
    ld a,128
    jr z,.g
    ld hl,214
    ld a,116
.g:
    ld de,(camx)
    add hl,de
    call aim_dir
    call fan3
    ld a,SFX_SPREAD
    jp sfx_play

; ================================================================== VERDUGO
verd_next:
    ld a,(boss_act)
    cp 2
    jr z,.a2
    jr nc,.a3
    ; cuchillas: una sobre el jugador y otra a 40 px
    call boss_pick_target
    ret c
    ld a,(iy+P_SX)
    call verd_blade
    call rand
    and 1
    ld a,(iy+P_SX)
    jr z,.l
    add a,40
    jr .b
.l:
    sub 40
.b:
    call verd_blade
    ld a,M_BLADES
    ld hl,80
    ld c,52
    ld a,(difficulty)
    or a
    jr z,.n
    ld hl,66
.n:
    ld a,M_BLADES
    jp b2_go
.a2:
    ld a,(boss_cycle)
    and 1
    jr z,.diag
    ; barrido de alas con hueco en el centro (columnas 8-10)
    ld a,8
    ld (gap_lo),a
    ld a,10
    ld (gap_hi),a
    ld a,AT_WINDUP
    ld hl,36
    jp set_atk
.diag:
    ld a,M_FAN
    ld hl,64
    ld c,44
    jp b2_go
.a3:
    ; pendulo alterno y torax abierto
    ld a,(b2_side)
    xor 1
    ld (b2_side),a
    ld hl,72
    jr z,.ps
    ld hl,120
.ps:
    ld de,(camx)
    add hl,de
    ex de,hl
    ld b,100
    ld c,T_PEND
    ld a,(b2_side)
    call ent_spawn
    ld hl,box_chest
    call b2_box
    ld a,M_PEND
    ld hl,136
    ld c,136
    jp b2_go

; verd_blade: A = x de pantalla (se limita a la arena)
verd_blade:
    cp 12
    jr nc,.a
    ld a,12
.a:
    cp 172
    jr c,.b
    ld a,172
.b:
    ld l,a
    ld h,0
    ld de,(camx)
    add hl,de
    ex de,hl
    ld b,30
    ld c,T_FBLADE
    xor a
    jp ent_spawn

ev_diag:
    ret

; torax vulnerable los primeros 50 ticks del pendulo
ev_pend:
    cp 86
    ld b,1
    jr nc,.v
    ld b,0
.v:
    ld a,b
    ld (boss_vuln),a
    ret

; ================================================================== OCTOKING
octo_next:
    ld a,(boss_act)
    cp 2
    jr z,.a2
    jr c,.tent
    ; acto 3: boca abierta y tentaculos alternos
    ld a,(boss_cycle)
    and 1
    jr z,.tent
    ld hl,box_mouth
    call b2_box
    ld a,1
    ld (boss_vuln),a
    ld a,M_MOUTH
    ld hl,70
    ld c,70
    jp b2_go
.a2:
    ; octolings (maximo 2) y disparos curvos
    ld c,T_OCTO
    call count_type
    cp 2
    jr nc,.cv
    ld a,(boss_cycle)
    and 3
    jr nz,.cv
    ld hl,(camx)
    ld de,120
    add hl,de
    ex de,hl
    ld b,40
    ld c,T_OCTO
    xor a
    call ent_spawn
.cv:
    ld a,M_CURVE
    ld hl,72
    ld c,60
    jp b2_go
.tent:
    ; dos tentaculos: en la calle mas cercana al jugador y dos calles mas alla
    call boss_pick_target
    ret c
    ld a,(iy+P_SX)
    srl a
    srl a
    srl a
    srl a
    srl a               ; /32
    cp 4
    jr c,.c
    ld a,3
.c:
    ld (b2_side),a
    call octo_tent
    ld a,(b2_side)
    add a,2
    and 3
    call octo_tent
    ld a,M_TENT
    ld hl,110
    ld c,80
    jp b2_go

; octo_tent: A = calle 0..3 (x de pantalla 20 + 34 * calle)
octo_tent:
    ld b,a
    ld hl,20
    ld de,34
    or a
    jr z,.x
.m:
    add hl,de
    djnz .m
.x:
    ld de,(camx)
    add hl,de
    ex de,hl
    ld b,200
    ld c,T_TENT
    xor a
    jp ent_spawn

; ojos vulnerables mientras los tentaculos estan fuera (en el acto 1)
ev_tent:
    ld b,a
    ld a,(boss_act)
    cp 1
    ret nz
    ld a,b
    cp 64
    ld c,0
    jr nc,.s
    cp 16
    jr c,.s
    inc c
.s:
    ld a,c
    ld (boss_vuln),a
    ret

; disparos curvos desde la boca en los ticks 54, 40 y 26
ev_curve:
    cp 54
    jr z,.f
    cp 40
    jr z,.f
    cp 26
    ret nz
.f:
    call rand
    and 31
    add a,14
    neg
    ld d,a
    ld e,-52
    ld hl,(camx)
    ld bc,194
    add hl,bc
    ld a,122
    ld c,2
    call eb_new
    ld a,SFX_GREN
    jp sfx_play

; boca abierta: rafagas radiales parciales en los ticks 60 y 30
ev_mouth:
    cp 60
    jr z,.r1
    cp 30
    jr z,.r2
    cp 1
    ret nz
    xor a
    ld (boss_vuln),a
    ret
.r1:
    ld b,2
    ld c,7
    jr .burst
.r2:
    ld b,3
    ld c,6
.burst:
    ld hl,(camx)
    ld de,196
    add hl,de
    ld (tmp16),hl
    ld a,124
    ld (tmp3),a
.bl:
    push bc
    ld a,b
    call eb_dir
    pop bc
    inc b
    ld a,b
    cp c
    jr c,.bl
    ld a,SFX_LASER
    jp sfx_play
