; ram.inc - mapa de RAM de CIRCUS TONY 2 (C000-DFFF). Pila en DFF0 hacia abajo.

; ---- puertos y VRAM
VDP_DATA    equ $BE
VDP_CTRL    equ $BF
PSG_PORT    equ $7F
JOY_PORT    equ $DC
JOY_PORT2   equ $DD
VRAM_NT     equ $3800
VRAM_SAT    equ $3F00
VRAM_SPR    equ $2000

; ---- bits del mando (iguales para los dos jugadores)
J_UP        equ 0
J_DOWN      equ 1
J_LEFT      equ 2
J_RIGHT     equ 3
J_B1        equ 4
J_B2        equ 5

; ---- estados del juego
ST_TITLE    equ 0
ST_CARD     equ 1
ST_PLAY     equ 2
ST_OVER     equ 3
ST_CLEAR    equ 4
ST_END      equ 5
ST_CONT     equ 6

; ---- sistema
vbl_flag        equ $C000
frame_lo        equ $C001
frame_hi        equ $C002
joy             equ $C003   ; mando 1
joy_prev        equ $C004
joy_new         equ $C005
game_state      equ $C006
nmi_flag        equ $C007
paused          equ $C008
rnd_seed        equ $C009   ; 2
state_timer     equ $C00B   ; 2
font_ofs        equ $C00D   ; 2
text_attr       equ $C00F
spr_n           equ $C010
spr_rot         equ $C011
scroll_x        equ $C012
pal_dirty       equ $C013
vbl_mode        equ $C014   ; 0 = solo sprites y paleta, 1 = juego completo
cheat           equ $C015
difficulty      equ $C016   ; 0 normal, 1 hardcore
cheat_step      equ $C017
hiscore         equ $C018   ; 3 BCD (puntos/10)
joy2            equ $C01B   ; mando 2
joy2_prev       equ $C01C
joy2_new        equ $C01D
spr_tile_tmp    equ $C01E
nplayers        equ $C01F   ; 1 o 2

sat_y           equ $C020   ; 64
sat_xn          equ $C060   ; 128
pal_buf         equ $C0E0   ; 32

; ---- cola de VBlank
col_pending     equ $C100   ; 0 = nada; si no, columna de nametable + 1
col_buf         equ $C101   ; 22 tiles (lo)
col_attr        equ $C117   ; 22 atributos (hi)
patch_n         equ $C12D
patch_q         equ $C12E   ; 24 entradas x 4 bytes (direccion VRAM 2, tile, atributo) -> hasta $C18E
hero_up         equ $C190   ; 2 bytes por jugador: 0 = nada / fotograma pendiente+1 (P1), (P2)
hero_turn       equ $C192
hud_dirty       equ $C193   ; bits: 0 marcador P1, 1 marcador P2, 2 mensaje/barra
msg_ptr         equ $C194   ; 2
msg_timer       equ $C196   ; 2
boss_bar_dirty  equ $C198
vbl_busy        equ $C199

; ---- partida
credits         equ $C1A0
cur_level       equ $C1A1
cur_bank        equ $C1A2
checkpoint      equ $C1A3   ; columna de camara del ultimo punto de control
camx            equ $C1A4   ; 2
last_lcol       equ $C1A6
cam_lock        equ $C1A7   ; 1 = minijefe vivo: la camara no avanza
arena_lock      equ $C1A8
spawn_ptr       equ $C1A9   ; 2
level_frames    equ $C1AB
level_secs      equ $C1AC   ; 2
clear_step      equ $C1AE
stage_sel       equ $C1AF
up_count        equ $C1B0
menu_sel        equ $C1B1   ; 0 = 1 jugador, 1 = 2 jugadores
warn_t          equ $C1B2
mini_left       equ $C1B3
gen_t           equ $C1B4
final_step      equ $C1B5
quake_t         equ $C1B6
cam_target      equ $C1B7   ; 2
sat_g3          equ $C1B9   ; primer sprite del grupo que rota
sat_tmp         equ $C1BA   ; 3

; ---- jugadores: 2 x 48 bytes
plr_base        equ $C200
PL_SZ           equ 48
P_ON    equ 0
P_ST    equ 1       ; 0 activo, 1 muriendo, 2 esperando, 3 fuera
P_XF    equ 2
P_XL    equ 3
P_XH    equ 4
P_YF    equ 5
P_Y     equ 6       ; y de los pies (pantalla)
P_VYL   equ 7
P_VYH   equ 8
P_GROUND equ 9
P_FACE  equ 10      ; 0 derecha, 1 izquierda
P_AIM   equ 11      ; 0 E 1 NE 2 N 3 NO 4 O 5 SO 6 S 7 SE
P_PRONE equ 12
P_MOVING equ 13
P_ANIM  equ 14
P_FRAME equ 15
P_FUP   equ 16
P_WEAP  equ 17      ; 0 N 1 R 2 S 3 L 4 G
P_COOL  equ 18
P_INV   equ 19
P_SHIELD equ 20
P_LIVES equ 21
P_SC    equ 22      ; 3 BCD (puntos/10), byte alto primero
P_TIMER equ 25
P_JOY   equ 26
P_JNEW  equ 27
P_FIRET equ 28
P_EXTRA equ 29      ; vidas extra ya concedidas
P_ID    equ 30
P_SLOT  equ 31      ; primer tile de sprite de su fotograma
P_DEFL  equ 32
P_DEFH  equ 33
P_COYOTE equ 34
P_DROP  equ 35      ; tiempo dejandose caer por una plataforma
P_SX    equ 36      ; x de pantalla (8 bits) para colisiones
P_FRL   equ 37      ; puntero a la tabla de fotogramas (tony/zak)
P_FRH   equ 38
P_JHELD equ 39
P_BLINK equ 40

plr2_base       equ plr_base+PL_SZ

; ---- balas del jugador: 8 x 12 (0-3 jugador 1, 4-7 jugador 2)
pb_base         equ $C260
PB_N            equ 12      ; 6 por jugador
PB_SZ           equ 13
B_T     equ 0       ; 0 libre, 1 N, 2 R, 3 S, 4 L, 5 G
B_XF    equ 1
B_XL    equ 2
B_XH    equ 3
B_YF    equ 4
B_Y     equ 5
B_VX    equ 6
B_VY    equ 7
B_LIFE  equ 8
B_DIR   equ 9
B_HITS  equ 10
B_OWN   equ 11
B_SX    equ 12      ; x de pantalla tras moverse (balas del jugador)

; ---- balas enemigas: 10 x 8
eb_base         equ $C5A0
EB_N            equ 10
EB_SZ           equ 9
EB_SX   equ 8
; B_T (1 recta, 2 con gravedad), B_XF, B_XL, B_XH, B_YF, B_Y, B_VX, B_VY

; ---- entidades: 12 x 20
ent_base        equ $C310
ENT_N           equ 12
ENT_SZ          equ 20
E_T     equ 0
E_ST    equ 1
E_XF    equ 2
E_XL    equ 3
E_XH    equ 4
E_YF    equ 5
E_Y     equ 6
E_VX    equ 7
E_VY    equ 8
E_HP    equ 9
E_TM    equ 10
E_AN    equ 11
E_DIR   equ 12
E_A     equ 13
E_B     equ 14
E_SX    equ 15
E_VIS   equ 16
E_FL    equ 17
E_TGT   equ 18
E_C     equ 19

; ---- efectos (explosiones): 8 x 4
fx_base         equ $C400
FX_N            equ 8
FX_SZ           equ 4
; 0 tiempo (0 libre), 1 xl, 2 xh, 3 y

; ---- jefe
boss_state      equ $C420   ; 0 nada, 1 entrada, 2 combate, 3 muerte, 4 hecho
boss_timer      equ $C421   ; 2
boss_hp         equ $C423
boss_hp_max     equ $C424
boss_pose       equ $C425   ; pose actual en el tilemap (0 reposo 1 aviso 2 ataque 3 furia)
boss_want       equ $C426
boss_flash      equ $C427
boss_act        equ $C428   ; 1..3
atk_state       equ $C429
atk_t           equ $C42A   ; 2
atk_n           equ $C42C
whip_len        equ $C42D
whip_y          equ $C42E
whip_hot        equ $C42F
boss_cycle      equ $C430
boss_tgt        equ $C431
boss_patch_i    equ $C432
boss_rows_dirty equ $C433

; ---- sonido (ver sound.asm)
mus_on          equ $C480
mus_wait        equ $C481
mus_bank        equ $C482
mus_ptr         equ $C483   ; 2
mus_start       equ $C485   ; 2
mus_loop        equ $C487
mus_lch         equ $C488   ; ultimo registro fijado: canal*2 + (1 si volumen)
mus_sh          equ $C489   ; sombra de la musica: 4 canales x (tono bajo, tono alto, volumen)
snd_song        equ $C4A0
snd_playing     equ $C4A1
sfx_ptr         equ $C4B2
sfx_ch          equ $C4B4
sfx_dur         equ $C4B5
sfx_per         equ $C4B6
sfx_delta       equ $C4B8
sfx_vol         equ $C4B9
sfx_active      equ $C4BA
snd_mute2       equ $C4BB
snd_mute3       equ $C4BC

; ---- temporales
tmp1            equ $C4C0
tmp2            equ $C4C1
tmp3            equ $C4C2
tmp16           equ $C4C3   ; 2
tmp16b          equ $C4C5   ; 2
dd_x            equ $C4C7   ; 2  x de pantalla del ancla (draw_def)
dd_y            equ $C4C9
dd_ofs          equ $C4CA   ; desplazamiento de tile (heroes)
hb_x            equ $C4CB   ; caja de impacto: x, ancho, y, alto (pantalla)
hb_w            equ $C4CC
hb_y            equ $C4CD
hb_h            equ $C4CE
last_blk        equ $C4CF
probe_x         equ $C4D0   ; 2
txt_buf         equ $C4E0   ; 32
msg_buf         equ $C500   ; 32
bonus           equ $C520   ; 3 BCD
p_score_tmp     equ $C523
kill_owner      equ $C524
dmg_amount      equ $C525
ent_cur         equ $C526   ; 2 (puntero IX guardado)
best_d          equ $C528
spawn_y         equ $C529
cont_t          equ $C52A
spr_yp          equ $C52B   ; 2
spr_xp          equ $C52D   ; 2
dd_xh           equ $C52F
ebox            equ $C540   ; cajas de impacto: hasta 12 x 7 (indice, flags, izq 16, ancho, arriba, alto)
ebox_n          equ $C59C
ebox_p          equ $C59D   ; 2
ent_idx         equ $C59F

; ---- acto actual (V0.3)
lv_ptr          equ $C600   ; 2  fila de level_tbl
scroll_spd      equ $C602   ; camara forzada (1/256 px por tick), 0 = sigue al jugador
cam_frac        equ $C603
anim_n          equ $C604
anim_cnt        equ $C605   ; 10 contadores
anim_frm        equ $C60F   ; 10 fotogramas actuales
anim_turn       equ $C619
; ---- jefe generico
boss_def        equ $C620   ; 2
boss_c0         equ $C622   ; columna de pantalla de la esquina
boss_r0         equ $C623   ; fila de pantalla
boss_w          equ $C624
boss_h          equ $C625
boss_n          equ $C626   ; celdas
boss_fx         equ $C627   ; punto debil (pantalla): x, ancho, y, alto
boss_fw         equ $C628
boss_fy         equ $C629
boss_fh         equ $C62A
boss_bx         equ $C62B   ; cuerpo que detiene balas
boss_bw         equ $C62C
boss_by         equ $C62D
boss_bh         equ $C62E
boss_xlim       equ $C62F   ; x maxima de los jugadores en la arena
sweep_c0        equ $C630   ; columna de pantalla donde nace el barrido
gap_lo          equ $C631   ; hueco del barrido (columnas de pantalla; 0 = sin hueco)
gap_hi          equ $C632
boss_vuln       equ $C633   ; 1 = punto debil activo
boss_load_n     equ $C634   ; tiles del jefe pendientes de subir
boss_load_src   equ $C635   ; 2
boss_load_dst   equ $C637   ; 2 (direccion VRAM)
boss_row_pose   equ $C639   ; pose que se esta dibujando por filas ($FF = borrar)
boss_rows       equ $C63A   ; filas ya dibujadas
sweep_row_scr   equ $C63B
smoke_t         equ $C63C
; ---- actos 3-5 (V0.4)
act_defs        equ $C640   ; 2  tabla de definiciones de sprites del acto
erase_n         equ $C642   ; 1 = borrando el dibujo de un minijefe
erase_c         equ $C643
erase_r         equ $C644
pl_newy         equ $C645
pd_def          equ $C646   ; 2  cadena de pendulos
pd_bx           equ $C648   ; 2
pd_px           equ $C64A   ; 2
pd_by           equ $C64C
pd_py           equ $C64D
pd_k            equ $C64E
pd_y            equ $C64F
b2_mode         equ $C650   ; ataque en curso de los jefes 3-5
b2_cnt          equ $C651
b2_side         equ $C652
b2_rail         equ $C653
b2_win          equ $C654   ; ventana de vulnerabilidad
b2_t            equ $C655
P_PLAT  equ 41      ; plataforma movil bajo los pies (indice + 1)
P_HANG  equ 42      ; trapecio agarrado (indice + 1)
P_HCOOL equ 43      ; espera para volver a agarrarse
px_next         equ $C656   ; 2  siguiente tile libre para el texto centrado al pixel
px_str          equ $C658   ; 2
px_cnt          equ $C65A
px_prev         equ $C65B
end_step        equ $C65C   ; 0 texto del final, 1 ilustracion
