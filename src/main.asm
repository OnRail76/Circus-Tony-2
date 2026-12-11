; ======================================================================
;  CIRCUS TONY 2: THE CURSED CIRCUS  -  Sega Master System
;  (c) 2026 Tony C. Ware - V1.0 (actos 1 a 5, 1-2 jugadores)
;  Ensamblar con tools/z80asm.py (ver LEEME). ROM de 256 KB, mapper Sega.
;  Bancos: 0-1 codigo | 2 titulo | 3-5 Tony y Zak | 6-7 actos 1-2 | 8-14 banda sonora | 15 sprites de acto
; ======================================================================

    include "ram.inc"
    include "../build/gen/defs.inc"

LEVEL_BANK0 equ 6
TITLE_BANK  equ 2

    org $0000
    di
    im 1
    ld sp,$DFF0
    jp init

    org $0038
irq_handler:
    push af
    in a,(VDP_CTRL)
    ld a,1
    ld (vbl_flag),a
    pop af
    ei
    reti

    org $0066
nmi_handler:
    push af
    ld a,1
    ld (nmi_flag),a
    pop af
    retn

    org $0080
init:
    xor a
    ld ($FFFC),a
    ld ($FFFD),a
    inc a
    ld ($FFFE),a
    inc a
    ld ($FFFF),a
    ld hl,$C000
    ld de,$C001
    ld bc,$1FEF
    ld (hl),0
    ldir
    ld hl,vdp_init_tbl
    ld b,0
.r:
    ld a,(hl)
    push bc
    call vdp_reg
    pop bc
    inc hl
    inc b
    ld a,b
    cp 11
    jr nz,.r
    ld hl,0
    ld bc,$4000
    xor a
    call fill_vram
    call snd_stop
    ld hl,$2026
    ld (rnd_seed),hl
    ld a,$20            ; record inicial 20000
    ld (hiscore+1),a
    ld a,1
    ld (nplayers),a
    ld a,ST_TITLE
    call set_state
    ei

main_loop:
    call wait_vbl
    call vbl_tasks
    call read_input
    ld a,(paused)
    or a
    call z,sound_update
    ld a,(game_state)
    add a,a
    ld l,a
    ld h,0
    ld de,state_upd
    add hl,de
    ld a,(hl)
    inc hl
    ld h,(hl)
    ld l,a
    call call_hl
    jr main_loop

call_hl:
    jp (hl)

vdp_init_tbl:
    db $26,$A0,$FF,$FF,$FF,$FF,$FF,$01,$00,$00,$FF

; ------------------------------------------------------------------ VBlank
; Siempre: SAT, paleta, scroll y columna nueva. Despues, o un fotograma de heroe (288 bytes)
; o los parches y el marcador: nunca las dos cosas en el mismo VBlank.
vbl_tasks:
    call upload_sat
    call upload_pal
    ld a,(vbl_mode)
    or a
    ret z
    ld a,(scroll_x)
    ld b,8
    call vdp_reg
    ld a,(col_pending)
    or a
    call nz,draw_col_vram
    call anim_vbl
    call hero_vbl
    ret c                   ; ya se ha subido un heroe
    ld a,(boss_load_n)
    or a
    jp nz,boss_load_vbl
    ld a,(patch_n)
    or a
    jp nz,do_patches
    ld a,(hud_dirty)
    or a
    jp nz,hud_update
    ret

; ------------------------------------------------------------------ estados
; Las inicializaciones escriben mucho en el VDP: sin interrupciones, porque la del VBlank lee el
; puerto de control y romperia una direccion a medio escribir.
set_state:
    ld (game_state),a
    ld hl,0
    ld (state_timer),hl
    add a,a
    ld l,a
    ld h,0
    ld de,state_init
    add hl,de
    ld a,(hl)
    inc hl
    ld h,(hl)
    ld l,a
    di
    call call_hl
    ei
    ret

state_init:
    dw st_title_init, st_card_init, play_init, st_over_init, st_clear_init, st_end_init, st_cont_init
state_upd:
    dw st_title_upd, st_card_upd, st_play_upd, st_over_upd, st_clear_upd, st_end_upd, st_cont_upd

tick_timer:
    ld hl,(state_timer)
    inc hl
    ld (state_timer),hl
    ret

; text_screen: pantalla de texto (fuente en el tile FONT_BASE, fondo marino)
text_screen:
    call display_off
    xor a
    ld (vbl_mode),a
    ld a,$06            ; sin columna oculta: 32 columnas para centrar bien
    ld b,0
    call vdp_reg
    xor a
    ld b,8
    call vdp_reg
    ld hl,font_game
    ld de,FONT_BASE*32
    ld bc,FONT_COUNT*32
    call load_vram
    ld a,FONT_BASE
    call clear_nt
    ld hl,pal_text
    call pal_bg_to_buf
    ld hl,pal_spr
    call pal_spr_to_buf
    call upload_pal
    ld hl,0
    ld (font_ofs),hl
    ld (px_next),hl
    xor a
    ld (text_attr),a
    call hide_sprites
    jp upload_sat

; print_lines: HL = lista de (fila, atributo, cadena 0)... terminada en 255
print_lines:
.lp:
    ld a,(hl)
    cp 255
    ret z
    ld d,a
    inc hl
    ld a,(hl)
    ld (text_attr),a
    inc hl
    push hl
    call print_center_px
    pop hl
.sk:
    ld a,(hl)
    inc hl
    or a
    jr nz,.sk
    jr .lp

; ---------------- TITULO
st_title_init:
    call display_off
    xor a
    ld (vbl_mode),a
    ld (cheat),a
    ld (cheat_step),a
    ld (up_count),a
    ld (paused),a
    inc a
    ld (stage_sel),a
    call snd_stop
    ld a,TITLE_BANK
    ld ($FFFF),a
    ld a,$06
    ld b,0
    call vdp_reg
    xor a
    ld b,8
    call vdp_reg
    ld hl,title_tiles
    ld de,0
    ld bc,TITLE_NTILES*32
    call load_vram
    ld de,VRAM_SPR
    ld bc,TITLE_NTILES2*32+1
    call load_vram          ; HL sigue en el tile siguiente
    ld hl,font_game
    ld de,FONT_BASE*32
    ld bc,FONT_COUNT*32
    call load_vram
    ld hl,title_map
    ld de,VRAM_NT
    ld bc,24*64
    call load_vram
    ld hl,title_pal
    call pal_bg_to_buf
    ld hl,pal_spr
    call pal_spr_to_buf
    call upload_pal
    ld hl,0
    ld (font_ofs),hl
    xor a
    ld (text_attr),a
    ld hl,TPX_COPY
    ld (px_next),hl
    ld hl,title_lines
    call print_lines
    call title_menu
    ld de,$1509
    call nt_addr
    call vram_wr
    ld hl,txt_record
    call print_cont
    ld hl,hiscore
    call print_score
    call hide_sprites
    call upload_sat
    ld a,MUS_TITLE
    call snd_play
    jp display_on

TPX_COPY  equ 262
TPX_SEL   equ 284
TPX_MENU  equ 306
TPX_DIFF  equ 328
TPX_START equ 354
title_lines:
    db 23,0,"© 2026 TONY C. WARE",0
    db 255
txt_record: db "RÉCORD  ",0
txt_start:  db "PULSA 1 PARA EMPEZAR",0
txt_blank:  db "                    ",0
txt_cheat:  db "INVENCIBLE - ACTO n",0
txt_stage:  db "EMPEZAR EN EL ACTO n",0,0

; title_menu: dibuja las dos opciones con el cursor
title_menu:
    ld a,(nplayers)
    cp 2
    ld hl,tm_1p
    jr nz,.a
    ld hl,tm_2p
.a:
    ld d,15
    ld bc,TPX_MENU
    ld (px_next),bc
    call print_center_px
    ld a,(difficulty)
    or a
    ld hl,tm_norm
    jr z,.b
    ld hl,tm_hard
.b:
    ld d,17
    ld bc,TPX_DIFF
    ld (px_next),bc
    jp print_center_px
tm_1p:   db "<  JUGADORES: 1  >",0
tm_2p:   db "<  JUGADORES: 2  >",0
tm_norm: db "  BOTÓN 2: NORMAL  ",0
tm_hard: db " BOTÓN 2: HARDCORE ",0

st_title_upd:
    call tick_timer
    ; las bombillas del titulo parpadean (colores 11 y 7 se alternan)
    ld a,(frame_lo)
    and 15
    jr nz,.nn
    ld a,(frame_lo)
    and 16
    ld a,(title_pal+13)
    ld b,a
    ld a,(title_pal+14)
    jr z,.sw
    ld c,a
    ld a,b
    ld b,c
.sw:
    ld (pal_buf+13),a
    ld a,b
    ld (pal_buf+14),a
    ld a,1
    ld (pal_dirty),a
.nn:
    ld a,(frame_lo)
    and 31
    jr nz,.nb
    ld a,(frame_lo)
    and 32
    ld hl,txt_start
    jr z,.pb
    ld hl,txt_blank
.pb:
    ld d,19
    ld bc,TPX_START
    ld (px_next),bc
    call print_center_px
.nb:
    ld a,(joy_new)
    ld c,a
    ld a,(joy2_new)
    and (1<<J_B1)
    or c
    ret z
    ld c,a
    ; arriba/abajo: no hay mas opciones visibles; izquierda/derecha cambian jugadores (y con
    ; abajo pulsado... no: la dificultad se cambia con arriba/abajo+lado no). Sencillo:
    ; IZQ/DER = numero de jugadores, ARRIBA x3 = selector de acto, 2 = dificultad
    bit J_LEFT,c
    jr nz,.np
    bit J_RIGHT,c
    jr z,.nlr
.np:
    ld a,(nplayers)
    xor 3
    ld (nplayers),a
    call title_menu
    ld a,SFX_PICKUP
    call sfx_play
    ld a,(joy_new)
    ld c,a
.nlr:
    bit J_B2,c
    jr z,.nd2x
    ld a,(difficulty)
    xor 1
    ld (difficulty),a
    call title_menu
    ld a,SFX_PICKUP
    call sfx_play
    xor a
    ld (cheat_step),a
    ret
.nd2x:
    ld a,(cheat)
    or a
    jr z,.nsel
    ; truco activo: arriba/abajo eligen el acto
    bit J_UP,c
    jr z,.cdn
    ld a,(stage_sel)
    inc a
    cp LAST_LEVEL+1
    jr c,.cs
    ld a,1
    jr .cs
.cdn:
    bit J_DOWN,c
    jr z,.nu
    ld a,(stage_sel)
    dec a
    jr nz,.cs
    ld a,LAST_LEVEL
.cs:
    ld (stage_sel),a
    ld a,SFX_PICKUP
    call sfx_play
    call cheat_line
    ld a,(joy_new)
    and (1<<J_B1)
    ret z
    jr .go2
.nsel:
    ; selector de acto oculto: arriba x3
    bit J_UP,c
    jr z,.nu
    ld hl,up_count
    inc (hl)
    ld a,(hl)
    cp 3
    jr c,.nu
    jr z,.sh
    ld a,(stage_sel)
    inc a
    cp LAST_LEVEL+1
    jr c,.ss
    ld a,1
.ss:
    ld (stage_sel),a
.sh:
    ld hl,txt_stage
    ld de,txt_buf
    ld bc,22
    ldir
    ld a,(stage_sel)
    add a,'0'
    ld (txt_buf+19),a
    ld hl,txt_buf
    ld d,13
    ld bc,TPX_SEL
    ld (px_next),bc
    call print_center_px
    ld a,SFX_PICKUP
    call sfx_play
    ld a,(joy_new)
    ld c,a
.nu:
    ; truco: abajo, abajo, 1
    bit J_DOWN,c
    jr z,.nd
    ld a,(cheat_step)
    cp 2
    jr nc,.nd2
    inc a
    ld (cheat_step),a
    jr .nd2
.nd:
    ld a,c
    and (1<<J_B1)
    jr nz,.nd2
    xor a
    ld (cheat_step),a
.nd2:
    bit J_B1,c
    ret z
.go2:
    ld a,(cheat_step)
    cp 2
    jr nz,.go
    ld a,(cheat)
    or a
    jr nz,.go           ; ya activo: 1 empieza
    ld a,1
    ld (cheat),a
    xor a
    ld (cheat_step),a
    ld a,SFX_CHEAT
    call sfx_play
    jp cheat_line       ; invencible + selector de acto (arriba/abajo); 1 empieza
.go:
    call new_game
    ld a,ST_CARD
    jp set_state

; cheat_line: "INVENCIBLE - ACTO n" en la fila 13 del titulo
cheat_line:
    ld hl,txt_cheat
    ld de,txt_buf
    ld bc,20
    ldir
    ld a,(stage_sel)
    add a,'0'
    ld (txt_buf+18),a
    ld hl,txt_buf
    ld d,13
    ld bc,TPX_SEL
    ld (px_next),bc
    jp print_center_px

new_game:
    ld hl,plr_base
    ld de,plr_base+1
    ld bc,PL_SZ*2-1
    ld (hl),0
    ldir
    ld a,(difficulty)
    or a
    ld a,3
    jr z,.c
    xor a
.c:
    ld (credits),a
    ld ix,plr_base
    ld (ix+P_ID),0
    ld (ix+P_SLOT),0
    ld hl,tony_frames
    ld (ix+P_FRL),l
    ld (ix+P_FRH),h
    call player_new
    ld ix,plr2_base
    ld (ix+P_ID),1
    ld (ix+P_SLOT),9
    ld hl,lola_frames
    ld (ix+P_FRL),l
    ld (ix+P_FRH),h
    ld a,(nplayers)
    cp 2
    call z,player_new
    ld a,(stage_sel)
    ld (cur_level),a
    xor a
    ld (checkpoint),a
    jp lv_select

; player_new: IX = jugador -> en juego con 3 vidas y puntuacion a cero
player_new:
    ld (ix+P_ON),1
    ld (ix+P_ST),0
    ld (ix+P_LIVES),3
    xor a
    ld (ix+P_SC),a
    ld (ix+P_SC+1),a
    ld (ix+P_SC+2),a
    ld (ix+P_EXTRA),a
    ld (ix+P_WEAP),a
    ld (ix+P_SHIELD),a
    ret

; ---------------- TARJETA DEL ACTO
st_card_init:
    call snd_stop
    call text_screen
    ld e,4
    call lv_getw
    call print_lines
    ld a,MUS_NEXT
    call snd_play
    jp display_on

card1:
    db 8,0,"ACTO 1",0
    db 11,0,"LA GRAN CARPA MALDITA",0
    db 15,0,"EL MAYOR ESPECTÁCULO",0
    db 17,0,"DEL INFIERNO",0
    db 255
card2:
    db 8,0,"ACTO 2",0
    db 11,0,"EL TREN DE LOS CONDENADOS",0
    db 15,0,"PRÓXIMA PARADA:",0
    db 17,0,"NINGUNA",0
    db 255
card3:
    db 8,0,"ACTO 3",0
    db 11,0,"LA FERIA DE LAS PESADILLAS",0
    db 15,0,"CARRUSELES, ESPEJOS",0
    db 17,0,"Y RISAS QUE NO ACABAN",0
    db 255
card4:
    db 8,0,"ACTO 4",0
    db 11,0,"EL CIRCO DE LAS ALTURAS",0
    db 15,0,"SIN RED",0
    db 17,0,"Y SIN VUELTA ATRÁS",0
    db 255
card5:
    db 8,0,"ACTO 5",0
    db 11,0,"EL CIRCO DIMENSIONAL",0
    db 15,0,"LA ÚLTIMA FUNCIÓN",0
    db 17,0,"EMPIEZA AL OTRO LADO",0
    db 255

; ------------------------------------------------------------------ actos
; level_tbl (16 bytes por acto): banco, musica de fase, musica de jefe, juego de sprites,
;  tarjeta, mensaje de inicio, jefe, texto de superado, aviso del minijefe, minijefe destruido
LAST_LEVEL equ 5
LEVEL_BANK3 equ 16
level_tbl:
    db LEVEL_BANK0,MUS_STAGE1,MUS_BOSS1,0
    dw card1,txt_act1,boss_bafomet,txt_clear1,txt_mini1,txt_minid1
    db LEVEL_BANK0+1,MUS_STAGE2,MUS_BOSS2,1
    dw card2,txt_act2,boss_loco,txt_clear2,txt_mini2,txt_minid2
    db LEVEL_BANK3,MUS_STAGE3,MUS_BOSS3,2
    dw card3,txt_act3,boss_grin,txt_clear3,txt_mini3,txt_minid3
    db LEVEL_BANK3+1,MUS_STAGE4,MUS_BOSS4,3
    dw card4,txt_act4,boss_verdugo,txt_clear4,txt_mini4,txt_minid4
    db LEVEL_BANK3+2,MUS_STAGE5,MUS_BOSS5,4
    dw card5,txt_act5,boss_octo,txt_clear5,txt_mini5,txt_minid5
txt_act1:   db "ACTO 1: LA GRAN CARPA MALDITA",0
txt_act2:   db "ACTO 2: EL TREN DE CONDENADOS",0
txt_clear1: db "¡ACTO 1 SUPERADO!",0
txt_clear2: db "¡ACTO 2 SUPERADO!",0
txt_mini1:  db "¡MINIJEFE: CAÑÓN DOBLE!",0
txt_minid1: db "¡CAÑÓN DOBLE DESTRUIDO!",0
txt_mini2:  db "¡MINIJEFE: TORRETA!",0
txt_minid2: db "¡TORRETA DESTRUIDA!",0
txt_act3:   db "ACTO 3: FERIA DE PESADILLAS",0
txt_act4:   db "ACTO 4: EL CIRCO DE LAS ALTURAS",0
txt_act5:   db "ACTO 5: CIRCO DIMENSIONAL",0
txt_clear3: db "¡ACTO 3 SUPERADO!",0
txt_clear4: db "¡ACTO 4 SUPERADO!",0
txt_clear5: db "¡OCTOKING HA CAÍDO!",0
txt_mini3:  db "¡MINIJEFE: MARIONETA GIGANTE!",0
txt_minid3: db "¡LA MARIONETA CAE ROTA!",0
txt_mini4:  db "¡MINIJEFE: LAS DOS CUCHILLAS!",0
txt_minid4: db "¡CUCHILLAS DESTROZADAS!",0
txt_mini5:  db "¡MINIJEFE: MÁSCARA ABISMAL!",0
txt_minid5: db "¡MÁSCARA DESTRUIDA!",0

; lv_select: apunta lv_ptr al acto cur_level
lv_select:
    ld a,(cur_level)
    dec a
    add a,a
    add a,a
    add a,a
    add a,a
    ld l,a
    ld h,0
    ld de,level_tbl
    add hl,de
    ld (lv_ptr),hl
    ret
; lv_get: E = campo -> A ; lv_getw: E = campo -> HL
lv_get:
    push hl
    push de
    ld hl,(lv_ptr)
    ld d,0
    add hl,de
    ld a,(hl)
    pop de
    pop hl
    ret
lv_getw:
    push de
    ld hl,(lv_ptr)
    ld d,0
    add hl,de
    ld a,(hl)
    inc hl
    ld h,(hl)
    ld l,a
    pop de
    ret

st_card_upd:
    call tick_timer
    ld de,250
    or a
    sbc hl,de
    ret c
    ld a,ST_PLAY
    jp set_state

; ---------------- JUEGO
st_play_upd:
    ld a,(nmi_flag)
    or a
    jr z,.np
    xor a
    ld (nmi_flag),a
    ld a,(paused)
    xor 1
    ld (paused),a
    push af
    call nz,snd_silence
    pop af
    push af
    call z,snd_restore
    pop af
    ld hl,txt_pause
    jr nz,.pm
    ld hl,txt_nopause
.pm:
    call show_msg_now
.np:
    ld a,(paused)
    or a
    ret nz
    ld a,(frame_lo)
    ld (spr_rot),a
    ld ix,plr_base
    call player_update
    ld ix,plr2_base
    call player_update
    call camera_update
    call progress_check
    call spawner
    call ents_update
    call pb_update
    call eb_update
    call fx_update
    call boss_update
    call collisions
    call check_all_out
    ld a,(game_state)
    cp ST_PLAY
    ret nz
    call msg_tick
    ld hl,level_frames
    inc (hl)
    ld a,(hl)
    cp 60
    jr nz,play_draw
    ld (hl),0
    ld hl,(level_secs)
    inc hl
    ld (level_secs),hl
play_draw:
    call spr_begin
    ld ix,plr_base
    call player_draw
    ld ix,plr2_base
    call player_draw
    call eb_draw
    call pb_draw
    call boss_draw
    call ents_draw
    call fx_draw
    jp end_sprites

txt_pause:   db "PAUSA",0
txt_nopause: db " ",0

; ---------------- ACTO SUPERADO
st_clear_init:
    call snd_stop
    ld a,MUS_CLEAR
    call snd_play
    xor a
    ld (clear_step),a
    ret

st_clear_upd:
    call tick_timer
    ld ix,plr_base
    call player_celebrate
    ld ix,plr2_base
    call player_celebrate
    call fx_update
    call play_draw
    ld hl,(state_timer)
    ld a,l
    cp 60
    jr nz,.t2
    ld a,h
    or a
    jr nz,.t2
    ld e,10
    call lv_getw
    ld d,8
    call patch_print_c
    ret
.t2:
    ld de,90
    or a
    sbc hl,de
    jr nz,.t3
    ; bonus de 10000 puntos por jugador vivo
    ld ix,plr_base
    call clear_bonus
    ld ix,plr2_base
    call clear_bonus
    ld hl,txt_bonus
    ld d,11
    call patch_print_c
    ret
.t3:
    ld hl,(state_timer)
    ld de,420
    or a
    sbc hl,de
    ret c
    ld ix,plr_base
    call update_hiscore
    ld ix,plr2_base
    call update_hiscore
    ; siguiente acto o final
    ld a,(cur_level)
    cp LAST_LEVEL
    ld a,ST_END
    jp nc,set_state
    ld hl,cur_level
    inc (hl)
    xor a
    ld (checkpoint),a
    call lv_select
    ld a,ST_CARD
    jp set_state

clear_bonus:
    ld a,(ix+P_ON)
    or a
    ret z
    ld a,(ix+P_ST)
    cp 3
    ret z
    ld de,$1000
    jp add_points

txt_bonus: db "BONUS 10000",0

; patch_print: HL = cadena, D = col, E = fila de pantalla (camara fija)
; patch_print_c: HL = cadena, D = fila: centrada sobre las 31 columnas visibles del juego
patch_print_c:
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
    ld a,33
    sub b
    srl a
    ld e,a
    pop hl
patch_print:
.lp:
    ld a,(hl)
    or a
    ret z
    push hl
    ld l,a
    ld h,0
    ld bc,font_map
    add hl,bc
    ld a,(hl)
    ld c,0
    call patch_screen
    pop hl
    inc hl
    inc d
    jr .lp

; ---------------- CONTINUAR
st_cont_init:
    call snd_stop
    call text_screen
    ld hl,cont_lines
    call print_lines
    ld de,$0F0B
    call nt_addr
    call vram_wr
    ld hl,txt_credits
    call print_cont
    ld a,(credits)
    add a,'0'
    call print_char
    ld a,10
    ld (cont_t),a
    ld a,MUS_CONTINUE
    call snd_play
    jp display_on

cont_lines:
    db 8,0,"¿CONTINUAR?",0
    db 18,0,"PULSA 1",0
    db 255
txt_credits: db "CRÉDITOS ",0

st_cont_upd:
    call tick_timer
    ld a,l
    cp 1
    jr z,.show
    ld de,60
    or a
    sbc hl,de
    jr nz,.k
    ld hl,0
    ld (state_timer),hl
    ld hl,cont_t
    dec (hl)
    jr nz,.show
    ld a,ST_OVER
    jp set_state
.show:
    ld de,$0B0F
    call nt_addr
    call vram_wr
    ld a,(cont_t)
    dec a
    add a,'0'
    call print_char
.k:
    ld a,(joy_new)
    ld c,a
    ld a,(joy2_new)
    or c
    bit J_B1,a
    ret z
    ; continuar: todos los jugadores en partida vuelven con 3 vidas y puntuacion a cero
    ld hl,credits
    dec (hl)
    ld ix,plr_base
    call .revive
    ld ix,plr2_base
    call .revive
    ld a,ST_PLAY
    jp set_state
.revive:
    ld a,(ix+P_ON)
    or a
    ret z
    call update_hiscore
    jp player_new

; ---------------- GAME OVER
st_over_init:
    call snd_stop
    call text_screen
    ld hl,over_lines
    call print_lines
    ld ix,plr_base
    ld de,$0C0A
    call print_player_score
    ld a,(nplayers)
    cp 2
    jr nz,.one
    ld ix,plr2_base
    ld de,$0E0A
    call print_player_score
.one:
    ld ix,plr_base
    call update_hiscore
    ld ix,plr2_base
    call update_hiscore
    ld a,MUS_GAMEOVER
    call snd_play
    jp display_on

over_lines:
    db 8,0,"GAME OVER",0
    db 255

; print_player_score: IX = jugador, D = fila, E = columna
print_player_score:
    call nt_addr
    call vram_wr
    ld a,(ix+P_ID)
    or a
    ld hl,txt_p1
    jr z,.a
    ld hl,txt_p2
.a:
    call print_cont
    push ix
    pop hl
    ld de,P_SC
    add hl,de
    jp print_score
txt_p1: db "TONY  ",0
txt_p2: db "ZAK   ",0

st_over_upd:
    call tick_timer
    ld de,360
    or a
    sbc hl,de
    jr nc,.t
    ld hl,(state_timer)
    ld de,120
    or a
    sbc hl,de
    ret c
    ld a,(joy_new)
    and (1<<J_B1)|(1<<J_B2)
    ret z
.t:
    ld a,ST_TITLE
    jp set_state

; ---------------- CONTINUARA (fin del hito A)
st_end_init:
    xor a
    ld (end_step),a
    call snd_stop
    call text_screen
    ld hl,end_lines
    call print_lines
    ld ix,plr_base
    ld de,$0E0A
    call print_player_score
    ld a,(nplayers)
    cp 2
    jr nz,.one
    ld ix,plr2_base
    ld de,$100A
    call print_player_score
.one:
    ld a,MUS_ENDING
    call snd_play
    jp display_on

end_lines:
    db 2,0,"LA CORONA DE OCTOKING",0
    db 3,0,"SE HACE PEDAZOS",0
    db 5,0,"Y EL CIRCO MALDITO SE",0
    db 6,0,"APAGA BOMBILLA A BOMBILLA.",0
    db 8,0,"TONY Y ZAK SALEN A LA",0
    db 9,0,"MAÑANA SIN APLAUSOS.",0
    db 11,0,"FIN",0
    db 20,0,"CIRCUS TONY 2",0
    db 22,0,"© 2026 TONY C. WARE",0
    db 255

st_end_upd:
    call tick_timer
    ld a,(end_step)
    or a
    jr nz,.img
    ; texto del final: a partir de 3 s, 1 o 2 pasa a la ilustracion (sola a los 20 s)
    ld de,1200
    or a
    sbc hl,de
    jr nc,.show
    ld hl,(state_timer)
    ld de,180
    or a
    sbc hl,de
    ret c
    call end_key
    ret z
.show:
    di
    call show_ending
    ei
    ld a,1
    ld (end_step),a
    ld hl,0
    ld (state_timer),hl
    ret
.img:
    ; ilustracion final: 3 s de espera y despues 1 o 2 vuelve al titulo
    ld de,180
    or a
    sbc hl,de
    ret c
    call end_key
    ret z
    ld a,ST_TITLE
    jp set_state

; end_key: NZ si se acaba de pulsar 1 o 2 en cualquiera de los mandos
end_key:
    ld a,(joy_new)
    ld hl,joy2_new
    or (hl)
    and (1<<J_B1)|(1<<J_B2)
    ret

; show_ending: ilustracion final de Tony y Zak (banco ENDING_BANK): 448 patrones, mapa y paleta
show_ending:
    call display_off
    ld a,$06            ; sin columna oculta
    ld b,0
    call vdp_reg
    xor a
    ld b,8
    call vdp_reg
    xor a
    ld b,9
    call vdp_reg
    call hide_sprites
    ld a,ENDING_BANK
    ld ($FFFF),a
    ld hl,ending_tiles
    ld de,0
    ld bc,14336
    call load_vram
    ld hl,ending_map
    ld de,VRAM_NT
    ld bc,1536
    call load_vram
    ld hl,ending_pal
    call pal_bg_to_buf
    call upload_pal
    ld a,(cur_bank)
    ld ($FFFF),a
    jp display_on

; ------------------------------------------------------------------ modulos
    include "lib.asm"
    include "sound.asm"
    include "hud.asm"
    include "level.asm"
    include "player.asm"
    include "bullets.asm"
    include "ents.asm"
    include "ents2.asm"
    include "boss.asm"
    include "boss2.asm"

; ------------------------------------------------------------------ datos fijos
    include "../build/gen/pal.inc"
    include "../build/gen/fontmap.inc"
    include "../build/gen/music.inc"
    include "../build/gen/heroes.inc"
    include "../build/gen/sprdefs.inc"
font_game:
    incbin "../build/gen/font_game.bin"
sprites_bin:
    incbin "../build/gen/sprites.bin"
end_of_fixed:
    assert end_of_fixed < $7FF0

; ------------------------------------------------------------------ cabecera SEGA
    org $7FF0
    db "TMR SEGA",0,0
    dw 0                ; suma de control (la calcula tools/fix_header.py)
    db $26,$20,$10      ; codigo de producto, version 1.0
    db $4C              ; region SMS export, tamano declarado 32 KB

; ------------------------------------------------------------------ banco 2: titulo
    bankorg 2,$8000
    include "../build/gen/title.inc"
title_tiles:
    incbin "../build/gen/title_tiles.bin"
title_map:
    incbin "../build/gen/title_map.bin"
end_bank2:
    assert end_bank2 <= $C000

; ------------------------------------------------------------------ bancos 3-5: heroes
    bankorg 3,$8000
    incbin "../build/gen/heroes0.bin"
    bankorg 4,$8000
    incbin "../build/gen/heroes1.bin"
    bankorg 5,$8000
    incbin "../build/gen/heroes2.bin"

; ------------------------------------------------------------------ bancos 6-7: actos
    bankorg 6,$8000
    incbin "../build/gen/level1.bin"
    bankorg 7,$8000
    incbin "../build/gen/level2.bin"

; ------------------------------------------------------------------ bancos 8-14: banda sonora
    bankorg 8,$8000
    incbin "../music/ntsc/bank_00.bin"
    bankorg 9,$8000
    incbin "../music/ntsc/bank_01.bin"
    bankorg 10,$8000
    incbin "../music/ntsc/bank_02.bin"
    bankorg 11,$8000
    incbin "../music/ntsc/bank_03.bin"
    bankorg 12,$8000
    incbin "../music/ntsc/bank_04.bin"
    bankorg 13,$8000
    incbin "../music/ntsc/bank_05.bin"
    bankorg 14,$8000
    incbin "../music/ntsc/bank_06.bin"

; ------------------------------------------------------------------ bancos 15 y 19: sprites de cada acto
    bankorg 15,$8000
    incbin "../build/gen/sprsets.bin"

; ------------------------------------------------------------------ bancos 16-18: actos 3-5
    bankorg 16,$8000
    incbin "../build/gen/level3.bin"
    bankorg 17,$8000
    incbin "../build/gen/level4.bin"
    bankorg 18,$8000
    incbin "../build/gen/level5.bin"
    bankorg 19,$8000
    incbin "../build/gen/sprsets2.bin"

; ------------------------------------------------------------------ banco 20: ilustracion final
ENDING_BANK equ 20
    bankorg 20,$8000
ending_tiles:
    incbin "../kit/ending/ending_tiles.bin"
ending_map:
    incbin "../kit/ending/ending_map.bin"
ending_pal:
    incbin "../kit/ending/ending_palette.bin"
end_bank20:
    assert end_bank20 <= $C000
