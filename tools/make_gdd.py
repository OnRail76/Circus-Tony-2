#!/usr/bin/env python3
"""make_gdd.py - Biblia de diseño de CIRCUS TONY 2 V1.0 (PDF ilustrado).

Uso: make_gdd.py salida.pdf carpeta_imagenes carpeta_atlas caratula.png
"""
import sys, os
from reportlab.lib.pagesizes import A4
from reportlab.lib.units import mm
from reportlab.lib import colors
from reportlab.lib.styles import ParagraphStyle
from reportlab.lib.enums import TA_CENTER, TA_JUSTIFY
from reportlab.platypus import (BaseDocTemplate, PageTemplate, Frame, Paragraph, Spacer, Image, Table,
                                TableStyle, PageBreak, NextPageTemplate, KeepTogether)

OUT, IMG, ATLAS, COVER = sys.argv[1:5]
W, H = A4
RED = colors.HexColor('#C8102E')
GOLD = colors.HexColor('#F2B705')
NIGHT = colors.HexColor('#1B1446')
PLUM = colors.HexColor('#5B1A6E')
INK = colors.HexColor('#1E1E28')
PAPER = colors.HexColor('#FBF7EE')

ss = {
    'h1': ParagraphStyle('h1', fontName='Helvetica-Bold', fontSize=22, leading=26, textColor=NIGHT, spaceAfter=4),
    'kick': ParagraphStyle('kick', fontName='Helvetica-Bold', fontSize=9, leading=11, textColor=RED, spaceAfter=2),
    'h2': ParagraphStyle('h2', fontName='Helvetica-Bold', fontSize=13, leading=16, textColor=PLUM, spaceBefore=8, spaceAfter=3),
    'p': ParagraphStyle('p', fontName='Helvetica', fontSize=9.5, leading=13.2, textColor=INK, alignment=TA_JUSTIFY, spaceAfter=4),
    'li': ParagraphStyle('li', fontName='Helvetica', fontSize=9.5, leading=13, textColor=INK, leftIndent=10, bulletIndent=0, spaceAfter=1.5),
    'cap': ParagraphStyle('cap', fontName='Helvetica-Oblique', fontSize=8, leading=10, textColor=colors.HexColor('#555566'), alignment=TA_CENTER, spaceAfter=6),
    'cell': ParagraphStyle('cell', fontName='Helvetica', fontSize=8.3, leading=10.4, textColor=INK),
    'cellb': ParagraphStyle('cellb', fontName='Helvetica-Bold', fontSize=8.3, leading=10.4, textColor=colors.white),
    'big': ParagraphStyle('big', fontName='Helvetica-Bold', fontSize=30, leading=34, textColor=RED, alignment=TA_CENTER),
    'mid': ParagraphStyle('mid', fontName='Helvetica-Bold', fontSize=13, leading=17, textColor=NIGHT, alignment=TA_CENTER),
    'mono': ParagraphStyle('mono', fontName='Courier', fontSize=8, leading=10, textColor=INK, leftIndent=6, spaceAfter=4),
}
P = lambda t, s='p': Paragraph(t, ss[s])


def L(items):
    return [Paragraph(t, ss['li'], bulletText='•') for t in items]


def pic(path, width, cap=None, maxh=195 * mm):
    from PIL import Image as PI
    w, h = PI.open(path).size
    hh = width * h / w
    if hh > maxh:
        width, hh = width * maxh / hh, maxh
    out = [Image(path, width=width, height=hh)]
    if cap:
        out.append(P(cap, 'cap'))
    return out


def two(a, b, ca, cb, width=82 * mm):
    t = Table([[pic(a, width, ca), pic(b, width, cb)]], colWidths=[width + 4 * mm] * 2)
    t.setStyle(TableStyle([('VALIGN', (0, 0), (-1, -1), 'TOP'), ('LEFTPADDING', (0, 0), (-1, -1), 0)]))
    return t


def table(rows, widths, head=True):
    data = [[Paragraph(str(c), ss['cellb' if head and i == 0 else 'cell']) for c in r] for i, r in enumerate(rows)]
    t = Table(data, colWidths=widths, repeatRows=1 if head else 0)
    st = [('GRID', (0, 0), (-1, -1), 0.4, colors.HexColor('#C9C2B0')), ('VALIGN', (0, 0), (-1, -1), 'TOP'),
          ('ROWBACKGROUNDS', (0, 1), (-1, -1), [colors.white, colors.HexColor('#F3EEE2')])]
    if head:
        st.append(('BACKGROUND', (0, 0), (-1, 0), NIGHT))
    t.setStyle(TableStyle(st))
    return t


def chapter(num, title, sub):
    return [P('CAPÍTULO %s' % num, 'kick'), P(title, 'h1'), P(sub, 'h2')]


# ------------------------------------------------------------------ páginas
def cover(c, d):
    c.drawImage(COVER, 0, 0, W, H)


def deco(c, d):
    c.setFillColor(PAPER)
    c.rect(0, 0, W, H, stroke=0, fill=1)
    c.setFillColor(NIGHT)
    c.rect(0, H - 14 * mm, W, 14 * mm, stroke=0, fill=1)
    for i in range(0, int(W / mm) + 10, 10):     # toldo de circo
        c.setFillColor(RED if (i // 10) % 2 == 0 else colors.white)
        c.rect(i * mm, H - 17 * mm, 10 * mm, 3 * mm, stroke=0, fill=1)
    c.setFillColor(GOLD)
    c.setFont('Helvetica-Bold', 10)
    c.drawString(15 * mm, H - 9.5 * mm, 'CIRCUS TONY 2  ·  THE CURSED CIRCUS'.replace('·', '-'))
    c.setFillColor(colors.white)
    c.setFont('Helvetica', 8)
    c.drawRightString(W - 15 * mm, H - 9.5 * mm, 'BIBLIA DE DISEÑO Y MEMORIA DEL PROYECTO  /  V1.0')
    c.setFillColor(NIGHT)
    c.rect(0, 0, W, 9 * mm, stroke=0, fill=1)
    c.setFillColor(colors.white)
    c.setFont('Helvetica', 7.5)
    c.drawString(15 * mm, 3.5 * mm, 'SEGA MASTER SYSTEM  /  © 2026 TONY C. WARE')
    c.drawRightString(W - 15 * mm, 3.5 * mm, '%02d' % d.page)


doc = BaseDocTemplate(OUT, pagesize=A4, title='CIRCUS TONY 2 - Biblia de diseño V1.0', author='Tony C. Ware')
fr_cover = Frame(0, 0, W, H, id='c', leftPadding=0, rightPadding=0, topPadding=0, bottomPadding=0)
fr_body = Frame(15 * mm, 14 * mm, W - 30 * mm, H - 36 * mm, id='b')
doc.addPageTemplates([PageTemplate('cover', [fr_cover], onPage=cover),
                      PageTemplate('body', [fr_body], onPage=deco)])
I = lambda n: os.path.join(IMG, n + '.png')
A = lambda n: os.path.join(ATLAS, n + '.png')
s = [NextPageTemplate('body'), PageBreak()]

# ---------------- portadilla e índice
s += [Spacer(1, 18 * mm), P('CIRCUS TONY 2', 'big'), P('THE CURSED CIRCUS', 'mid'), Spacer(1, 4 * mm),
      P('Biblia de diseño, memoria del proyecto e instrucciones del banco de trabajo', 'mid'), Spacer(1, 8 * mm)]
s += pic(I('titulo'), 120 * mm, 'Pantalla de título de la versión 1.0.')
s += [Spacer(1, 4 * mm), table([
    ['Ficha', ''],
    ['Título', 'CIRCUS TONY 2: THE CURSED CIRCUS'],
    ['Versión', '1.0 (cerrada el 11 de diciembre de 2026)'],
    ['Plataforma', 'Sega Master System, modo 4, NTSC 60 Hz; cartucho de 512 KB con mapper Sega'],
    ['Género', 'Run and gun de plataformas con scroll horizontal; 1 o 2 jugadores simultáneos'],
    ['Contenido', 'Cinco actos, cinco minijefes, cinco jefes y final ilustrado; 20-25 minutos por vuelta'],
    ['Autor', '© 2026 TONY C. WARE (diseño, gráficos y banda sonora)'],
], [35 * mm, 135 * mm])]
s += [PageBreak()] + chapter('0', 'Índice', 'Contenido del documento')
s += L(['<b>1. Visión del juego</b>: concepto, pilares y protagonistas.',
        '<b>2. Cómo se juega</b>: controles, armas, objetos y trucos.',
        '<b>3. Bestiario</b>: enemigos, minijefes y jefes.',
        '<b>4-8. Los cinco actos</b>: dirección artística, recorrido, minijefe, jefe y mapa completo.',
        '<b>9. Final</b>: secuencia de cierre y créditos.',
        '<b>10. Arquitectura técnica</b>: ROM, VRAM, RAM, motor, sonido y rendimiento.',
        '<b>11. Banco de trabajo</b>: cómo construir, probar y modificar el juego.',
        '<b>12. Memoria del proyecto</b>: historia de versiones, decisiones y desviaciones del GDD.',
        '<b>13. Atlas gráfico</b>: índice de las láminas incluidas en la carpeta <i>atlas</i>.'])

# ---------------- 1 visión
s += [PageBreak()] + chapter('1', 'Visión del juego', 'El mayor espectáculo del infierno')
s += [P('Un circo maldito. Dos domadores armados. Cinco reyes y criaturas que no deberían existir. Tony y Zak '
        'atraviesan una feria sobrenatural donde las atracciones se han convertido en trampas, y cada acto termina '
        'en un duelo contra una criatura gigantesca. Es un diseño nuevo para Master System, no un port.'),
      P('Pilares', 'h2')]
s += L(['<b>Acción inmediata</b>: correr, saltar y disparar en ocho direcciones, sin menús ni esperas.',
        '<b>Acrobacias que cambian el combate</b>: aros de fuego, vagones en marcha, carruseles, trapecios y plataformas flotantes.',
        '<b>Cooperativo local real</b>: dos jugadores a la vez; quien se queda sin vidas vuelve con un crédito.',
        '<b>Horror circense caricaturesco</b>: maldad, color y humor negro, nunca violencia realista.',
        '<b>Jefes grandes y legibles</b>: dibujados con tiles, con fases, avisos y ventanas de vulnerabilidad claras.'])
s += [P('Protagonistas', 'h2'),
      P('<b>Tony</b> (rojo) y <b>Zak</b> (azul) son sprites de 24x24 con 70 fotogramas cada uno: de pie y corriendo en '
        'ocho direcciones de apuntado, en el aire subiendo y cayendo, cuerpo a tierra (con el cañón largo), heridos, '
        'muertos y colgados del trapecio. En el GDD V0.2 el segundo héroe se llamaba Lola; en la V0.3.1 pasó a ser Zak.')]
s += pic(A('heroes_tony_zak_kit'), 150 * mm, 'Atlas de fotogramas de los dos héroes (paquete gráfico).', maxh=120 * mm)

# ---------------- 2 cómo se juega
s += [PageBreak()] + chapter('2', 'Cómo se juega', 'Controles, armas, objetos y trucos')
s += [table([
    ['Mando', 'Acción'],
    ['Cruceta', 'Mover; arriba y diagonales apuntan en 8 direcciones; abajo en el suelo, cuerpo a tierra'],
    ['Abajo + lado', 'Correr apuntando en diagonal hacia abajo; en el aire, abajo dispara hacia abajo'],
    ['Botón 1', 'Disparo (mantener = continuo)'],
    ['Botón 2', 'Salto (más alto cuanto más se mantiene); abajo + 2 sobre una plataforma: dejarse caer'],
    ['Trapecio', 'Al tocar la barra en el aire te agarras solo; colgado se apunta y dispara; 2 suelta (abajo + 2: caer)'],
    ['PAUSE', 'Pausa'],
    ['Título', 'Izquierda/derecha: 1 o 2 jugadores; 2: dificultad NORMAL / HARDCORE; 1: empezar'],
], [32 * mm, 138 * mm]), P('Armas', 'h2'), table([
    ['Cápsula', 'Arma', 'Comportamiento'],
    ['N', 'Carabina', 'Disparo recto, hasta 3 balas por jugador'],
    ['R', 'Ráfaga', 'Cadencia muy alta, hasta 4 balas'],
    ['S', 'Abanico', '3 balas en abanico; dos ráfagas en pantalla a la vez, 9 fotogramas entre disparos'],
    ['L', 'Láser', 'Daño 3, atraviesa dos enemigos'],
    ['G', 'Lanzagranadas', 'Arma pesada: tiro tenso en 8 direcciones, dos granadas a la vez; estalla al tocar '
                          'enemigo, jefe o escenario con 40 px de radio, daño 4 y borra las balas cercanas'],
], [18 * mm, 28 * mm, 124 * mm]), P('Objetos', 'h2')]
s += L(['Las cápsulas viajan en globos: hay que reventarlos para soltarlas. Al morir se vuelve a N.',
        '<b>B</b> escudo de un impacto (un + en el marcador); <b>1</b> vida extra; <b>medalla</b> 500 puntos.',
        'Vida extra a los 20.000 puntos y cada 40.000 más (máximo 9). Bonus de 10.000 por acto superado.',
        '3 créditos para continuar en NORMAL; ninguno en HARDCORE.'])
s += [P('Trucos (en el título)', 'h2')]
s += L(['<b>ABAJO, ABAJO, 1</b>: modo invencible con selector de acto. Aparece "INVENCIBLE - ACTO n"; '
        'ARRIBA y ABAJO cambian el acto (1-5) y 1 empieza.',
        '<b>ARRIBA x3</b>: selector de acto sin invencibilidad (cada ARRIBA más avanza de acto).'])

# ---------------- 3 bestiario
s += [PageBreak()] + chapter('3', 'Bestiario', 'Enemigos, minijefes y jefes')
s += [table([
    ['Enemigo', 'Actos', 'Comportamiento'],
    ['Duende', '1-5', 'Corre hacia el jugador; sale de generadores por los bordes'],
    ['Duende fusilero', '1, 3', 'Apunta en 10 direcciones con aviso antes de disparar'],
    ['León', '1', 'Carga a ras de suelo; los leones de sombra son de Bafomet'],
    ['Cañón', '1-5', 'Torreta fija que apunta; en los minijefes tiene más vida'],
    ['Aro de fuego', '1', 'Daña el borde; cruzar por el hueco da 500 puntos'],
    ['Payaso', '2, 3, 5', 'Lanza bombas en arco que estallan en suelo y techo'],
    ['Murciélago', '2, 4, 5', 'Vuela en oleadas buscando la altura del jugador'],
    ['Duende zancudo', '2, 4', 'Camina sobre zancos; difícil de saltar'],
    ['Poste de señales', '2', 'Aviso de 60 ticks y viga a media altura: cuerpo a tierra'],
    ['Marioneta', '3', 'Cuelga del techo y se descuelga sobre quien pasa por debajo'],
    ['Octoling', '5', 'Pulpito volador que persigue en horizontal y vertical'],
    ['Rueda de fuego', '5', 'Rueda por el suelo y rebota en las paredes'],
], [36 * mm, 18 * mm, 116 * mm]), P('Minijefes', 'h2'), table([
    ['Acto', 'Minijefe', 'Vida', 'Cómo se vence'],
    ['1', 'Cañón doble', '9 + 9', 'Dos cañones sobre el carromato; la cámara se bloquea'],
    ['2', 'Torreta', '24', 'Un cañón reforzado sobre el ténder'],
    ['3', 'Marioneta gigante', '26', 'Disparar a la cabeza en diagonal; lanza abanicos y suelta marionetas; al caer se borra del escenario'],
    ['4', 'Dos cuchillas', '15 + 15', 'Péndulos que pasan a la altura del pecho: agacharse y disparar'],
    ['5', 'Máscara abismal', '32', 'Ráfagas radiales y abanicos apuntados; se borra al destruirla'],
], [12 * mm, 34 * mm, 16 * mm, 108 * mm])]
s += pic(A('jefes_poses'), 150 * mm, 'Los cinco jefes en sus cuatro poses: reposo, anticipación, ataque y furia.')

ACTS = [
    ('4', 'Acto 1: La gran carpa maldita', 'Gran entrada, pista, jaulas y camerinos',
     'Carmín, crema, ocre y sombras moradas. Público fantasma en las gradas, toldos, postes y el letrero de '
     'bombillas EL CIRCO MALDITO. Scroll horizontal clásico que sigue al jugador.',
     ['<b>A</b> Entrada y graderío: duendes por ambos lados, plataformas, globo con cápsula R.',
      '<b>B</b> La pista: aros de fuego (saltar por encima o por el hueco), leones, cápsula B.',
      '<b>C</b> Las jaulas: fusileros sobre los carromatos, cañones, cápsulas S, L y 1.',
      '<b>D</b> Pista principal: minijefe CAÑÓN DOBLE; cápsulas G y medalla.'],
     'BAFOMET, REY DOMADOR (104 / 151)',
     ['1: latigazo a ras de suelo avisado por el brazo (saltar) y bola de fuego.',
      '2: dos leones de sombra y balas en arco.',
      '3 (menos del 35%): ojos rojos; alterna latigazo bajo y proyectiles altos (agacharse).',
      'El látigo se detiene 40 px antes del borde izquierdo: esa franja es siempre segura.']),
    ('5', 'Acto 2: El tren de los condenados', 'Scroll forzado sobre un tren nocturno',
     'Noche azul, vagones de madera, raíles y ruedas animadas, luces naranjas y un puente de celosía. '
     'La cámara avanza sola a 0,65 px por tick y empuja al jugador que se queda atrás.',
     ['<b>A</b> Dentro de los vagones: asientos y portaequipajes, payasos con bombas, cápsula G.',
      '<b>B</b> Sobre los techos: huecos entre coches, murciélagos y postes de señales.',
      '<b>C</b> Plataformas y vagón jaula: cañones, zancudos y generadores, cápsulas L y B.',
      '<b>D</b> Ténder y locomotora: minijefe TORRETA.'],
     'LOCOMOTORA CARNÍVORA (128 / 186)',
     ['1: humo que anuncia un disparo frontal; el ojo del faro es vulnerable.',
      '2: tres bombas en arco y la mandíbula se abre 60 ticks: solo entonces recibe daño.',
      '3 (menos del 35%): barrido de fuego a ras de suelo y dos proyectiles altos.']),
    ('6', 'Acto 3: La feria de las pesadillas', 'Casetas, carruseles y casa de los espejos',
     'Feria torcida en neón magenta, azul eléctrico y amarillo sobre negro. Ristras de bombillas, '
     'casetas con toldos a rayas, carruseles y espejos con dobles apagados que no colisionan.',
     ['<b>A</b> Casetas: toldos y mostradores como plataformas, payasos y duendes, cápsula S.',
      '<b>B</b> Carruseles sobre fosos: plataformas que suben y bajan en tres alturas; cápsulas R y B.',
      '<b>C</b> Casa de los espejos: marionetas del techo y fusileros en las repisas, cápsula L.',
      '<b>D</b> Sala de la risa: minijefe MARIONETA GIGANTE.'],
     'GRIN, REY PAYASO (139 / 202)',
     ['1: guantes por raíles con 30 ticks de aviso: el bajo se salta, el medio se esquiva agachado.',
      '2: globos bomba que bajan despacio (se pueden reventar) y abanico de balas desde la boca.',
      '3 (menos del 30%): dos guantes rápidos por el mismo raíl desde los dos lados; el otro raíl es seguro.']),
    ('7', 'Acto 4: El circo de las alturas', 'Ascenso por tramos, trapecios y cuchillas',
     'Estructuras de acero, cuerdas, focos y lona de cúpula en azul oscuro, acero y lavanda. '
     'Plataformas de una sola vía sobre el vacío: caer cuesta una vida.',
     ['<b>A</b> Subida por plataformas escalonadas con duendes zancudos.',
      '<b>B</b> Trapecios sobre el vacío: barras que van y vienen, agarre automático; cápsula R.',
      '<b>C</b> Pasarelas sobre el abismo: cañones y murciélagos, cápsula B.',
      '<b>D</b> La cúpula: minijefe DOS CUCHILLAS.'],
     'EL GRAN VERDUGO (162 / 235)',
     ['1: cuchillas que caen donde marca una sombra; el cráneo es vulnerable.',
      '2: barrido de alas a ras de suelo con hueco central y abanicos de balas.',
      '3 (menos del 35%): dos péndulos alternos (agacharse); el tórax solo es vulnerable 50 ticks en cada uno.']),
    ('8', 'Acto 5: El circo dimensional', 'Plataformas flotantes, desfile final y rey del abismo',
     'El circo se abre a una dimensión imposible: púrpura, magenta y verde ácido, remolinos y un portal '
     'de entrada. Islotes flotantes y plataformas que suben y bajan a distinto ritmo.',
     ['<b>A</b> El portal: octolings que persiguen y ruedas de fuego, cápsula S.',
      '<b>B</b> Plataformas flotantes fijas que suben y bajan a distintas alturas y velocidades, con islotes de descanso; cápsula L.',
      '<b>C</b> Último desfile: payasos, duendes, cañones, murciélagos, octolings y ruedas; minijefe MÁSCARA ABISMAL.',
      '<b>D</b> Silencio, WARNING y arena final.'],
     'OCTOKING, REY DEL ABISMO (232 / 255)',
     ['1: tentáculos que salen del suelo tras una señal; los ojos son vulnerables mientras están fuera.',
      '2: ojos activos; disparos curvos y octolings (máximo 2).',
      '3 (menos del 40%): corona agrietada; la boca se abre 55 ticks con ráfaga radial; alterna con tentáculos.']),
]
for i, (num, title, sub, art, route, boss, phases) in enumerate(ACTS, 1):
    s += [PageBreak()] + chapter(num, title, sub)
    s += [P('<b>Dirección artística.</b> ' + art), P('Recorrido', 'h2')] + L(route)
    s += [P('Jefe: ' + boss, 'h2')] + L(phases)
    s += [Spacer(1, 2 * mm), two(I('a%d_1' % i), I('a%d_2' % i), 'Recorrido.', 'Más adelante en el acto.'),
          KeepTogether(pic(I('jefe%d' % i), 100 * mm, 'Combate contra el jefe del acto %d.' % i))]
    s += pic(A('mapa_acto%d' % i), 170 * mm, 'Mapa completo del acto %d (256 columnas en cuatro tiras de 64).' % i)

# ---------------- 9 final
s += [PageBreak()] + chapter('9', 'Final', 'Secuencia de cierre')
s += L(['Al derrotar a Octoking: ¡OCTOKING HA CAÍDO!, bonus y texto de cierre con la música ENDING.',
        'Con 1 o 2 (a partir de 3 s, o sola a los 20 s) pasa a la ilustración de Tony y Zak, con la misma música.',
        'Tras 3 s, 1 o 2 en cualquiera de los mandos vuelve al título.'])
s += pic(A('final_tony_zak'), 150 * mm, 'Ilustración final nativa de Master System (448 patrones, banco 20).')

# ---------------- 10 arquitectura
s += [PageBreak()] + chapter('10', 'Arquitectura técnica', 'Cómo está hecho por dentro')
s += [P('Mapa de la ROM (512 KB, bancos de 16 KB)', 'h2'), table([
    ['Bancos', 'Contenido'],
    ['0-1', 'Código fijo (slots 0 y 1), fuente, sprites comunes, tablas y cabecera TMR SEGA en $7FF0'],
    ['2', 'Pantalla de título (tiles, mapa y paleta)'],
    ['3-5', 'Fotogramas de Tony y Zak (140 fotogramas de 9 tiles)'],
    ['6-7, 16-18', 'Actos 1 a 5: bloques, mapa 256x22, cabecera, apariciones, tiles, animaciones y jefe'],
    ['8-14', 'Banda sonora CT2-PSG v1 (NTSC)'],
    ['15, 19', 'Juegos de sprites de cada acto (se cargan en el tile 81 al empezar)'],
    ['20', 'Ilustración final'],
], [28 * mm, 142 * mm]), P('VRAM', 'h2'), table([
    ['Zona', 'Uso'],
    ['Tiles 0-175', 'Escenario del acto; en la arena, los jefes se cargan encima a 4 tiles por VBlank'],
    ['Tiles 176-255', 'Fuente y marcador'],
    ['Tiles 256-273', 'Fotograma actual de cada héroe (9 + 9), subido solo cuando cambia'],
    ['Tiles 274-447', 'Sprites comunes (balas, explosiones, cápsulas) y juego del acto'],
    ['$3800 / $3F00', 'Nametable 32x28 y tabla de sprites'],
], [32 * mm, 138 * mm]), P('Motor', 'h2')]
s += L(['<b>Bucle</b>: lógica a 60 Hz; en VBlank siempre SAT, paleta, scroll, columna nueva y tiles animados; después '
        'un fotograma de héroe o la carga del jefe o los parches de la nametable o el marcador.',
        '<b>Entidades</b>: 12 ranuras de 20 bytes y 27 tipos; cajas de impacto calculadas una vez por fotograma en una lista compacta.',
        '<b>Balas</b>: 6 por jugador y 10 enemigas; colisiones de cada jugador en fotogramas alternos a dos jugadores.',
        '<b>Jefes</b>: genéricos, con definición por acto (vida, umbrales, punto débil, cuerpo, límite de los jugadores). '
        'Dibujados en el tilemap con la paleta de sprites; cambian de pose por parches o fila a fila; lo que queda '
        'detrás se repone desde el mapa de la arena. En su ventana de vulnerabilidad todo el cuerpo recibe daño.',
        '<b>Plataformas móviles y trapecios</b>: entidades con las que el jugador colisiona por arriba y que le arrastran.',
        '<b>Sonido</b>: reproductor propio del formato CT2-PSG v1 con sombra por canal; los efectos ocupan el canal de '
        'tono 2 o el de ruido y la música se restaura al terminar.',
        '<b>Textos</b>: centrados al píxel; las líneas de longitud impar se componen con letras desplazadas 4 px.'])
s += [P('Rendimiento medido', 'h2')]
s += L(['Un jugador: 0 fotogramas perdidos en los actos 2, 3 y 5 y contra Octoking.',
        'Dos jugadores: 0,6% de fotogramas perdidos en el acto 2 y 0,2% en el acto 4.',
        'Ninguna escritura en VRAM fuera de tiempo en todas las pruebas.'])

# ---------------- 11 banco de trabajo
s += [PageBreak()] + chapter('11', 'Banco de trabajo', 'Construir, probar y modificar')
s += [P('Construir', 'h2'), P('Requisitos: Python 3 con Pillow (y reportlab para este documento). Desde la carpeta del proyecto:'),
      P('sh build.sh', 'mono'),
      P('Genera build/ct2.sms (512 KB, suma de control válida). Los pasos: make_assets.py (héroes, sprites, fuente y '
        'actos), make_title.py, make_sound.py, el ensamblador z80asm.py y fix_header.py.'),
      P('Estructura', 'h2'), table([
          ['Carpeta / archivo', 'Contenido'],
          ['src/', 'main, lib, sound, hud, level, player, bullets, ents, ents2, boss, boss2 (Z80)'],
          ['tools/stage1-5.py', 'Dibujo, recorrido y enemigos de cada acto; stagekit.py con utilidades'],
          ['tools/levelkit.py', 'Formato del banco de fase (mapa, bloques, apariciones, jefe, animaciones)'],
          ['tools/make_gdd.py', 'Genera este documento'],
          ['kit/', 'Paquete gráfico V0.2, GDD original, ilustración final'],
          ['music/', 'Banda sonora CT2-PSG (bancos NTSC y PAL)'],
          ['emu/', 'Emulador de pruebas en C'],
          ['atlas/', 'Láminas gráficas del juego terminado'],
      ], [42 * mm, 128 * mm]), P('Probar', 'h2'),
      P('gcc -O2 -o emu/smsemu emu/sms.c emu/z80.c', 'mono'),
      P('emu/smsemu rom.sms --frames N --input guion.txt --shot a,b [--poke f:dir:val]', 'mono'),
      P('Guion: "desde hasta botones" con U D L R 1 2 P (mando 1) y u d l r x y (mando 2). Informa de CPU, '
        'escrituras VRAM fuera de tiempo y líneas con más de 8 sprites. tools/playtest.py lanza partidas guionizadas y '
        'monta capturas. Variables: PROFILE (perfil por símbolos con tools/profile.py), FRAMELOG (CPU por fotograma), '
        'RWATCH y VWATCH (vigilar escrituras en RAM o VRAM).'),
      P('Modificar un acto', 'h2')]
s += L(['Cambiar enemigos o plataformas: editar la función enemies() del stageN.py correspondiente (columna, tipo, y, parámetro).',
        'Plataformas del acto 5: plat(columna, altura, fase, velocidad 0-2, recorrido 0=32 / 1=16 / 2=8 px).',
        'Vida y umbrales de los jefes: tablas boss_* en boss.asm y boss2.asm.',
        'Armas: tablas weap_max, weap_cool y gren_v en player.asm; daño en bul_dmg (bullets.asm).',
        'Límite de 176 tiles de escenario por acto y 111 tiles de sprites propios por acto: los scripts avisan si se pasa.'])

# ---------------- 12 memoria
s += [PageBreak()] + chapter('12', 'Memoria del proyecto', 'Historia de versiones y decisiones')
s += [table([
    ['Versión', 'Cambios'],
    ['V0.1', 'Acto 1 completo con Bafomet, 1 o 2 jugadores, a partir del kit V0.2 y el motor de HK98'],
    ['', 'Integración de la banda sonora CT2-PSG; el título suena directo, sin jingle'],
    ['V0.2', 'Optimización: con dos jugadores se pasa del 38% de fotogramas perdidos a un 3%'],
    ['V0.3', 'Acto 2 con scroll forzado, minijefe torreta y la locomotora'],
    ['V0.3.1', 'El segundo héroe pasa de llamarse Lola a Zak'],
    ['V0.4', 'Actos 3, 4 y 5, sus minijefes y jefes, final y ROM de 512 KB'],
    ['V0.5', 'Cañón largo cuerpo a tierra; abanico más potente; jefes con todo el cuerpo vulnerable y un 45% más de '
             'vida; franja segura en los barridos; fusileros del acto 3; agarre automático de trapecios; marcador y '
             'textos centrados al píxel; objetos del punto de control'],
    ['V0.5.1', 'Ilustración final de Tony y Zak tras el texto de cierre'],
    ['V0.5.2', 'Acto 5: fuera los portales; plataformas flotantes que suben y bajan'],
    ['V0.5.3', 'Lanzagranadas rehecho como arma pesada; truco con selector de acto'],
    ['V1.0', 'Versión cerrada: fuentes, banco de trabajo, atlas y esta biblia de diseño'],
], [20 * mm, 150 * mm]), P('Desviaciones respecto al GDD V0.2', 'h2')]
s += L(['Acto 4: el GDD pide scroll vertical en los trapecios; el motor solo desplaza en horizontal, así que el '
        'ascenso se hace por tramos escalonados. Tampoco hay redes de seguridad.',
        'Acto 5: las plataformas que aparecían tras portales se sustituyeron por plataformas flotantes móviles por jugabilidad.',
        'Grin: "alterna lados de arena" se interpreta como guantes desde los dos lados; Grin no se desplaza.',
        'Segundo héroe: Zak en lugar de Lola.'])
s += [P('Límites conocidos', 'h2')]
s += L(['Solo NTSC (60 Hz); los bancos PAL de la música están incluidos para una versión PAL.',
        'Con dos jugadores y muchos enemigos a la misma altura hay algo de parpadeo de sprites.',
        'Los jefes de los actos 3-5 cambian de pose redibujándose fila a fila (8-10 fotogramas).',
        'La dificultad se ha ajustado con las pruebas de Tony; no se ha probado en consola real.'])

# ---------------- 13 atlas
s += [PageBreak()] + chapter('13', 'Atlas gráfico', 'Láminas incluidas en la carpeta atlas')
s += [table([
    ['Archivo', 'Contenido'],
    ['caratula.png', 'Carátula del cartucho'],
    ['titulo.png', 'Pantalla de título'],
    ['heroes_tony_zak_kit.png', 'Fotogramas de Tony y Zak'],
    ['sprites_comunes.png', 'Balas, explosiones, cápsulas y globo (siempre en VRAM)'],
    ['sprites_acto1-5.png', 'Juego de sprites de cada acto, en el orden de VRAM'],
    ['jefes_poses.png', 'Los cinco jefes en sus cuatro poses'],
    ['mapa_acto1-5.png', 'Mapa completo de cada acto'],
    ['final_tony_zak.png', 'Ilustración final'],
], [50 * mm, 120 * mm])]
s += [two(A('sprites_comunes'), A('sprites_acto1'), 'Sprites comunes.', 'Sprites del acto 1.'),
      two(A('sprites_acto2'), A('sprites_acto3'), 'Sprites del acto 2.', 'Sprites del acto 3.'),
      two(A('sprites_acto4'), A('sprites_acto5'), 'Sprites del acto 4.', 'Sprites del acto 5.')]
doc.build(s)
print('GDD:', OUT)
