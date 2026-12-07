import javax.sound.sampled.*;
import java.io.File;
import processing.data.JSONObject;

// RUTA SALVAJE 3D — aventura original de plataformas en la jungla.
// Menú: Enter / botón JUGAR. A/D: avanzar. Flechas: cambiar de carril. Espacio/W: saltar.

final int MENU = 0, JUGANDO = 1, ENTRE_NIVELES = 2, VICTORIA = 3, DERROTA = 4, AJUSTES = 5;
final int META_X = 3600;
final int BANANAS_POR_NIVEL = 12;
final int NUM_PELIGROS = 8;
final float PASO_PLATAFORMA = 128;

int estado = MENU;
int nivel = 1;
int vidas = 3;
int bananasNivel = 0;
int bananasTotales = 0;
int reliquiasTotales = 0;
int tiempoTransicion = 0;
int invulnerableHasta = 0;
boolean reliquiaNivel = false;
boolean[] bananasRecogidas = new boolean[BANANAS_POR_NIVEL];

float jugadorX = 100;
float jugadorZ = 0;
float rotacionMono = 0;
float saltoY = 0;
float velocidadY = 0;
float camaraY = 260;
float distanciaCamara = 930;
float bolaX = -10000;
float bolaZ = 0;
float giroBola = 0;
float siguienteBola = 360;
boolean enSuelo = true;
boolean avanzar = false;
boolean retroceder = false;
boolean carrilIzq = false;
boolean carrilDer = false;
boolean pedirSalto = false;

// Ajustes del jugador. Los cambios visuales y las colisiones usan estos mismos valores.
float largoPlataforma = 170;
float anchoPuente = 210;
float escalaJugador = 1.0;
float escalaObstaculo = 1.0;
float radioBola = 43;
float tonoPuente = 34;
float tonoPelaje = 26;
float tonoRopa = 142;
int estiloMono = 0;
float dificultad = 1.0;
float volumenSonido = 0.72;

float[] puntosRutaX = {0, 350, 700, 930, 1220, 1550, 1850, 2100, 2390, 2700, 3000, 3300, 3600};
float[] alturasNivel1 = {420, 420, 310, 310, 410, 410, 300, 300, 390, 390, 270, 270, 380};
float[] alturasNivel2 = {420, 420, 350, 350, 270, 270, 390, 390, 300, 300, 420, 420, 300};
float[] alturasNivel3 = {420, 420, 300, 300, 390, 390, 270, 270, 400, 400, 250, 250, 350};

Clip sonidoBanana, sonidoSalto, sonidoGolpe, sonidoNivel, sonidoFin, sonidoReliquia;
PFont letra;
PImage[] fondosNivel = new PImage[3];
int sliderActivo = -1;

void setup() {
  fullScreen(P3D);
  smooth(4);
  surface.setTitle("Ruta Salvaje 3D");
  sphereDetail(16);
  letra = createFont("SansSerif.bold", 24, true);
  textFont(letra);
  frameRate(60);

  fondosNivel[0] = cargarFondo("fondo_selva.jpg");
  fondosNivel[1] = cargarFondo("fondo_rio.jpg");
  fondosNivel[2] = cargarFondo("fondo_ruinas.jpg");
  cargarSonido("coin.wav", 0);
  cargarSonido("jump.wav", 1);
  cargarSonido("hit.wav", 2);
  cargarSonido("level.wav", 3);
  cargarSonido("finish.wav", 4);
  cargarSonido("crystal.wav", 5);
  cargarAjustes();
  reiniciarPartida();
}

void draw() {
  if (estado == JUGANDO) actualizarJuego();
  if (estado == ENTRE_NIVELES && millis() >= tiempoTransicion) iniciarSiguienteNivel();

  int nivelFondo = constrain(nivel, 1, 3)-1;
  if (fondosNivel[nivelFondo] != null) background(fondosNivel[nivelFondo]);
  else background(color(22, 55, 43));

  camaraY = lerp(camaraY, pisoEn(jugadorX)-115, 0.075);
  camera(jugadorX+145, camaraY-145, distanciaCamara,
         jugadorX+390, camaraY+65, 0, 0, 1, 0);
  perspective(PI/3.25, (float)width/height, 10, 9000);
  lucesJungla();

  dibujarVegetacion();
  dibujarPuente();
  dibujarColeccionables();
  dibujarReliquia();
  dibujarPeligros();
  dibujarBolaRodante();
  dibujarPortal();
  dibujarMono();

  hint(DISABLE_DEPTH_TEST);
  camera();
  dibujarHUD();
  if (estado == MENU) dibujarMenu();
  else if (estado == AJUSTES) dibujarAjustes();
  else if (estado == ENTRE_NIVELES) dibujarTransicion();
  else if (estado == VICTORIA) dibujarFinal(true);
  else if (estado == DERROTA) dibujarFinal(false);
  hint(ENABLE_DEPTH_TEST);
}

float escalaUI() {
  return constrain(min(width/1600.0, height/900.0), 0.68, 1.2);
}

PImage cargarFondo(String nombre) {
  PImage original = loadImage(nombre);
  if (original == null) {
    println("No se pudo cargar el fondo: " + nombre);
    return null;
  }
  float aspectoPantalla = (float)width/height;
  float aspectoImagen = (float)original.width/original.height;
  PImage recorte;
  if (aspectoImagen > aspectoPantalla) {
    int ancho = max(1, round(original.height*aspectoPantalla));
    recorte = original.get((original.width-ancho)/2, 0, ancho, original.height);
  } else {
    int alto = max(1, round(original.width/aspectoPantalla));
    recorte = original.get(0, (original.height-alto)/2, original.width, alto);
  }
  recorte.resize(width, height);
  return recorte;
}

void lucesJungla() {
  ambientLight(118, 126, 112);
  if (nivel == 1) directionalLight(255, 239, 188, -0.35, 0.7, -1);
  else if (nivel == 2) directionalLight(156, 231, 224, -0.2, 0.65, -1);
  else directionalLight(255, 206, 126, -0.28, 0.7, -1);
  pointLight(255, 208, 112, jugadorX, pisoEn(jugadorX)-180, 260);
}

int tono(float h, float s, float b) {
  colorMode(HSB, 360, 100, 100);
  int c = color(h, s, b);
  colorMode(RGB, 255);
  return c;
}

float alturaPuntoRuta(int i) {
  if (nivel == 1) return alturasNivel1[i];
  if (nivel == 2) return alturasNivel2[i];
  return alturasNivel3[i];
}

float pisoEn(float x) {
  if (x <= puntosRutaX[0]) return alturaPuntoRuta(0);
  for (int i=0; i<puntosRutaX.length-1; i++) {
    if (x <= puntosRutaX[i+1]) {
      float ancho = puntosRutaX[i+1]-puntosRutaX[i];
      float t = constrain((x-puntosRutaX[i])/ancho, 0, 1);
      float suave = t*t*(3-2*t);
      return lerp(alturaPuntoRuta(i), alturaPuntoRuta(i+1), suave);
    }
  }
  return alturaPuntoRuta(puntosRutaX.length-1);
}

float pendienteEn(float x) {
  if (x <= puntosRutaX[0] || x >= puntosRutaX[puntosRutaX.length-1]) return 0;
  for (int i=0; i<puntosRutaX.length-1; i++) {
    if (x <= puntosRutaX[i+1]) {
      float ancho = puntosRutaX[i+1]-puntosRutaX[i];
      float t = constrain((x-puntosRutaX[i])/ancho, 0, 1);
      return (alturaPuntoRuta(i+1)-alturaPuntoRuta(i))*6*t*(1-t)/ancho;
    }
  }
  return 0;
}

boolean tienePlataforma(float x) {
  float centro = round(x/PASO_PLATAFORMA)*PASO_PLATAFORMA;
  float apoyoJugador = 9*escalaJugador;
  return abs(x-centro) <= largoPlataforma*0.5+apoyoJugador;
}

void dibujarPuente() {
  int tablas = tono((tonoPuente+(nivel-1)*7)%360, 71, 79);
  int canto = tono((tonoPuente+2)%360, 75, 57);
  int viga = tono((tonoPuente+4)%360, 62, 39);
  float medioAncho = anchoPuente*0.5;

  // Vigas inferiores continuas que siguen los descansos y las rampas.
  for (int lado=-1; lado<=1; lado+=2) {
    float z = lado*(medioAncho-16);
    for (int i=-1; i<37; i++) {
      float x1 = i*100;
      float x2 = x1+100;
      dibujarViga(x1, pisoEn(x1)+31, x2, pisoEn(x2)+31, z, 22, 20, viga);
    }
  }

  // Tablas independientes: su largo y separación participan en el apoyo del personaje.
  for (float x=-PASO_PLATAFORMA; x<=META_X+PASO_PLATAFORMA; x+=PASO_PLATAFORMA) {
    float y = pisoEn(x);
    float giro = atan(pendienteEn(x));
    int tonoTabla = (round(x/PASO_PLATAFORMA)%3==0) ? lerpColor(tablas, color(255, 236, 170), 0.12) : tablas;
    fill(canto);
    pushMatrix(); translate(x, y+12, 0); rotateZ(giro); box(largoPlataforma+8, 24, anchoPuente); popMatrix();
    fill(tonoTabla);
    pushMatrix(); translate(x, y+3, 0); rotateZ(giro); box(largoPlataforma, 10, anchoPuente-8); popMatrix();
    fill(85, 52, 31);
    for (int lado=-1; lado<=1; lado+=2) {
      pushMatrix(); translate(x-largoPlataforma*0.34, y-2, lado*(medioAncho-20)); sphere(3.5); popMatrix();
      pushMatrix(); translate(x+largoPlataforma*0.34, y-2, lado*(medioAncho-20)); sphere(3.5); popMatrix();
    }
  }

  // Barandales bajos y postes anclados a las tablas exteriores.
  int baranda = tono((tonoPuente+5)%360, 65, 48);
  for (int lado=-1; lado<=1; lado+=2) {
    float z = lado*(medioAncho-7);
    for (int i=0; i<=18; i++) {
      float x = 75+i*195;
      float y = pisoEn(x);
      float giro = atan(pendienteEn(x));
      fill(baranda);
      pushMatrix(); translate(x, y-31, z); rotateZ(giro); box(13, 66, 13); popMatrix();
    }
    for (int i=-1; i<37; i++) {
      float x1 = i*100;
      float x2 = x1+100;
      dibujarViga(x1, pisoEn(x1)-64, x2, pisoEn(x2)-64, z, 13, 13, baranda);
    }
  }
  dibujarSoportesPuente(viga);
}

void dibujarSoportesPuente(int maderaOscura) {
  int roca = nivel == 2 ? color(76, 117, 109) : color(92, 93, 70);
  float base = 570;
  for (int i=0; i<7; i++) {
    float x = 220+i*520;
    float arriba = pisoEn(x)+22;
    fill(roca);
    pushMatrix(); translate(x, base+28, 0); box(230, 58, anchoPuente+30); popMatrix();
    for (int lado=-1; lado<=1; lado+=2) {
      float z = lado*(anchoPuente*0.34);
      dibujarViga(x-82, base, x-18, pisoEn(x-18)+24, z, 22, 22, maderaOscura);
      dibujarViga(x+18, pisoEn(x+18)+24, x+82, base, z, 22, 22, maderaOscura);
      dibujarViga(x-82, base, x+82, base, z, 16, 22, maderaOscura);
    }
    fill(maderaOscura); pushMatrix(); translate(x, arriba+8, 0); box(50, 18, anchoPuente-12); popMatrix();
  }
}

void dibujarViga(float x1, float y1, float x2, float y2, float z, float grosor, float profundidad, int tonoMadera) {
  float dx = x2-x1;
  float dy = y2-y1;
  float largo = sqrt(dx*dx+dy*dy);
  pushMatrix();
  translate((x1+x2)*0.5, (y1+y2)*0.5, z);
  rotateZ(atan2(dy, dx));
  fill(tonoMadera);
  box(largo, grosor, profundidad);
  popMatrix();
}

void dibujarVegetacion() {
  int hojas = nivel == 3 ? color(56, 121, 64) : color(31, 111, 61);
  int hojaClara = nivel == 2 ? color(69, 172, 133) : color(92, 164, 70);
  int tronco = color(97, 60, 39);
  int desde = floor((jugadorX-750)/480)*480;
  for (int i=0; i<8; i++) {
    float x = desde+i*480;
    float suelo = pisoEn(constrain(x, 0, META_X));
    for (int lado=-1; lado<=1; lado+=2) {
      float z = lado*(anchoPuente*0.5+210+(i%2)*40);
      pushMatrix(); translate(x, suelo+5, z);
      fill(tronco); pushMatrix(); translate(0, -115, 0); box(27, 230, 27); popMatrix();
      fill(hojas); pushMatrix(); translate(-12, -220, 0); scale(1.25, 0.8, 0.8); sphere(67); popMatrix();
      fill(hojaClara); pushMatrix(); translate(29, -205, 8); scale(0.8, 0.62, 0.72); sphere(56); popMatrix();
      fill(hojas); pushMatrix(); translate(-34, -185, -11); scale(0.78, 0.6, 0.75); sphere(52); popMatrix();
      popMatrix();
    }
  }
  // Hojas de primer plano dan escala y enmarcan la ruta sin tapar el camino.
  for (int lado=-1; lado<=1; lado+=2) {
    float z = lado*(anchoPuente*0.5+95);
    for (int i=0; i<5; i++) {
      float x = jugadorX-300+i*170;
      pushMatrix(); translate(x, pisoEn(constrain(x,0,META_X))+30, z);
      rotateY(lado*0.3); rotateZ(-0.38+(i%2)*0.7);
      fill(i%2==0 ? hojas : hojaClara); scale(1.55, 0.22, 0.65); sphere(40);
      popMatrix();
    }
  }
}

float posicionBanana(int i) {
  return 180+i*280;
}

float profundidadBanana(int i) {
  return ((i%3)-1)*anchoPuente*0.27;
}

void dibujarColeccionables() {
  for (int i=0; i<BANANAS_POR_NIVEL; i++) {
    if (bananasRecogidas[i]) continue;
    float x = posicionBanana(i);
    float z = profundidadBanana(i);
    float y = pisoEn(x)-84-10*sin(frameCount*0.055+i);
    pushMatrix(); translate(x, y, z); rotateY(frameCount*0.035+i*0.7); rotateZ(-0.25);
    dibujarBanana(1.0);
    popMatrix();
  }
}

void dibujarBanana(float escala) {
  for (int i=0; i<=8; i++) {
    float t = i/8.0;
    float x = -22+44*t;
    float y = -8+26*4*t*(1-t);
    float angulo = atan2(26*4*(1-2*t), 44);
    pushMatrix(); translate(x*escala, y*escala, 0); rotateZ(angulo);
    fill(i%2==0 ? color(255, 206, 43) : color(255, 220, 73));
    scale(3.2*escala, 5.8*escala, 4.2*escala); sphere(1);
    popMatrix();
  }
  fill(99, 61, 34);
  pushMatrix(); translate(-22*escala, -7*escala, 0); sphere(3.4*escala); popMatrix();
  pushMatrix(); translate(22*escala, -7*escala, 0); sphere(3.4*escala); popMatrix();
}

float posicionReliquia() {
  return META_X-250;
}

void dibujarReliquia() {
  if (reliquiaNivel) return;
  float x = posicionReliquia();
  float y = pisoEn(x)-94+7*sin(frameCount*0.06);
  pushMatrix(); translate(x, y, 0); rotateY(frameCount*0.025); rotateZ(PI/4);
  noStroke(); fill(255, 194, 55, 55); sphere(33);
  fill(nivel == 2 ? color(84, 222, 202) : color(255, 205, 73));
  box(24, 33, 24);
  fill(255, 249, 201); box(8, 24, 8);
  popMatrix();
}

float posicionPeligro(int i) {
  return 360+i*420+(nivel-1)*32;
}

float profundidadPeligro(int i) {
  return ((i%3)-1)*anchoPuente*0.27;
}

float altoPeligro() {
  // Abarca también las puntas visibles del tronco, la maleza y las rocas.
  return 82*escalaObstaculo;
}

void dibujarPeligros() {
  for (int i=0; i<NUM_PELIGROS; i++) {
    float x = posicionPeligro(i);
    float suelo = pisoEn(x);
    float z = profundidadPeligro(i);
    pushMatrix(); translate(x, suelo, z); rotateZ(atan(pendienteEn(x)));
    if (nivel == 1) dibujarTroncoEspinoso();
    else if (nivel == 2) dibujarMalezaPeligrosa();
    else dibujarPiedrasPuntiagudas();
    popMatrix();
  }
}

void dibujarTroncoEspinoso() {
  float s = escalaObstaculo;
  fill(104, 63, 38); pushMatrix(); translate(0, -24*s, 0); box(48*s, 48*s, 48*s); popMatrix();
  fill(75, 44, 31);
  pushMatrix(); translate(0, -50*s, 0); rotateZ(PI/4); box(12*s, 63*s, 12*s); popMatrix();
  fill(218, 164, 100); sphereDetail(8); sphere(4*s);
}

void dibujarMalezaPeligrosa() {
  float s = escalaObstaculo;
  for (int i=0; i<5; i++) {
    float x = (i-2)*13*s;
    float y = -22*s-(i%2)*10*s;
    fill(i%2==0 ? color(37, 132, 63) : color(66, 162, 69));
    pushMatrix(); translate(x,y,((i%3)-1)*10*s); scale(0.72,1.0,0.75); sphere(24*s); popMatrix();
  }
  fill(231, 235, 174);
  for (int i=-1; i<=1; i++) {
    pushMatrix(); translate(i*18*s,-48*s,18*s); dibujarCono(7*s,19*s); popMatrix();
  }
}

void dibujarPiedrasPuntiagudas() {
  float s = escalaObstaculo;
  fill(93, 117, 78); pushMatrix(); translate(0,-23*s,0); scale(1.15,0.75,1.0); sphere(28*s); popMatrix();
  fill(105, 142, 92);
  for (int i=-1; i<=1; i++) {
    pushMatrix(); translate(i*18*s,-48*s,10*s); dibujarCono(10*s,28*s); popMatrix();
  }
}

void dibujarBolaRodante() {
  if (bolaX < -9000) return;
  float suelo = pisoEn(bolaX);
  pushMatrix(); translate(bolaX, suelo-radioBola, bolaZ); rotateZ(giroBola); rotateY(giroBola*0.34);
  noStroke(); fill(nivel==3 ? color(101,89,61) : color(115,71,43)); sphereDetail(18); sphere(radioBola);
  fill(65,43,32); stroke(196,139,71); strokeWeight(5);
  ellipse(0,0,radioBola*1.62,radioBola*1.62);
  for (int i=0; i<8; i++) {
    float a=TWO_PI*i/8.0;
    line(0,0,cos(a)*radioBola*0.78,sin(a)*radioBola*0.78);
  }
  noStroke(); fill(226,179,93); sphere(radioBola*0.16);
  popMatrix();
}

void dibujarPortal() {
  float x = META_X-36;
  float suelo = pisoEn(x);
  pushMatrix(); translate(x, suelo-89, 0);
  noStroke(); fill(86, 84, 61);
  pushMatrix(); translate(-57,9,0); box(20,112,54); popMatrix();
  pushMatrix(); translate(57,9,0); box(20,112,54); popMatrix();
  pushMatrix(); translate(0,-53,0); box(134,20,54); popMatrix();
  noFill(); strokeWeight(13);
  stroke(reliquiaNivel ? color(111,237,191,230) : color(112,100,66));
  ellipse(0,-53,100,156);
  strokeWeight(4); stroke(reliquiaNivel ? color(230,255,197) : color(175,139,77));
  ellipse(0,-53,80,138);
  noStroke();
  if (reliquiaNivel) { fill(87,221,163,95); ellipse(0,-53,72,128); }
  else { fill(44,45,34,218); ellipse(0,-53,72,128); }
  popMatrix();
}

void actualizarJuego() {
  float rapidez = 5.3;
  float xAnterior = jugadorX;
  if (avanzar) jugadorX += rapidez;
  if (retroceder) jugadorX -= rapidez;
  jugadorX = constrain(jugadorX, 25, META_X);
  float xFinalMovimiento = jugadorX;
  jugadorZ += (carrilDer ? 4.6 : 0) - (carrilIzq ? 4.6 : 0);
  jugadorZ = constrain(jugadorZ, -anchoPuente*0.5+18*escalaJugador, anchoPuente*0.5-18*escalaJugador);
  float movimientoX = (avanzar ? rapidez : 0) - (retroceder ? rapidez : 0);
  float movimientoZ = (carrilDer ? 4.6 : 0) - (carrilIzq ? 4.6 : 0);
  float giroDeseado = (abs(movimientoX) < 0.001 && abs(movimientoZ) < 0.001)
    ? HALF_PI : atan2(movimientoX, movimientoZ);
  float diferenciaGiro = atan2(sin(giroDeseado-rotacionMono), cos(giroDeseado-rotacionMono));
  rotacionMono += diferenciaGiro*0.16;

  if (pedirSalto && enSuelo) {
    velocidadY = -15.4;
    enSuelo = false;
    tocar(sonidoSalto);
  }
  pedirSalto = false;

  if (enSuelo && !tienePlataforma(jugadorX)) {
    enSuelo = false;
    velocidadY = 0.4;
  }
  if (!enSuelo) {
    velocidadY += 0.53*dificultad;
    saltoY += velocidadY;
    if (saltoY >= 0 && tienePlataforma(jugadorX)) {
      saltoY = 0; velocidadY = 0; enSuelo = true;
    } else if (saltoY > 245) {
      recibirGolpe();
      if (estado != JUGANDO) return;
    }
  }

  actualizarBola();
  revisarColisiones();
  if (estado != JUGANDO) return;
  revisarBananas(xAnterior, xFinalMovimiento);
  revisarReliquia();
  if (jugadorX >= META_X-36) {
    if (!reliquiaNivel) jugadorX = META_X-36;
    else completarNivel();
  }
}

void actualizarBola() {
  if (bolaX < -9000) {
    if (jugadorX >= siguienteBola && jugadorX < META_X-500) {
      bolaX = min(META_X-170, jugadorX+780);
      int carril = (round(jugadorX/780.0)%3)-1;
      bolaZ = carril*anchoPuente*0.26;
      siguienteBola = jugadorX+1200;
    }
  } else {
    float rapidez = (7.2+nivel*0.75)*dificultad;
    bolaX -= rapidez;
    giroBola -= rapidez/max(24,radioBola);
    if (bolaX < jugadorX-150) bolaX = -10000;
  }
}

void revisarColisiones() {
  if (millis() < invulnerableHasta) return;
  float baseJugador = pisoEn(jugadorX)+saltoY;
  float topeJugador = baseJugador-116*escalaJugador;

  for (int i=0; i<NUM_PELIGROS; i++) {
    float x = posicionPeligro(i);
    float z = profundidadPeligro(i);
    float suelo = pisoEn(x);
    float alto = altoPeligro();
    boolean golpeX = abs(jugadorX-x) < 34*escalaObstaculo+19*escalaJugador;
    boolean golpeZ = abs(jugadorZ-z) < 32*escalaObstaculo+16*escalaJugador;
    boolean golpeY = baseJugador > suelo-alto && topeJugador < suelo;
    if (golpeX && golpeZ && golpeY) {
      recibirGolpe();
      return;
    }
  }

  if (bolaX > -9000) {
    float dx=jugadorX-bolaX;
    float dy=(baseJugador-42*escalaJugador)-(pisoEn(bolaX)-radioBola);
    float dz=jugadorZ-bolaZ;
    float radioJugador=27*escalaJugador;
    float radioTotal=radioBola+radioJugador;
    if (dx*dx+dy*dy+dz*dz < radioTotal*radioTotal) {
      recibirGolpe();
      return;
    }
  }

  if (abs(jugadorZ) > anchoPuente*0.5-12*escalaJugador) {
    jugadorZ = constrain(jugadorZ, -anchoPuente*0.5+18*escalaJugador, anchoPuente*0.5-18*escalaJugador);
  }
}

void recibirGolpe() {
  vidas--;
  tocar(sonidoGolpe);
  invulnerableHasta = millis()+1250;
  jugadorX = max(30, jugadorX-155);
  jugadorZ = 0;
  saltoY = 0; velocidadY = 0; enSuelo = true;
  bolaX = -10000;
  siguienteBola = jugadorX+650;
  if (vidas <= 0) estado = DERROTA;
}

void dibujarMono() {
  if (millis() < invulnerableHasta && frameCount%8 < 4) return;
  float base = pisoEn(jugadorX)+saltoY;
  float paso = enSuelo ? sin(frameCount*0.22) : -0.35;
  int pelaje = tono(tonoPelaje, 61, 48);
  int pelajeClaro = tono(tonoPelaje, 47, 76);
  int ropa = tono(tonoRopa, 76, 78);
  int hoja = tono(126, 60, 64);

  float giroVisual = rotacionMono;
  if (estado==MENU || estado==AJUSTES) giroVisual += frameCount*0.014;
  else if (avanzar || retroceder) giroVisual += 0.08*sin(frameCount*0.16);
  pushMatrix(); translate(jugadorX, base, jugadorZ); rotateY(giroVisual); scale(escalaJugador);
  noStroke();
  // Cola curvada detrás del cuerpo.
  stroke(pelaje); strokeWeight(8); noFill();
  float px=-8, py=-35;
  for (int i=1; i<=12; i++) {
    float t=i/12.0;
    float nx=bezierPoint(-8,-52,-48,-31,t);
    float ny=bezierPoint(-35,-76,-79,-50,t);
    line(px,py,-11,nx,ny,-11); px=nx; py=ny;
  }
  noStroke();
  // Torso, pañuelo y cabeza con rasgos originales de mono explorador.
  fill(pelaje); pushMatrix(); translate(0,-36,0); scale(0.82,1.13,0.7); sphere(27); popMatrix();
  fill(ropa); pushMatrix(); translate(0,-24,12); rotateZ(0.04); box(37,20,12); popMatrix();
  fill(tono(tonoRopa,63,58)); pushMatrix(); translate(0,-18,18); box(13,8,4); popMatrix();
  fill(pelaje); pushMatrix(); translate(0,-78,4); sphere(28); popMatrix();
  fill(pelajeClaro);
  pushMatrix(); translate(-22,-79,3); sphere(12); popMatrix();
  pushMatrix(); translate(22,-79,3); sphere(12); popMatrix();
  fill(pelajeClaro); pushMatrix(); translate(0,-68,24); scale(1.0,0.72,0.55); sphere(17); popMatrix();
  fill(45,32,26); pushMatrix(); translate(0,-75,34); scale(0.75,0.5,0.55); sphere(5); popMatrix();
  fill(255); pushMatrix(); translate(-8,-83,26); sphere(5); popMatrix(); pushMatrix(); translate(8,-83,26); sphere(5); popMatrix();
  fill(26,26,23); pushMatrix(); translate(-7,-83,30); sphere(2.4); popMatrix(); pushMatrix(); translate(9,-83,30); sphere(2.4); popMatrix();
  // Hoja pequeña como distintivo, no una copia de personajes existentes.
  fill(hoja); pushMatrix(); translate(0,-108,4); rotateZ(-0.25); scale(0.55,1.55,0.3); sphere(11); popMatrix();
  // Brazos y piernas articulados con movimiento de carrera.
  dibujarSegmento(-17,-50,7,-27,-31+paso*7,13,7,pelaje);
  dibujarSegmento(17,-50,7,27,-31-paso*7,13,7,pelaje);
  fill(pelajeClaro); pushMatrix(); translate(-27,-31+paso*7,15); sphere(6); popMatrix();
  pushMatrix(); translate(27,-31-paso*7,15); sphere(6); popMatrix();
  dibujarSegmento(-10,-15,4,-12+paso*8,-2,8,8,pelaje);
  dibujarSegmento(10,-15,4,12-paso*8,-2,-5,8,pelaje);
  fill(49,35,28); pushMatrix(); translate(-12+paso*8,0,10); scale(1.35,0.6,1); sphere(8); popMatrix();
  pushMatrix(); translate(12-paso*8,0,-3); scale(1.35,0.6,1); sphere(8); popMatrix();
  popMatrix();
}

void dibujarSegmento(float x1,float y1,float z1,float x2,float y2,float z2,float grosor,int tonoPiel) {
  stroke(tonoPiel); strokeWeight(grosor); line(x1,y1,z1,x2,y2,z2); noStroke();
  fill(tonoPiel); pushMatrix(); translate(x1,y1,z1); sphere(grosor*0.52); popMatrix();
  pushMatrix(); translate(x2,y2,z2); sphere(grosor*0.52); popMatrix();
}

void revisarBananas(float xAnterior, float xActual) {
  float radioX = 58*escalaJugador;
  float inicioBarrido = min(xAnterior, xActual)-radioX;
  float finBarrido = max(xAnterior, xActual)+radioX;
  float radioZ = 76*escalaJugador+12;
  for (int i=0; i<BANANAS_POR_NIVEL; i++) {
    if (bananasRecogidas[i]) continue;
    float x=posicionBanana(i), z=profundidadBanana(i);
    if (x < inicioBarrido || x > finBarrido || abs(jugadorZ-z) > radioZ) continue;
    bananasRecogidas[i]=true; bananasNivel++; bananasTotales++; tocar(sonidoBanana);
  }
}

void revisarReliquia() {
  if (reliquiaNivel) return;
  float x=posicionReliquia();
  float y=pisoEn(x)-94+7*sin(frameCount*0.06);
  float centroY=pisoEn(jugadorX)+saltoY-45*escalaJugador;
  if (abs(jugadorX-x)<46*escalaJugador && abs(jugadorZ)<32+18*escalaJugador && abs(centroY-y)<66) {
    reliquiaNivel=true; reliquiasTotales++; tocar(sonidoReliquia);
  }
}

void completarNivel() {
  if (!reliquiaNivel) { jugadorX=META_X-36; return; }
  if (nivel==3) {
    estado=VICTORIA; tocar(sonidoFin);
  } else {
    estado=ENTRE_NIVELES; tiempoTransicion=millis()+1700; tocar(sonidoNivel);
  }
}

void iniciarSiguienteNivel() {
  nivel++;
  jugadorX=100; jugadorZ=0; saltoY=0; velocidadY=0; enSuelo=true;
  bananasNivel=0; reliquiaNivel=false; bolaX=-10000; siguienteBola=360;
  for (int i=0; i<BANANAS_POR_NIVEL; i++) bananasRecogidas[i]=false;
  estado=JUGANDO;
}

void dibujarHUD() {
  if (estado==MENU || estado==AJUSTES || estado==VICTORIA || estado==DERROTA) return;
  float s=escalaUI();
  noStroke(); fill(7,21,20,218); rect(22*s,18*s,410*s,94*s,16*s);
  fill(255,211,82); textAlign(LEFT,CENTER); textSize(22*s);
  text("MUNDO "+nivel+"   •   BANANAS "+bananasNivel+"/"+BANANAS_POR_NIVEL,42*s,47*s);
  fill(180,249,187); textSize(17*s); text("RUNAS "+reliquiasTotales+"/3",42*s,82*s);
  fill(255,128,102); text("VIDAS  "+corazones(),245*s,82*s);

  float bx=width-250*s;
  fill(7,21,20,205); rect(bx,22*s,222*s,20*s,10*s);
  fill(255,195,62); rect(bx+5*s,27*s,212*s*constrain(jugadorX/META_X,0,1),10*s,6*s);
  fill(255); textAlign(RIGHT,CENTER); textSize(13*s); text("RUTA",width-27*s,62*s);
  fill(248); textAlign(CENTER,CENTER); textSize(14*s);
  text("A/D AVANZAR    ←/→ CARRIL    ESPACIO SALTAR",width/2,height-21*s);
  if (!reliquiaNivel && jugadorX>META_X-260) {
    fill(8,23,18,220); rect(width/2-226*s,20*s,452*s,39*s,12*s);
    fill(255,226,143); textSize(15*s); text("RECOGE LA RUNA PARA ABRIR EL PORTAL",width/2,40*s);
  }
}

String corazones() {
  String out="";
  for(int i=0;i<vidas;i++) out+="♥ ";
  return out;
}

void dibujarPanel(float x,float y,float w,float h,float radio) {
  noStroke(); fill(3,20,19,221); rect(x,y,w,h,radio);
  stroke(208,173,84,205); strokeWeight(2); noFill(); rect(x,y,w,h,radio);
  noStroke();
}

void dibujarEngrane(float x,float y,float s) {
  pushMatrix(); translate(x,y); stroke(255,224,137); strokeWeight(5*s); noFill();
  ellipse(0,0,42*s,42*s);
  for(int i=0;i<8;i++) {
    float a=TWO_PI*i/8.0;
    line(cos(a)*18*s,sin(a)*18*s,cos(a)*29*s,sin(a)*29*s);
  }
  fill(255,224,137); noStroke(); ellipse(0,0,11*s,11*s);
  popMatrix();
}

void dibujarMenu() {
  float s=escalaUI();
  dibujarPanel(width/2-405*s,height/2-210*s,810*s,420*s,28*s);
  fill(255,213,94); textAlign(CENTER,CENTER); textSize(48*s);
  text("RUTA SALVAJE",width/2,height/2-132*s);
  fill(190,245,190); textSize(22*s); text("AVENTURA DE PLATAFORMAS 3D",width/2,height/2-61*s);
  fill(255); textSize(18*s); text("Corre por la jungla, salta los peligros y reúne las runas.",width/2,height/2-20*s);
  fill(255,225,143); textSize(23*s); text("PULSA ENTER O HAZ CLIC PARA JUGAR",width/2,height/2+27*s);
  fill(231); textSize(14*s); text("A/D avanzar · flechas cambiar de carril · espacio saltar",width/2,height/2+67*s);
  fill(255,225,143); textSize(15*s); text("ELIGE EL COLOR DE TU MONO",width/2,height/2+101*s);
  dibujarOpcionMono(0,width/2-165*s,height/2+148*s,s,"CACAO");
  dibujarOpcionMono(1,width/2,height/2+148*s,s,"SOLAR");
  dibujarOpcionMono(2,width/2+165*s,height/2+148*s,s,"VIOLETA");
  float gx=width-64*s, gy=60*s;
  boolean hover=dist(mouseX,mouseY,gx,gy)<34*s;
  fill(hover?color(27,94,62,230):color(8,32,28,215)); noStroke(); ellipse(gx,gy,62*s,62*s);
  dibujarEngrane(gx,gy,s*0.72);
  fill(255,237,190); textAlign(RIGHT,CENTER); textSize(14*s); text("AJUSTES",width-28*s,106*s);
}

void dibujarOpcionMono(int id,float cx,float cy,float s,String titulo) {
  boolean activa=estiloMono==id;
  noStroke(); fill(activa?color(59,111,68,245):color(14,39,34,225));
  rect(cx-72*s,cy-21*s,144*s,42*s,11*s);
  stroke(activa?color(255,218,112):color(107,137,95)); strokeWeight((activa?2.5:1.2)*s); noFill();
  rect(cx-72*s,cy-21*s,144*s,42*s,11*s); noStroke();
  int[] fur={tono(26,61,55),tono(42,68,66),tono(310,58,58)};
  int[] shirt={tono(142,76,78),tono(205,78,78),tono(18,78,82)};
  fill(fur[id]); ellipse(cx-49*s,cy,20*s,20*s);
  fill(shirt[id]); ellipse(cx-35*s,cy+7*s,11*s,11*s);
  fill(255,244,217); textAlign(CENTER,CENTER); textSize(12*s); text(titulo,cx+25*s,cy);
}

int cantidadSliders() { return 11; }

String nombreSlider(int id) {
  if(id==0) return "LARGO DE TABLAS";
  if(id==1) return "ANCHO DE LA PISTA";
  if(id==2) return "TAMAÑO DEL MONO";
  if(id==3) return "TAMAÑO DE OBSTÁCULOS";
  if(id==4) return "RADIO DE LA BOLA";
  if(id==5) return "ZOOM DE CÁMARA";
  if(id==6) return "COLOR DE LA PISTA · TONO";
  if(id==7) return "COLOR DEL PELAJE · TONO";
  if(id==8) return "COLOR DE LA ROPA · TONO";
  if(id==9) return "DIFICULTAD";
  return "VOLUMEN DE EFECTOS";
}

float minimoSlider(int id) {
  if(id==0) return 92;
  if(id==1) return 140;
  if(id==2) return 0.68;
  if(id==3) return 0.65;
  if(id==4) return 28;
  if(id==5) return 690;
  if(id==6) return 18;
  if(id==7) return 0;
  if(id==8) return 0;
  if(id==9) return 0.70;
  return 0;
}

float maximoSlider(int id) {
  if(id==0) return 236;
  if(id==1) return 310;
  if(id==2) return 1.42;
  if(id==3) return 1.55;
  if(id==4) return 68;
  if(id==5) return 1380;
  if(id==6) return 145;
  if(id==7) return 360;
  if(id==8) return 360;
  if(id==9) return 1.38;
  return 1;
}

float valorSlider(int id) {
  if(id==0) return largoPlataforma;
  if(id==1) return anchoPuente;
  if(id==2) return escalaJugador;
  if(id==3) return escalaObstaculo;
  if(id==4) return radioBola;
  if(id==5) return distanciaCamara;
  if(id==6) return tonoPuente;
  if(id==7) return tonoPelaje;
  if(id==8) return tonoRopa;
  if(id==9) return dificultad;
  return volumenSonido;
}

void ponerValorSlider(int id,float v) {
  v=constrain(v,minimoSlider(id),maximoSlider(id));
  if(id==0) largoPlataforma=v;
  else if(id==1) anchoPuente=v;
  else if(id==2) escalaJugador=v;
  else if(id==3) escalaObstaculo=v;
  else if(id==4) radioBola=v;
  else if(id==5) distanciaCamara=v;
  else if(id==6) tonoPuente=v;
  else if(id==7) { tonoPelaje=v; estiloMono=-1; }
  else if(id==8) { tonoRopa=v; estiloMono=-1; }
  else if(id==9) dificultad=v;
  else { volumenSonido=v; aplicarVolumen(); }
}

String textoValorSlider(int id,float v) {
  if(id==0 || id==1 || id==4 || id==5) return str(round(v));
  if(id==6 || id==7 || id==8) return str(round(v))+"°";
  if(id==9) {
    if(v<0.86) return "SUAVE";
    if(v>1.20) return "INTENSA";
    return "NORMAL";
  }
  if(id==10) return str(round(v*100))+"%";
  return nf(v,1,2);
}

void posicionSlider(int id,float s,float panelX,float panelY,float[] resultado) {
  int columna=id/6;
  int fila=id%6;
  resultado[0]=panelX+(54+columna*530)*s;
  resultado[1]=panelY+(155+fila*75)*s;
  resultado[2]=420*s;
}

void dibujarSlider(int id,float x,float y,float ancho,float s) {
  fill(232,239,216); textAlign(LEFT,CENTER); textSize(13*s); text(nombreSlider(id),x,y-13*s);
  float v=valorSlider(id), t=normSlider(id,v);
  float largo=ancho-74*s;
  stroke(63,85,67); strokeWeight(7*s); line(x,y+12*s,x+largo,y+12*s);
  stroke(255,204,74); line(x,y+12*s,x+largo*t,y+12*s);
  noStroke(); fill(255,226,147); ellipse(x+largo*t,y+12*s,17*s,17*s);
  fill(255,222,136); textAlign(RIGHT,CENTER); textSize(13*s);
  text(textoValorSlider(id,v),x+ancho,y+9*s);
}

float normSlider(int id,float v) {
  return constrain((v-minimoSlider(id))/(maximoSlider(id)-minimoSlider(id)),0,1);
}

void dibujarAjustes() {
  float s=escalaUI();
  float w=1120*s, h=760*s;
  float px=(width-w)/2, py=(height-h)/2;
  dibujarPanel(px,py,w,h,24*s);
  fill(255,216,107); textAlign(CENTER,CENTER); textSize(33*s); text("AJUSTES DE LA AVENTURA",width/2,py+48*s);
  fill(196,228,191); textSize(14*s); text("Los cambios se aplican al instante y se guardan para la próxima partida.",width/2,py+82*s);
  for(int i=0;i<cantidadSliders();i++) {
    float[] p=new float[3]; posicionSlider(i,s,px,py,p);
    dibujarSlider(i,p[0],p[1],p[2],s);
  }
  float by=py+h-55*s;
  dibujarBoton("VOLVER",px+42*s,by,180*s,38*s,false,s);
  dibujarBoton("RESTABLECER",px+w-222*s,by,180*s,38*s,true,s);
  fill(203,224,198); textAlign(CENTER,CENTER); textSize(12*s);
  text("Pista · personaje · peligros · cámara · reto · sonido",width/2,py+h-19*s);
}

void dibujarBoton(String texto,float x,float y,float w,float h,boolean secundario,float s) {
  boolean hover=mouseX>=x && mouseX<=x+w && mouseY>=y-h/2 && mouseY<=y+h/2;
  noStroke(); fill(secundario ? (hover?color(79,89,57):color(47,61,44)) : (hover?color(51,125,76):color(36,95,64)));
  rect(x,y-h/2,w,h,10*s);
  stroke(218,184,96); strokeWeight(1.5*s); noFill(); rect(x,y-h/2,w,h,10*s); noStroke();
  fill(255,234,181); textAlign(CENTER,CENTER); textSize(14*s); text(texto,x+w/2,y);
}

void actualizarSliderDesdeMouse(int id) {
  float s=escalaUI();
  float w=1120*s, h=760*s;
  float px=(width-w)/2, py=(height-h)/2;
  float[] p=new float[3]; posicionSlider(id,s,px,py,p);
  float largo=p[2]-74*s;
  float t=constrain((mouseX-p[0])/largo,0,1);
  ponerValorSlider(id,lerp(minimoSlider(id),maximoSlider(id),t));
}

void mousePressed() {
  float s=escalaUI();
  if(estado==MENU) {
    for(int i=0;i<3;i++) {
      float cx=width/2+(i-1)*165*s, cy=height/2+148*s;
      if(abs(mouseX-cx)<74*s && abs(mouseY-cy)<23*s) { seleccionarColorMono(i); return; }
    }
    float gx=width-64*s, gy=60*s;
    if(dist(mouseX,mouseY,gx,gy)<39*s) { estado=AJUSTES; return; }
    float cx=width/2, cy=height/2+27*s;
    if(abs(mouseX-cx)<300*s && abs(mouseY-cy)<38*s) { estado=JUGANDO; return; }
  } else if(estado==AJUSTES) {
    float w=1120*s,h=760*s,px=(width-w)/2,py=(height-h)/2;
    for(int i=0;i<cantidadSliders();i++) {
      float[] p=new float[3]; posicionSlider(i,s,px,py,p);
      if(abs(mouseY-(p[1]+12*s))<22*s && mouseX>=p[0]-8*s && mouseX<=p[0]+p[2]-65*s) {
        sliderActivo=i; actualizarSliderDesdeMouse(i); return;
      }
    }
    float by=py+h-55*s;
    if(mouseX>=px+42*s && mouseX<=px+222*s && abs(mouseY-by)<26*s) { estado=MENU; guardarAjustes(); return; }
    if(mouseX>=px+w-222*s && mouseX<=px+w-42*s && abs(mouseY-by)<26*s) { restablecerAjustes(); guardarAjustes(); return; }
  }
}

void mouseDragged() {
  if(estado==AJUSTES && sliderActivo>=0) actualizarSliderDesdeMouse(sliderActivo);
}

void mouseReleased() {
  if(sliderActivo>=0) guardarAjustes();
  sliderActivo=-1;
}

void dibujarTransicion() {
  float s=escalaUI();
  dibujarPanel(width/2-310*s,height/2-108*s,620*s,216*s,22*s);
  fill(255,220,112); textAlign(CENTER,CENTER); textSize(35*s); text("¡RUNA ENCONTRADA!",width/2,height/2-48*s);
  fill(248); textSize(20*s); text(nombreNivel(nivel+1),width/2,height/2+5*s);
  fill(206,231,197); textSize(15*s); text("El siguiente tramo de la jungla te espera…",width/2,height/2+54*s);
}

String nombreNivel(int n) {
  if(n==1) return "Selva Esmeralda";
  if(n==2) return "Río Perdido";
  return "Ruinas Doradas";
}

void dibujarFinal(boolean gano) {
  float s=escalaUI();
  dibujarPanel(width/2-355*s,height/2-148*s,710*s,296*s,24*s);
  fill(gano?color(255,218,104):color(255,138,108)); textAlign(CENTER,CENTER); textSize(40*s);
  text(gano?"¡RUTA COMPLETADA!":"FIN DE LA PARTIDA",width/2,height/2-69*s);
  fill(245); textSize(20*s); text("Runas: "+reliquiasTotales+" / 3     ·     Bananas: "+bananasTotales,width/2,height/2-8*s);
  fill(255,225,145); textSize(18*s); text("Pulsa R para volver al menú",width/2,height/2+53*s);
}

void dibujarCono(float radio,float alto) {
  beginShape(TRIANGLE_FAN); vertex(0,-alto/2,0);
  for(int i=0;i<=20;i++) { float a=TWO_PI*i/20.0; vertex(cos(a)*radio,alto/2,sin(a)*radio); }
  endShape();
}

void reiniciarPartida() {
  estado=MENU; nivel=1; vidas=3; bananasNivel=0; bananasTotales=0; reliquiasTotales=0;
  reliquiaNivel=false; jugadorX=100; jugadorZ=0; saltoY=0; velocidadY=0; enSuelo=true;
  camaraY=260; rotacionMono=HALF_PI; avanzar=false; retroceder=false; carrilIzq=false; carrilDer=false; pedirSalto=false;
  bolaX=-10000; bolaZ=0; giroBola=0; siguienteBola=360; invulnerableHasta=0;
  for(int i=0;i<BANANAS_POR_NIVEL;i++) bananasRecogidas[i]=false;
}

void keyPressed() {
  if((key=='r' || key=='R') && estado!=AJUSTES) { reiniciarPartida(); return; }
  if(estado==MENU && (key==ENTER || key==RETURN || key==' ')) { estado=JUGANDO; return; }
  if(estado!=JUGANDO) return;
  if(key=='a' || key=='A') retroceder=true;
  if(key=='d' || key=='D') avanzar=true;
  if(keyCode==LEFT) carrilIzq=true;
  if(keyCode==RIGHT) carrilDer=true;
  if(keyCode==UP) carrilIzq=true;
  if(keyCode==DOWN) carrilDer=true;
  if(key==' ' || key=='w' || key=='W') pedirSalto=true;
  if(key=='+' || key=='=') distanciaCamara=max(690,distanciaCamara-70);
  if(key=='-' || key=='_') distanciaCamara=min(1380,distanciaCamara+70);
}

void keyReleased() {
  if(key=='a' || key=='A') retroceder=false;
  if(key=='d' || key=='D') avanzar=false;
  if(keyCode==LEFT || keyCode==UP) carrilIzq=false;
  if(keyCode==RIGHT || keyCode==DOWN) carrilDer=false;
}

void valoresAjustesPredeterminados() {
  largoPlataforma=170; anchoPuente=210; escalaJugador=1.0; escalaObstaculo=1.0;
  radioBola=43; distanciaCamara=930; tonoPuente=34; tonoPelaje=26; tonoRopa=142;
  estiloMono=0; dificultad=1.0; volumenSonido=0.72;
}

void seleccionarColorMono(int id) {
  estiloMono=id;
  if(id==0) { tonoPelaje=26; tonoRopa=142; }
  else if(id==1) { tonoPelaje=42; tonoRopa=205; }
  else { tonoPelaje=310; tonoRopa=18; }
  guardarAjustes();
}

void restablecerAjustes() {
  valoresAjustesPredeterminados(); aplicarVolumen();
}

void cargarAjustes() {
  valoresAjustesPredeterminados();
  try {
    JSONObject datos=loadJSONObject(dataPath("ajustes.json"));
    if(datos!=null) {
      if(datos.hasKey("largo")) largoPlataforma=constrain(datos.getFloat("largo"),92,236);
      if(datos.hasKey("ancho")) anchoPuente=constrain(datos.getFloat("ancho"),140,310);
      if(datos.hasKey("mono")) escalaJugador=constrain(datos.getFloat("mono"),0.68,1.42);
      if(datos.hasKey("obstaculo")) escalaObstaculo=constrain(datos.getFloat("obstaculo"),0.65,1.55);
      if(datos.hasKey("bola")) radioBola=constrain(datos.getFloat("bola"),28,68);
      if(datos.hasKey("camara")) distanciaCamara=constrain(datos.getFloat("camara"),690,1380);
      if(datos.hasKey("tonoPuente")) tonoPuente=constrain(datos.getFloat("tonoPuente"),18,145);
      if(datos.hasKey("tonoPelaje")) tonoPelaje=constrain(datos.getFloat("tonoPelaje"),0,360);
      if(datos.hasKey("tonoRopa")) tonoRopa=constrain(datos.getFloat("tonoRopa"),0,360);
      if(datos.hasKey("estiloMono")) estiloMono=constrain(datos.getInt("estiloMono"),-1,2);
      if(datos.hasKey("dificultad")) dificultad=constrain(datos.getFloat("dificultad"),0.70,1.38);
      if(datos.hasKey("volumen")) volumenSonido=constrain(datos.getFloat("volumen"),0,1);
    }
  } catch(Exception e) { println("Se usarán los ajustes predeterminados."); }
  aplicarVolumen();
}

void guardarAjustes() {
  try {
    JSONObject datos=new JSONObject();
    datos.setFloat("largo",largoPlataforma); datos.setFloat("ancho",anchoPuente);
    datos.setFloat("mono",escalaJugador); datos.setFloat("obstaculo",escalaObstaculo);
    datos.setFloat("bola",radioBola); datos.setFloat("camara",distanciaCamara);
    datos.setFloat("tonoPuente",tonoPuente); datos.setFloat("tonoPelaje",tonoPelaje);
    datos.setFloat("tonoRopa",tonoRopa); datos.setFloat("dificultad",dificultad);
    datos.setFloat("volumen",volumenSonido); datos.setInt("estiloMono",estiloMono);
    saveJSONObject(datos,dataPath("ajustes.json"));
  } catch(Exception e) { println("No se pudieron guardar los ajustes: "+e.getMessage()); }
}

void cargarSonido(String nombre,int tipo) {
  try {
    AudioInputStream audio=AudioSystem.getAudioInputStream(new File(dataPath(nombre)));
    Clip clip=AudioSystem.getClip(); clip.open(audio);
    if(tipo==0) sonidoBanana=clip;
    else if(tipo==1) sonidoSalto=clip;
    else if(tipo==2) sonidoGolpe=clip;
    else if(tipo==3) sonidoNivel=clip;
    else if(tipo==4) sonidoFin=clip;
    else sonidoReliquia=clip;
    ajustarVolumenClip(clip);
  } catch(Exception e) { println("No se pudo cargar el sonido "+nombre+": "+e.getMessage()); }
}

void aplicarVolumen() {
  ajustarVolumenClip(sonidoBanana); ajustarVolumenClip(sonidoSalto);
  ajustarVolumenClip(sonidoGolpe); ajustarVolumenClip(sonidoNivel);
  ajustarVolumenClip(sonidoFin); ajustarVolumenClip(sonidoReliquia);
}

void ajustarVolumenClip(Clip clip) {
  if(clip==null || !clip.isControlSupported(FloatControl.Type.MASTER_GAIN)) return;
  try {
    FloatControl control=(FloatControl)clip.getControl(FloatControl.Type.MASTER_GAIN);
    float db=volumenSonido<=0.001 ? control.getMinimum() : 20*log(volumenSonido)/log(10);
    control.setValue(constrain(db,control.getMinimum(),control.getMaximum()));
  } catch(Exception e) { println("El dispositivo de audio no admite el volumen solicitado."); }
}

void tocar(Clip clip) {
  if(clip==null || volumenSonido<=0.001) return;
  try {
    if(clip.isRunning()) clip.stop();
    clip.setFramePosition(0); clip.start();
  } catch(Exception e) { println("No se pudo reproducir un efecto de sonido."); }
}
