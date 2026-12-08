from pathlib import Path
from docx import Document
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.section import WD_SECTION
from docx.oxml import OxmlElement
from docx.oxml.ns import qn

ROOT = Path('/home/ubuntu/Plataformas3D/documentacion')
DOCX = ROOT / 'Manual_Tecnico_Ruta_Salvaje_3D.docx'
REPO = 'https://github.com/Jairomfa/ruta-salvaje-3d'
GREEN = RGBColor(33, 75, 58)

doc = Document()
sec = doc.sections[0]
sec.top_margin = Inches(.72); sec.bottom_margin = Inches(.72)
sec.left_margin = Inches(.85); sec.right_margin = Inches(.85)

# Tipografía del documento: Arial 12 para texto normal y código conservado en monoespaciada.
normal = doc.styles['Normal']
normal.font.name = 'Arial'; normal.font.size = Pt(12); normal.font.color.rgb = RGBColor(25,25,25)
normal._element.rPr.rFonts.set(qn('w:eastAsia'), 'Arial')
normal.paragraph_format.space_after = Pt(7)
normal.paragraph_format.line_spacing = 1.12
for name, size in [('Heading 1',18),('Heading 2',14),('Heading 3',12)]:
    st=doc.styles[name]; st.font.name='Arial'; st.font.size=Pt(size); st.font.bold=True; st.font.color.rgb=GREEN
    st._element.rPr.rFonts.set(qn('w:eastAsia'),'Arial')
    st.paragraph_format.keep_with_next=True; st.paragraph_format.space_before=Pt(12); st.paragraph_format.space_after=Pt(5)

def set_run_font(run, name='Arial', size=12, bold=None, color=None):
    run.font.name=name; run._element.get_or_add_rPr().rFonts.set(qn('w:eastAsia'),name); run.font.size=Pt(size)
    if bold is not None: run.bold=bold
    if color: run.font.color.rgb=color

def para(text='', boldlead=None, align=None, after=None):
    p=doc.add_paragraph()
    if align is not None: p.alignment=align
    if boldlead and text.startswith(boldlead):
        r=p.add_run(boldlead); set_run_font(r,bold=True)
        r=p.add_run(text[len(boldlead):]); set_run_font(r)
    else:
        r=p.add_run(text); set_run_font(r)
    if after is not None: p.paragraph_format.space_after=Pt(after)
    return p

def heading(text, level=2):
    p=doc.add_paragraph(style=f'Heading {level}')
    r=p.add_run(text); set_run_font(r,size={1:18,2:14,3:12}[level],bold=True,color=GREEN)
    return p

def code(text):
    p=doc.add_paragraph()
    p.paragraph_format.left_indent=Inches(.18); p.paragraph_format.right_indent=Inches(.12)
    p.paragraph_format.space_before=Pt(3); p.paragraph_format.space_after=Pt(8)
    p.paragraph_format.keep_together=True
    for i,line in enumerate(text.strip('\n').splitlines()):
        if i: p.add_run().add_break()
        r=p.add_run(line); set_run_font(r,'Courier New',9)
        r.font.color.rgb=RGBColor(40,40,40)
    return p

def bullet(text):
    p=doc.add_paragraph(style='List Bullet'); p.paragraph_format.space_after=Pt(3)
    r=p.add_run(text); set_run_font(r)
    return p

def picture(filename, caption, width=5.8):
    p=doc.add_paragraph(); p.alignment=WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_after=Pt(2); p.paragraph_format.keep_together=True
    p.add_run().add_picture(str(ROOT/'recursos'/'juego'/filename),width=Inches(width))
    c=doc.add_paragraph(); c.alignment=WD_ALIGN_PARAGRAPH.CENTER; c.paragraph_format.space_after=Pt(8); c.paragraph_format.keep_together=True
    r=c.add_run(caption); set_run_font(r,size=10)

# Portada sencilla, sin recuadros ni pie de página.
p=doc.add_paragraph(); p.alignment=WD_ALIGN_PARAGRAPH.CENTER; p.paragraph_format.space_after=Pt(8)
p.add_run().add_picture(str(ROOT/'recursos'/'tecnm_emblema.png'),width=Inches(.8))
for text,size,bold,color in [
 ('TECNOLÓGICO NACIONAL DE MÉXICO',12,True,RGBColor(35,70,96)),
 ('CAMPUS CHILPANCINGO',11,False,RGBColor(25,25,25)),
 ('PROYECTO DE GRAFICACIÓN',12,False,RGBColor(25,25,25)),
 ('RUTA SALVAJE 3D',23,True,GREEN),
 ('Manual técnico',12,False,RGBColor(25,25,25))]:
    p=doc.add_paragraph(); p.alignment=WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_before=Pt(8 if text=='PROYECTO DE GRAFICACIÓN' else 2); p.paragraph_format.space_after=Pt(4)
    r=p.add_run(text); set_run_font(r,size=size,bold=bold,color=color)
for label,val in [('Estudiante','Jairo Cornelio Maldonado Fuentes'),('Carrera','Ingeniería en Sistemas Computacionales (ISC)'),('Asignatura','Graficación'),('Lugar y fecha','Chilpancingo de los Bravo, Guerrero · diciembre de 2026')]:
    p=doc.add_paragraph(); p.alignment=WD_ALIGN_PARAGRAPH.CENTER; p.paragraph_format.space_before=Pt(9); p.paragraph_format.space_after=Pt(2)
    r=p.add_run(label+': '); set_run_font(r,bold=True); r=p.add_run(val); set_run_font(r)
p=doc.add_paragraph(); p.alignment=WD_ALIGN_PARAGRAPH.CENTER; p.paragraph_format.space_before=Pt(13); p.paragraph_format.space_after=Pt(0)
p.add_run().add_picture(str(ROOT/'QR_RutaSalvaje3D.png'),width=Inches(1.55))
para('Escanea para abrir el proyecto en GitHub',align=WD_ALIGN_PARAGRAPH.CENTER,after=2)
p=para(REPO,align=WD_ALIGN_PARAGRAPH.CENTER,after=0)
for r in p.runs: set_run_font(r,size=9,color=RGBColor(22,76,136))

# Página 2
p=doc.add_page_break()
p=doc.add_paragraph(); p.alignment=WD_ALIGN_PARAGRAPH.CENTER
r=p.add_run('RUTA SALVAJE 3D · MANUAL TÉCNICO'); set_run_font(r,size=17,bold=True,color=GREEN)
heading('1. Presentación')
para('Ruta Salvaje 3D es un juego de plataformas hecho principalmente en Processing. El jugador controla a un mono explorador que recorre un camino de madera en la selva. Durante el recorrido debe esquivar obstáculos y saltar. También puede recoger bananas y runas, que son objetos extra del recorrido.')
para('El juego tiene tres niveles. Cada uno cambia el fondo, el ambiente y algunos obstáculos. Se puede elegir entre tres colores para el mono y ajustar varias opciones desde el menú. La idea del juego toma como inspiración general los juegos de aventura y carrera, entre ellos Banana Kong, pero Ruta Salvaje 3D es un proyecto independiente y no tiene afiliación oficial con Banana Kong.')
heading('2. Cómo se juega')
para('Al abrir el programa aparece el menú. Se puede escoger el color del mono y abrir el engrane para modificar los ajustes. Para comenzar, se presiona Enter o se hace clic en la opción para jugar. En el recorrido hay bananas, peligros, una bola que puede rodar hacia el jugador, una reliquia y un portal.')
for t in ['La tecla D hace avanzar al personaje y A lo mueve hacia atrás.','Las flechas mueven al mono hacia los lados de la ruta.','Espacio o W hacen que salte cuando está en el suelo.','Las teclas + y - acercan o alejan la cámara.','Las bananas se recogen automáticamente cuando el personaje pasa suficientemente cerca.','Si el mono choca con un peligro, pierde una vida y retrocede un poco. Hay tres vidas al inicio.']: bullet(t)
para('Para pasar al siguiente nivel basta con llegar al portal. Las bananas y las runas se pueden recoger durante el camino, pero no son necesarias para avanzar. El objetivo final es superar los tres niveles.')
heading('3. Qué muestra la pantalla')
para('Durante la partida, la cámara acompaña al mono y deja ver el camino que tiene por delante. En la interfaz se muestran el nivel, las bananas y las vidas. El fondo cambia según el nivel. La ruta se arma con secciones de tablas, por lo que puede tener partes planas y subidas o bajadas.')

# Página 3
p=doc.add_page_break()
heading('4. Cómo está organizado el código')
para('El archivo principal del juego es Plataformas3D.pde. Processing ejecuta instrucciones para preparar la ventana y luego repite el dibujo mientras el juego está abierto. Las imágenes, los sonidos y otros archivos que necesita el programa están en la carpeta data.')
heading('4.1 Inicio del programa',3)
para('En setup() se prepara el espacio 3D, se pone el juego a pantalla completa, se cargan las imágenes y los sonidos, se leen los ajustes guardados y se deja la partida lista para comenzar.')
code('''void setup() {
  fullScreen(P3D);
  smooth(4);
  surface.setTitle("Ruta Salvaje 3D");
  frameRate(60);
  fondosNivel[0] = cargarFondo("fondo_selva.jpg");
  fondosNivel[1] = cargarFondo("fondo_rio.jpg");
  fondosNivel[2] = cargarFondo("fondo_ruinas.jpg");
  cargarAjustes();
  reiniciarPartida();
}''')
para('fullScreen(P3D) abre la ventana usando el modo 3D de Processing. cargarFondo() selecciona las imágenes de los niveles. cargarAjustes() recupera cambios previos y reiniciarPartida() coloca al personaje al inicio con sus vidas y contadores listos.')
heading('4.2 Dibujo de cada cuadro',3)
para('La función draw() se ejecuta repetidamente. En cada vuelta actualiza el movimiento, coloca la cámara y dibuja el paisaje, el camino, los objetos y el personaje. Al final se dibuja encima la interfaz, como los indicadores y los menús.')
code('''void draw() {
  if (estado == JUGANDO) actualizarJuego();
  // Se prepara la cámara y la iluminación del nivel.
  dibujarVegetacion();
  dibujarPuente();
  dibujarColeccionables();
  dibujarPeligros();
  dibujarBolaRodante();
  dibujarPortal();
  dibujarMono();
  dibujarHUD();
}''')
para('El código completo también elige el fondo del nivel, comprueba que el nivel sea válido y dibuja la reliquia. Las funciones separadas ayudan a encontrar cada parte del juego.')

# Página 4
p=doc.add_page_break()
heading('4.3 Construcción de la ruta en 3D',3)
para('Para dibujar las tablas se calculan su posición, su largo y la inclinación que corresponde al tramo. translate() mueve el punto donde se dibuja y rotateZ() inclina la pieza. box() crea la forma rectangular de la tabla.')
code('''float centerX = (x + endX) / 2;
float slope = (roadY(endX) - roadY(x)) / length;
float rotation = atan(slope);
translate(centerX, roadY(centerX) - 0.14, 0);
rotateZ(rotation);
box(length, 0.28, ROAD_WIDTH);''')
para('La misma idea de ubicar y girar formas se usa para otros elementos. Las esferas, cajas y conos sirven para construir partes del mono, rocas, plantas y obstáculos. scale() cambia el tamaño de una figura y rotateY() la gira alrededor del eje vertical.')
heading('5. Movimiento, salto y choques')
para('El juego guarda la posición del mono y la modifica mientras se mantienen presionadas las teclas. El salto empieza únicamente cuando el personaje está en el suelo. La velocidad vertical cambia durante el salto hasta que vuelve a tocar una plataforma.')
code('''if (avanzar) jugadorX += rapidez;
if (retroceder) jugadorX -= rapidez;
if (pedirSalto && enSuelo) {
  velocidadY = -15.4;
  enSuelo = false;
}''')
para('La función que revisa colisiones compara la posición del mono con la de los obstáculos y la bola. Si detecta un golpe, llama a la rutina que descuenta una vida. La cámara se mueve poco a poco para que el recorrido no cambie de manera brusca.')
p=doc.add_page_break()
heading('6. Los tres niveles')
para('En el orden del programa se usan los fondos de selva, río y ruinas. También cambian la iluminación y los peligros que aparecen. Las imágenes de abajo son los fondos que vienen incluidos en la carpeta data del proyecto.')
picture('fondo_selva.jpg','Fondo del primer nivel: selva.',width=4.25)
picture('fondo_rio.jpg','Fondo del segundo nivel: río y vegetación.',width=4.25)
picture('fondo_ruinas.jpg','Fondo del tercer nivel: ruinas.',width=4.25)

# Página 5
p=doc.add_page_break()
heading('7. Ajustes y archivos del proyecto')
para('Desde el engrane del menú se pueden modificar el largo de las plataformas, el ancho del puente, el tamaño del mono y de los obstáculos, la cámara, los colores, la dificultad y el volumen. Hay tres estilos de color para el personaje: Cacao, Solar y Violeta.')
para('Los ajustes se guardan en data/ajustes.json en la computadora donde se juega. Así, la siguiente partida conserva las opciones elegidas. Los sonidos y los fondos están en la carpeta data; el archivo Plataformas3D.pde contiene el código principal.')
heading('8. GitHub y archivos para descargar')
para('El repositorio del proyecto está en GitHub:')
p=para(REPO,after=7)
for r in p.runs: set_run_font(r,color=RGBColor(22,76,136))
para('Ahí se puede consultar el código y los archivos del proyecto. En la sección Releases se encuentra el paquete para Windows cuando está publicado. El manual se entrega junto con los archivos del proyecto. El código QR de la portada abre este repositorio.')
heading('9. Créditos y alcance')
para('El proyecto fue desarrollado por Jairo Cornelio Maldonado Fuentes. Manus prestó apoyo puntual para resolver dudas, corregir problemas y preparar esta documentación; no fue el autor único. La inspiración en Banana Kong es solo una referencia general; este trabajo no está afiliado ni patrocinado por sus creadores.')
para('Este manual explica el sketch de Processing y los recursos que forman parte de ese proyecto.')
heading('Referencias')
para('Processing Foundation. Documentación de Processing: https://processing.org/reference/')
para('Repositorio Ruta Salvaje 3D, código fuente y archivos: '+REPO)
para('Banana Kong, referencia de inspiración general: https://www.fdg-entertainment.com/banana-kong/')

doc.save(DOCX)
print(DOCX)
