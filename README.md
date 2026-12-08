# Ruta Salvaje 3D

Videojuego de plataformas en 3D desarrollado en Processing 4 (modo Java, renderizador P3D) como proyecto académico de Graficación del Tecnológico Nacional de México, Campus Chilpancingo.

## Inspiración y apoyo durante el desarrollo

Como referencia general de género y mecánicas se tomó **Banana Kong**, un endless runner con carrera, saltos, obstáculos y recolección de bananas ([página oficial de FDG Entertainment](https://www.fdg-entertainment.com/games/banana-kong/) y [ficha de Google Play](https://play.google.com/store/apps/details/Banana_Kong?id=com.fdgentertainment.bananakong&hl=en_SG)). Ruta Salvaje 3D reinterpreta esa idea como un proyecto académico independiente en 3D, con pista, mundos, ajustes y objetivo propios; no es un producto oficial ni está afiliado con FDG Entertainment o Gamaga.

El proyecto fue realizado por Jairo Cornelio Maldonado Fuentes con apoyo puntual de Manus, asistente de IA, para consultas de programación, depuración, documentación y preparación de la distribución. El alcance, las decisiones y la revisión final corresponden al estudiante.

## Documentación

El [Manual de usuario y documentación técnica en PDF](Manual_Ruta_Salvaje_3D.pdf) está en la carpeta principal del proyecto para encontrarlo al extraer el ZIP. También se incluye la versión editable en [DOCX](documentacion/Documentacion_Ruta_Salvaje_3D.docx).

Descarga directa del PDF: [Manual_Ruta_Salvaje_3D.pdf](https://github.com/Jairomfa/ruta-salvaje-3d/releases/latest/download/Manual_Ruta_Salvaje_3D.pdf).

## ¿Qué hace el juego?

El jugador guía a un mono explorador por un puente de madera suspendido entre tres mundos: Selva Esmeralda, Río Perdido y Ruinas Doradas. El objetivo es recorrer cada nivel, esquivar obstáculos, recoger bananas automáticamente al pasar cerca y conservar las vidas. Las runas se pueden recoger como objetos extra, pero basta llegar al portal para continuar al siguiente mundo.

La pista combina tramos planos, subidas y bajadas. El personaje gira hacia el sentido de su movimiento y cambia de orientación al moverse entre carriles. El menú permite elegir entre tres apariencias —Cacao, Solar y Violeta—. En Ajustes se pueden cambiar, entre otros valores, el ancho de la pista, la longitud de las tablas, el tamaño de los elementos, el zoom, la dificultad y el volumen. Las preferencias se guardan localmente.

## Jugar en Windows 11

Descarga directa: [RutaSalvaje3D_Windows.zip](https://github.com/Jairomfa/ruta-salvaje-3d/releases/latest/download/RutaSalvaje3D_Windows.zip). También puedes escanear el código QR que acompaña a la documentación.

![Código QR para descargar la versión de Windows](documentacion/QR_RutaSalvaje3D.png)

1. Descarga `RutaSalvaje3D_Windows.zip` desde la sección **Releases** del repositorio.
2. Extrae el ZIP completo en una carpeta. No ejecutes el `.exe` dentro del archivo comprimido.
3. Abre `RutaSalvaje3D.exe`. El paquete incluye el runtime de Java y las carpetas requeridas; no necesitas instalar Java ni Processing.
4. Pulsa **Esc** para cerrar el juego.

Conserva juntas las carpetas `data`, `lib` y `java` con el `.exe`. Si Windows muestra un aviso de SmartScreen, ten en cuenta que esta distribución no está firmada digitalmente; ejecuta el archivo solo si confías en la fuente desde la que lo descargaste.

## Controles

- **Enter** o clic en **Jugar**: iniciar desde el menú.
- Clic en **Cacao**, **Solar** o **Violeta**: elegir la apariencia del mono.
- **A / D**: retroceder / avanzar.
- **← / →**: cambiar de carril; el mono acompaña el movimiento con una rotación.
- **Espacio** o **W**: saltar.
- **+ / =** y **- / _**: acercar / alejar la cámara.
- **R**: reiniciar la partida.
- En **Ajustes**, arrastra los deslizadores; **Volver** regresa al menú.

## Ejecutar desde el código fuente

1. Instala Processing **4.5.8** y selecciona el modo **Java**.
2. Abre la carpeta `Plataformas3D` y carga `Plataformas3D.pde`.
3. Pulsa **Run (▶)**. La aplicación solicita pantalla completa desde el código.

No agregues una función `settings()` ni una llamada `size()`: el sketch ya configura `fullScreen(P3D)` al iniciar. Mantén la carpeta `data` junto al sketch; contiene los fondos y efectos de sonido. No se requieren bibliotecas externas.

## Volver a generar el ejecutable de Windows

Desde Processing 4.5.8, abre el sketch y elige **File → Export Application**. Selecciona la plataforma **Windows 64-bit** y activa la opción para incluir Java. Conserva juntos el `.exe` y las carpetas que genera Processing (`data`, `lib` y `java`). Para una distribución nueva, comprime la carpeta exportada completa en un ZIP.

En Processing 4.4.3 y posterior, la CLI oficial usa `processing cli` (antes se llamaba `processing-java`). En una terminal con Processing instalado también se puede ejecutar:

```text
processing cli --sketch=<carpeta-del-sketch> --output=<carpeta-de-salida> --variant=windows-amd64 --export
```

En este proyecto el export de Windows requiere un runtime **Windows x64**. No distribuyas el runtime Linux que pueda aparecer al exportar desde Linux; utiliza Processing en Windows o sustituye el runtime por uno compatible con Windows x64 antes de empaquetar.

## Estructura

```text
Plataformas3D/
├── Manual_Ruta_Salvaje_3D.pdf  # manual visible al extraer el ZIP
├── Plataformas3D.pde          # código del juego
├── data/                      # fondos, sonidos y preferencias locales
├── documentacion/             # informe académico DOCX y PDF
├── LEEME.txt                  # guía breve en español
└── README.md                  # esta guía
```

`data/ajustes.json` se crea en ejecución para guardar preferencias y no debe compartirse como configuración personal. Si se elimina, el juego vuelve a sus valores predeterminados.

## Datos académicos

**Estudiante:** Jairo Cornelio Maldonado Fuentes  
**Carrera:** Ingeniería en Sistemas Computacionales (ISC)  
**Asignatura:** Graficación  
**Institución:** Tecnológico Nacional de México, Campus Chilpancingo

La documentación identifica el contexto académico del proyecto; el uso de emblemas institucionales no implica aval del videojuego por parte de la institución.

## Validación y alcance

El sketch se compiló con Processing 4.5.8 y se ejecutó en Linux ARM64 dentro de una pantalla virtual de 1920 × 1080. También se comprobó el avance del mono, la recolección automática de bananas y la orientación hacia delante. El ejecutable de Windows se generó para `windows-amd64` y contiene un runtime Java Windows x64. No se realizó una prueba física del paquete en Windows 11; conviene verificarlo en el equipo de destino. El audio tampoco se pudo validar en el entorno virtual por falta de salida de sonido compatible.
