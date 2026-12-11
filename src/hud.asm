; hud.asm - marcador (filas 0 y 1, fijas: no les afecta el scroll)
;  fila 0: 1P puntos sombrero vidas arma | 2P ... (o RECORD en partida de 1 jugador)
;  fila 1: mensajes centrados o barra de vida del jefe

hud_draw_all:
    ld a,7
    ld (hud_dirty),a
    call hud_p1
    call hud_p2
    call hud_row1
    xor a
    ld (hud_dirty),a
    ret

; hud_update (VBlank): un bloque por fotograma
hud_update:
    ld hl,hud_dirty
    bit 0,(hl)
    jr z,.n0
    res 0,(hl)
    jp hud_p1
.n0:
    bit 1,(hl)
    jr z,.n1
    res 1,(hl)
    jp hud_p2
.n1:
    res 2,(hl)
    jp hud_row1

hud_p1:
    ld ix,plr_base
    ld e,1
    jr hud_block
hud_p2:
    ld ix,plr2_base
    ld a,(ix+P_ON)
    or a
    jr nz,.on
    ld a,(nplayers)
    cp 2
    jr z,.on
    ; partida de 1 jugador: record
    ld de,$0011
    call nt_addr
    call vram_wr
    ld hl,txt_hud_none  ; limpia el hueco y escribe HI pegado a la derecha
    call print_cont
    ld de,$0017
    call nt_addr
    call vram_wr
    ld hl,txt_hud_hi
    call print_cont
    ld hl,hiscore
    jp print_score
.on:
    ld e,17
; hud_block: IX = jugador, E = columna inicial
hud_block:
    ld d,0
    call nt_addr
    call vram_wr
    ld a,(ix+P_ID)
    or a
    ld hl,hud_tag1
    jr z,.t
    ld hl,hud_tag2
.t:
    ld a,(hl)
    call put_tile
    inc hl
    ld a,(hl)
    call put_tile
    inc hl
    ld a,' '
    call print_char
    ld a,(ix+P_ON)
    or a
    jr z,.notin
    ld a,(ix+P_ST)
    cp 3
    jr z,.out
    push hl
    push ix
    pop hl
    ld de,P_SC
    add hl,de
    call print_score
    pop hl
    ld a,' '
    call print_char
    ld a,(hl)           ; sombrero
    call put_tile
    ld a,(ix+P_LIVES)
    add a,'0'
    call print_char
    ld a,' '
    call print_char
    ld a,(ix+P_WEAP)
    ld e,a
    ld d,0
    ld hl,hud_weap
    add hl,de
    ld a,(hl)
    call put_tile
    ld a,(ix+P_SHIELD)
    or a
    ld a,'+'
    jr nz,.sh
    ld a,' '
.sh:
    jp print_char
.out:
    ld a,(credits)
    or a
    ld hl,txt_hud_join
    jr nz,.pc
.notin:
    ld hl,txt_hud_none
.pc:
    jp print_cont

; put_tile: A = tile de la fuente (indice absoluto), atributo 0
put_tile:
    out (VDP_DATA),a
    xor a
    out (VDP_DATA),a
    ret

hud_tag1: db T_R1,T_RP,T_HAT1
hud_tag2: db T_C2,T_CP,T_HAT2
hud_weap: db T_YN,T_YR,T_YS,T_YL,T_YG
txt_hud_hi:   db "HI ",0
txt_hud_join: db "PULSA 1     ",0
txt_hud_none: db "            ",0

; fila 1: mensaje, o la barra del jefe si no hay mensaje
hud_row1:
    ld hl,(msg_timer)
    ld a,h
    or l
    jr nz,.msg
    ld hl,(msg_ptr)
    ld a,(hl)
    cp 'P'              ; "PAUSA" se queda fijo
    jr z,.msg
    ld a,(boss_state)
    cp 2
    jr c,.msg
    cp 4
    jr c,.bar
.msg:
    ; limpiar la fila y centrar el texto
    ld de,$0100
    call nt_addr
    call vram_wr
    ld b,32
.cl:
    ld a,' '
    call print_char
    djnz .cl
    ld hl,(msg_ptr)
    ld d,1
    jp print_center31
.bar:
    ld de,$0100
    call nt_addr
    call vram_wr
    ld a,' '
    call print_char
    ld a,' '
    call print_char
    ld hl,(boss_def)
    ld de,BD_NAME
    add hl,de
    ld a,(hl)
    inc hl
    ld h,(hl)
    ld l,a
    call print_cont
    ; medias celdas = hp*32/hp_max (0..32), 16 celdas
    ld a,(boss_hp)
    ld l,a
    ld h,0
    add hl,hl
    add hl,hl
    add hl,hl
    add hl,hl
    add hl,hl
    ld a,(boss_hp_max)
    ld e,a
    ld d,0
    ld c,0
.dv:
    or a
    sbc hl,de
    jr c,.dd
    inc c
    jr .dv
.dd:
    ld a,(boss_hp)
    or a
    jr z,.z
    ld a,c
    or a
    jr nz,.z
    inc c               ; con vida, al menos media celda
.z:
    ld b,16
.bl:
    ld a,c
    cp 2
    jr c,.nf
    sub 2
    ld c,a
    ld a,T_BAR_F
    jr .pt
.nf:
    or a
    ld a,T_BAR_E
    jr z,.pt
    ld c,0
    ld a,T_BAR_H
.pt:
    call put_tile
    djnz .bl
    ld b,3
.sp:
    ld a,' '
    call print_char
    djnz .sp
    ret

