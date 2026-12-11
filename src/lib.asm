; lib.asm - rutinas de bajo nivel: VDP, texto, mando, aleatorios, BCD

; ------------------------------------------------------------ VDP
; vdp_reg: A = valor, B = registro
vdp_reg:
    out (VDP_CTRL),a
    ld a,b
    or $80
    out (VDP_CTRL),a
    ret

; vram_wr: prepara escritura en VRAM en HL
vram_wr:
    ld a,l
    out (VDP_CTRL),a
    ld a,h
    or $40
    out (VDP_CTRL),a
    ret

; load_vram: HL = origen, DE = destino VRAM, BC = longitud (pantalla apagada o VBlank)
load_vram:
    ex de,hl
    call vram_wr
    ex de,hl
.lp:
    ld a,(hl)
    out (VDP_DATA),a
    inc hl
    dec bc
    ld a,b
    or c
    jr nz,.lp
    ret

; fill_vram: HL = destino, BC = longitud, A = valor
fill_vram:
    push af
    call vram_wr
    pop de
.lp:
    ld a,d
    out (VDP_DATA),a
    dec bc
    ld a,b
    or c
    jr nz,.lp
    ret

; load_pal: HL = origen, B = numero de colores, A = indice inicial
load_pal:
    out (VDP_CTRL),a
    ld a,$C0
    out (VDP_CTRL),a
    ld c,VDP_DATA
    otir
    ret

; pal_to_buf: HL = 16 colores -> pal_buf (fondo) y marca subida
pal_bg_to_buf:
    ld de,pal_buf
    ld bc,16
    ldir
    ld a,1
    ld (pal_dirty),a
    ret

pal_spr_to_buf:
    ld de,pal_buf+16
    ld bc,16
    ldir
    ld a,1
    ld (pal_dirty),a
    ret

display_off:
    ld a,$A0
    ld b,1
    jp vdp_reg

display_on:
    ld a,$E0
    ld b,1
    jp vdp_reg

; clear_nt: rellena la nametable con el tile A (atributo 0)
clear_nt:
    ld e,a
    ld hl,VRAM_NT
    call vram_wr
    ld bc,32*24
.lp:
    ld a,e
    out (VDP_DATA),a
    xor a
    out (VDP_DATA),a
    dec bc
    ld a,b
    or c
    jr nz,.lp
    ret

; hide_sprites: vacia el buffer SAT (y lo sube si la pantalla esta apagada)
hide_sprites:
    xor a
    ld (spr_n),a
    ld a,$D0
    ld (sat_y),a
    jp spr_begin

; fast_out: HL = origen, A = bytes (1..127) -> al puerto de datos del VDP con OUTI desenrollados
fast_out:
    ld c,VDP_DATA
    add a,a
    ld e,a
    ld d,0
    push hl
    ld hl,outi_end
    or a
    sbc hl,de
    ex (sp),hl
    ret

upload_sat:
    ld hl,VRAM_SAT
    call vram_wr
    ld a,(spr_n)
    or a
    jr z,.term
    ld hl,sat_y
    call fast_out
    ld a,(spr_n)
    cp 64
    jr z,.xn
.term:
    ld a,$D0
    out (VDP_DATA),a
.xn:
    ld a,(spr_n)
    or a
    ret z
    ld hl,VRAM_SAT+128
    call vram_wr
    ld hl,sat_xn
    ld a,(spr_n)
    cp 64
    jr c,.one
    ld a,64
    call fast_out
    ld a,64
    jp fast_out
.one:
    add a,a
    jp fast_out

upload_pal:
    ld a,(pal_dirty)
    or a
    ret z
    xor a
    ld (pal_dirty),a
    ld hl,pal_buf
    ld b,32
    xor a
    jp load_pal

; ------------------------------------------------------------ sprites
; ------------------------------------------------------------ sprites
; Buffer SAT con punteros de escritura: spr_yp -> sat_y (C020-C05F), spr_xp -> sat_xn (C060-C0DF).
spr_begin:
    ld hl,sat_y
    ld (spr_yp),hl
    ld hl,sat_xn
    ld (spr_xp),hl
    ret

; end_sprites: cierra la lista (y = $D0) y calcula spr_n
end_sprites:
    ld hl,(spr_yp)
    ld a,l
    sub sat_y&255
    ld (spr_n),a
    cp 64
    ret nc
    ld (hl),$D0
    ret

; draw_def: HL = definicion (n, (dx, dy, tile)*n), BC = x de pantalla del ancla (16 bits con
; signo), A = y de pantalla del ancla, dd_ofs = suma al numero de tile. Recorta por piezas.
draw_def:
    ld (dd_y),a
    ld a,b
    inc a
    cp 2
    ret nc              ; ancla muy fuera de pantalla (x < -256 o x > 511)
    ld a,b
    ld (dd_xh),a
    ; ancla bien dentro de la pantalla (x 24..231, y 56..191): sin recorte por piezas
    or a
    jr nz,.slow
    ld a,c
    sub 24
    cp 208
    jr nc,.slow
    ld a,(dd_y)
    sub 56
    cp 136
    jr nc,.slow
    ld a,(dd_y)
    dec a
    ld d,a
    ld a,(dd_ofs)
    ld e,a
    ld b,(hl)
    inc hl
    ; quedan huecos para todas las piezas?
    ld a,(spr_yp)
    add a,b
    cp (sat_y+65)&255
    jr nc,.slow2
    exx
    ld de,(spr_yp)
    ld hl,(spr_xp)
    exx
.fl:
    ld a,(hl)
    add a,c
    inc hl
    exx
    ld (hl),a
    inc l
    exx
    ld a,(hl)
    add a,d
    inc hl
    exx
    ld (de),a
    inc e
    exx
    ld a,(hl)
    add a,e
    inc hl
    exx
    ld (hl),a
    inc l
    exx
    djnz .fl
    exx
    ld (spr_yp),de
    ld (spr_xp),hl
    exx
    ret
.slow2:
    dec hl
.slow:
    ld b,(hl)
    inc hl
.lp:
    ld a,(hl)           ; dx
    inc hl
    ld d,a
    add a,c
    ld e,a              ; x bajo
    ld a,(dd_xh)
    adc a,0
    bit 7,d
    jr z,.p
    dec a
.p:
    or a
    jr nz,.sk2          ; fuera de 0..255
    ld a,(dd_y)
    add a,(hl)
    inc hl
    cp 16
    jr c,.sk1
    cp 192
    jr nc,.sk1
    dec a
    ld d,a              ; y - 1 para la SAT
    ld a,(dd_ofs)
    add a,(hl)
    inc hl
    push hl
    ld hl,(spr_yp)
    ex af,af'
    ld a,l
    cp (sat_y+64)&255
    jr z,.full
    ld (hl),d
    inc l
    ld (spr_yp),hl
    ld hl,(spr_xp)
    ld (hl),e
    inc l
    ex af,af'
    ld (hl),a
    inc l
    ld (spr_xp),hl
    pop hl
    djnz .lp
    ret
.full:
    pop hl
    ret
.sk2:
    inc hl
.sk1:
    inc hl
    djnz .lp
    ret

    include "../build/gen/outi.inc"

; ------------------------------------------------------------ texto
; nt_addr: D = fila, E = columna -> HL = direccion VRAM de la nametable
nt_addr:
    ld l,d
    ld h,0
    add hl,hl
    add hl,hl
    add hl,hl
    add hl,hl
    add hl,hl       ; fila*32
    ld a,e
    add a,l
    ld l,a
    jr nc,.n
    inc h
.n:
    add hl,hl       ; *2
    ld bc,VRAM_NT
    add hl,bc
    ret

; print_at: HL = cadena (0 = fin), D = fila, E = columna
print_at:
    push hl
    call nt_addr
    call vram_wr
    pop hl
print_cont:
.lp:
    ld a,(hl)
    or a
    ret z
    inc hl
    push hl
    ld l,a
    ld h,0
    ld bc,font_map
    add hl,bc
    ld l,(hl)
    ld h,0
    ld bc,(font_ofs)
    add hl,bc
    ld a,l
    out (VDP_DATA),a
    ld a,(text_attr)
    or h
    out (VDP_DATA),a
    pop hl
    jr .lp

; print_center: HL = cadena, D = fila (centra en 32 columnas)
; print_center31: centrado sobre las 31 columnas visibles en juego (la 0 esta oculta)
print_center31:
    ld c,33
    jr print_cen
print_center:
    ld c,32
print_cen:
    push hl
    ld b,0
.cnt:
    ld a,(hl)
    or a
    jr z,.done
    inc b
    inc hl
    jr .cnt
.done:
    ld a,c
    sub b
    srl a
    ld e,a
    pop hl
    jp print_at

; print_char: A = caracter (en posicion VRAM ya preparada). Conserva BC, DE, HL.
print_char:
    push hl
    push bc
    ld l,a
    ld h,0
    ld bc,font_map
    add hl,bc
    ld l,(hl)
    ld h,0
    ld bc,(font_ofs)
    add hl,bc
    ld a,l
    out (VDP_DATA),a
    ld a,(text_attr)
    or h
    out (VDP_DATA),a
    pop bc
    pop hl
    ret

; print_bcd: HL = puntero a B bytes BCD (alto primero), escribe 2*B cifras
print_bcd:
.lp:
    ld a,(hl)
    rrca
    rrca
    rrca
    rrca
    and $0F
    add a,'0'
    call print_char
    ld a,(hl)
    and $0F
    add a,'0'
    call print_char
    inc hl
    djnz .lp
    ret

; print_score: HL = 3 bytes BCD (puntos/10); imprime 6 cifras en la posicion preparada
print_score:
    ld a,(hl)
    and $0F
    add a,'0'
    call print_char
    inc hl
    ld b,2
    call print_bcd
    ld a,'0'
    jp print_char

; ------------------------------------------------------------ mando
; read_input: mando 1 -> joy/joy_new; mando 2 -> joy2/joy2_new (mismos bits)
read_input:
    in a,(JOY_PORT)
    cpl
    ld c,a
    and $3F
    ld b,a
    ld a,(joy)
    ld (joy_prev),a
    cpl
    and b
    ld (joy_new),a
    ld a,b
    ld (joy),a
    in a,(JOY_PORT2)
    cpl
    and $0F             ; izq, der, 1, 2 -> bits 2..5
    add a,a
    add a,a
    ld b,a
    ld a,c
    rlca
    rlca
    and 3               ; arriba, abajo del mando 2 (bits 6-7 del puerto $DC)
    or b
    ld b,a
    ld a,(joy2)
    ld (joy2_prev),a
    cpl
    and b
    ld (joy2_new),a
    ld a,b
    ld (joy2),a
    ret

; ------------------------------------------------------------ aleatorio (xorshift 16)
rand:
    push hl
    ld hl,(rnd_seed)
    ld a,h
    rra
    ld a,l
    rra
    xor h
    ld h,a
    ld a,l
    rra
    ld a,h
    rra
    xor l
    ld l,a
    xor h
    ld h,a
    ld (rnd_seed),hl
    pop hl
    ret

; ------------------------------------------------------------ esperar VBlank
wait_vbl:
    ld hl,vbl_flag
    ld (hl),0           ; esperar siempre a un VBlank nuevo (si el fotograma se alarga, se pierde uno)
.w:
    halt
    ld a,(hl)
    or a
    jr z,.w
    ld (hl),0
    ld hl,(frame_lo)
    inc hl
    ld (frame_lo),hl
    ret

; ------------------------------------------------------------------ centrado al pixel
; print_center_px: HL = cadena, D = fila. Centra sobre las 32 columnas; si la longitud es impar,
; compone sus letras desplazadas 4 px en tiles libres (a partir de px_next) para que quede exacta.
print_center_px:
    push hl
    ld b,0
.c:
    ld a,(hl)
    or a
    jr z,.d
    inc b
    inc hl
    jr .c
.d:
    pop hl
    bit 0,b
    jp z,print_center
    ld a,31
    sub b
    srl a
    ld e,a              ; primera columna
    inc b
    ld a,b
    ld (px_cnt),a       ; celdas = longitud + 1
    ld (px_str),hl
    push de
    ; si no cabe antes del tile 176, saltar al 256
    ld hl,(px_next)
    ld a,h
    or a
    jr nz,.ok
    ld a,l
    add a,b
    jr c,.hi
    cp FONT_BASE
    jr c,.ok
.hi:
    ld hl,256
    ld (px_next),hl
.ok:
    add hl,hl
    add hl,hl
    add hl,hl
    add hl,hl
    add hl,hl
    call vram_wr
    ld a,' '
    ld (px_prev),a
    ld hl,(px_str)
    ld a,(px_cnt)
    ld b,a
.tl:
    push bc
    ld a,(hl)
    or a
    jr nz,.ch
    ld a,' '
    dec hl
.ch:
    inc hl
    push hl
    ld c,a
    ld a,(px_prev)
    call glyph_ptr
    push de
    ld a,c
    ld (px_prev),a
    call glyph_ptr
    pop hl              ; HL = letra anterior, DE = actual
    ld b,32
.by:
    ld a,(hl)
    add a,a
    add a,a
    add a,a
    add a,a
    ld c,a
    ld a,(de)
    rrca
    rrca
    rrca
    rrca
    and $0F
    or c
    out (VDP_DATA),a
    inc hl
    inc de
    djnz .by
    pop hl
    pop bc
    djnz .tl
    ; fila de la nametable
    pop de
    call nt_addr
    call vram_wr
    ld a,(px_cnt)
    ld b,a
    ld hl,(px_next)
.nt:
    ld a,l
    out (VDP_DATA),a
    ld a,(text_attr)
    or h
    out (VDP_DATA),a
    inc hl
    djnz .nt
    ld (px_next),hl
    ret

; glyph_ptr: A = caracter -> DE = sus 32 bytes en la fuente (ROM)
glyph_ptr:
    push hl
    ld l,a
    ld h,0
    ld de,font_map
    add hl,de
    ld a,(hl)
    sub FONT_BASE
    ld l,a
    ld h,0
    add hl,hl
    add hl,hl
    add hl,hl
    add hl,hl
    add hl,hl
    ld de,font_game
    add hl,de
    ex de,hl
    pop hl
    ret
