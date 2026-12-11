; sound.asm - reproductor de la banda sonora (formato CT2-PSG v1) y efectos de sonido.
;
; Formato de pista: registros "hhhh nnnn" + n escrituras literales al PSG. hhhh = espera en VBlanks
; despues del registro; $FF = fin (bucle o silencio). Las pistas estan en bancos propios y se
; paginan en el slot 2 solo mientras se leen (el banco anterior se lee del espejo de RAM en $FFFF).
;
; Arbitraje con los efectos: cada escritura de la musica se guarda en una sombra por canal; si un
; efecto ocupa el canal 2 (tono) o el 3 (ruido), la musica de ese canal no sale al PSG, y al acabar
; el efecto se restaura desde la sombra.

; snd_play: A = pista (MUS_*). Conserva BC, DE, HL.
snd_play:
    push bc
    push de
    push hl
    ld (snd_song),a
    ld l,a
    ld h,0
    add hl,hl
    add hl,hl
    ld de,music_table
    add hl,de
    ld a,(hl)
    ld (mus_bank),a
    inc hl
    ld e,(hl)
    inc hl
    ld d,(hl)
    inc hl
    ld (mus_ptr),de
    ld (mus_start),de
    ld a,(hl)
    ld (mus_loop),a
    xor a
    ld (mus_wait),a
    ld (mus_lch),a
    call mus_shadow_init
    ld a,1
    ld (mus_on),a
    ld (snd_playing),a
    pop hl
    pop de
    pop bc
    ret

mus_shadow_init:
    ld hl,mus_sh
    ld bc,$0480         ; 4 canales, latch de tono $80
.lp:
    ld (hl),c
    inc hl
    ld (hl),0
    inc hl
    ld a,c
    or $1F
    ld (hl),a           ; volumen mudo
    inc hl
    ld a,c
    add a,$20
    ld c,a
    djnz .lp
    ret

snd_stop:
    xor a
    ld (mus_on),a
    ld (snd_playing),a
    ld (sfx_active),a
    ld (snd_mute2),a
    ld (snd_mute3),a
snd_silence:
    ld a,$9F
    out (PSG_PORT),a
    ld a,$BF
    out (PSG_PORT),a
    ld a,$DF
    out (PSG_PORT),a
    ld a,$FF
    out (PSG_PORT),a
    ret

; snd_restore: vuelve a escribir el estado de la musica (al quitar la pausa)
snd_restore:
    ld a,(mus_on)
    or a
    ret z
    ld c,0
.lp:
    push bc
    call mus_restore_ch
    pop bc
    inc c
    ld a,c
    cp 4
    jr nz,.lp
    ret

; mus_restore_ch: C = canal
mus_restore_ch:
    ld a,c
    add a,a
    add a,c
    ld e,a
    ld d,0
    ld hl,mus_sh
    add hl,de
    ld a,(hl)
    out (PSG_PORT),a
    inc hl
    ld a,c
    cp 3
    jr z,.nohi
    ld a,(hl)
    out (PSG_PORT),a
.nohi:
    inc hl
    ld a,(hl)
    out (PSG_PORT),a
    ret

sound_update:
    call mus_tick
    jp sfx_update

mus_tick:
    ld a,(mus_on)
    or a
    ret z
    ld a,(mus_wait)
    or a
    jr z,.rd
    dec a
    ld (mus_wait),a
    ret
.rd:
    ld a,($FFFF)
    push af
    ld a,(mus_bank)
    ld ($FFFF),a
    ld hl,(mus_ptr)
    ld a,(hl)
    inc hl
    cp $FF
    jr nz,.rec
    ld a,(mus_loop)
    or a
    jr z,.end
    ld hl,(mus_start)
    ld a,(hl)
    inc hl
    cp $FF
    jr z,.end
.rec:
    ld b,a
    rrca
    rrca
    rrca
    rrca
    and 15
    ld (mus_wait),a
    ld a,b
    and 15
    jr z,.done
    ld b,a
.wl:
    ld a,(hl)
    inc hl
    call mus_write
    djnz .wl
.done:
    ld (mus_ptr),hl
    pop af
    ld ($FFFF),a
    ret
.end:
    xor a
    ld (mus_on),a
    ld (snd_playing),a
    call mus_shadow_init
    ld a,(snd_mute2)
    or a
    jr nz,.k2
    ld a,$DF
    out (PSG_PORT),a
.k2:
    ld a,(snd_mute3)
    or a
    jr nz,.k3
    ld a,$FF
    out (PSG_PORT),a
.k3:
    ld a,$9F
    out (PSG_PORT),a
    ld a,$BF
    out (PSG_PORT),a
    pop af
    ld ($FFFF),a
    ret

; mus_write: A = byte para el PSG. Conserva B y HL.
;  latch (bit 7): canal = bits 6-5, bit 4 = volumen. dato: va al registro del ultimo latch.
mus_write:
    push hl
    ld c,a
    bit 7,a
    jr z,.data
    rlca
    rlca
    rlca
    and 3
    ld e,a              ; canal
    add a,a
    bit 4,c
    jr z,.l0
    inc a
.l0:
    ld (mus_lch),a      ; canal*2 + volumen
    jr .idx
.data:
    ld a,(mus_lch)
    srl a
    ld e,a              ; canal
.idx:
    ; indice en la sombra: canal*3 + (latch: 0 tono / 2 volumen; dato: 1 tono / 2 volumen)
    ld a,e
    add a,a
    add a,e
    ld d,a
    ld a,(mus_lch)
    and 1
    jr z,.tn
    ld a,2
    jr .ad
.tn:
    bit 7,c
    ld a,0
    jr nz,.ad
    inc a
.ad:
    add a,d
    ld l,a
    ld h,0
    push de
    ld de,mus_sh
    add hl,de
    pop de
    ld (hl),c
    ; canal ocupado por un efecto?
    ld a,e
    cp 2
    jr nz,.n2
    ld a,(snd_mute2)
    jr .chk
.n2:
    cp 3
    jr nz,.out
    ld a,(snd_mute3)
.chk:
    or a
    jr nz,.x
.out:
    ld a,c
    out (PSG_PORT),a
.x:
    pop hl
    ret

; ------------------------------------------------------------------ efectos
; sfx_play: A = efecto (1..). Conserva todos los registros.
sfx_play:
    push af
    push bc
    push de
    push hl
    push af
    ld a,(sfx_active)
    or a
    call nz,sfx_release
    pop af
    dec a
    ld l,a
    ld h,0
    add hl,hl
    ld de,sfx_table
    add hl,de
    ld e,(hl)
    inc hl
    ld d,(hl)
    ld a,(de)
    inc de
    ld (sfx_ch),a
    ld (sfx_ptr),de
    xor a
    ld (sfx_dur),a
    ld a,1
    ld (sfx_active),a
    ld a,(sfx_ch)
    cp 3
    jr z,.m3
    ld a,1
    ld (snd_mute2),a
    jr .x
.m3:
    ld a,1
    ld (snd_mute3),a
.x:
    pop hl
    pop de
    pop bc
    pop af
    ret

sfx_update:
    ld a,(sfx_active)
    or a
    ret z
    ld a,(sfx_dur)
    or a
    jr nz,.run
    ld hl,(sfx_ptr)
    ld a,(hl)
    or a
    jp z,sfx_end
    ld (sfx_dur),a
    inc hl
    ld a,(hl)
    ld (sfx_vol),a
    inc hl
    ld e,(hl)
    inc hl
    ld d,(hl)
    inc hl
    ld (sfx_per),de
    ld a,(hl)
    inc hl
    ld (sfx_delta),a
    ld (sfx_ptr),hl
    ld a,(sfx_ch)
    cp 3
    jr nz,.run
    ld a,e
    and 7
    or $E0
    out (PSG_PORT),a
.run:
    ld hl,sfx_dur
    dec (hl)
    ld a,(sfx_ch)
    cp 3
    jr z,.vol
    ld hl,(sfx_per)
    ld a,(sfx_delta)
    ld e,a
    rla
    sbc a,a
    ld d,a
    add hl,de
    ld (sfx_per),hl
    ld a,l
    and $0F
    or $C0
    out (PSG_PORT),a
    ld a,l
    rrca
    rrca
    rrca
    rrca
    and $0F
    ld b,a
    ld a,h
    rlca
    rlca
    rlca
    rlca
    and $30
    or b
    out (PSG_PORT),a
    ld a,(sfx_vol)
    or $D0
    out (PSG_PORT),a
    ret
.vol:
    ld a,(sfx_vol)
    or $F0
    out (PSG_PORT),a
    ret

sfx_end:
    xor a
    ld (sfx_active),a
sfx_release:
    ld a,(sfx_ch)
    cp 3
    jr z,.n
    ld a,$DF
    out (PSG_PORT),a
    xor a
    ld (snd_mute2),a
    ld c,2
    jp snd_restore_one
.n:
    ld a,$FF
    out (PSG_PORT),a
    xor a
    ld (snd_mute3),a
    ld c,3
snd_restore_one:
    ld a,(mus_on)
    or a
    ret z
    jp mus_restore_ch
