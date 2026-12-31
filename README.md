# Pixel Strike 3D

Pixel Strike en tercera persona, hecho en Godot 4.8 con GDScript. Tiene dos modos:

- **Historia:** las tres partes completas (capítulos 1 a 14). El progreso se guarda en cada punto de control y se puede elegir cualquier capítulo ya alcanzado en un carrusel (A / D), que también muestra el porcentaje jugado.
- **Arcade:** oleadas sin fin en un cruce de Nova Baires, con Byte y los personajes que se desbloquean en la historia: Jade (al terminar el capítulo 2), Kratos (4), Bellum (11) y Ferox (13).

Con los cristales que se juntan se compran armas en la **Tienda** del menú. Cada personaje lleva la suya, en los dos modos; en la nave siempre se dispara con el cañón de la nave. En la historia cada cristal se cobra una sola vez, y en el arcade cada oleada superada paga 1 (3 cada cinco oleadas).

![El mercado de Nova Baires, en el capítulo 1](docs/captura.png)

## Cómo correrlo

Hace falta **Godot 4.8** (la versión común, no la .NET). No hay nada más que instalar ni compilar.

Primero cloná el repo. Como es privado, git te va a pedir que inicies sesión en GitHub:

```bash
git clone https://github.com/elizape/PixelStrike3D.git
cd PixelStrike3D
```

La primera vez hay que importar los recursos (`--import`); después alcanza con el último comando de cada sección.

### Windows

En PowerShell, dentro de la carpeta del repo:

```powershell
Invoke-WebRequest https://github.com/godotengine/godot/releases/download/4.8-stable/Godot_v4.8-stable_win64.exe.zip -OutFile godot.zip
Expand-Archive godot.zip -DestinationPath godot
.\godot\Godot_v4.8-stable_win64_console.exe --path . --import
.\godot\Godot_v4.8-stable_win64_console.exe --path .
```

Sin consola: abrí `Godot_v4.8-stable_win64.exe`, elegí **Importar**, buscá `project.godot` y apretá F5.

### Debian (y Ubuntu)

```bash
sudo apt update && sudo apt install -y git curl unzip
```

Después seguí con [Godot en Debian y Fedora](#godot-en-debian-y-fedora).

### Fedora

```bash
sudo dnf install -y git curl unzip
```

Después seguí con [Godot en Debian y Fedora](#godot-en-debian-y-fedora). El paquete `godot` de Fedora 44 y 45 es 4.7, anterior al que usa el proyecto.

### Godot en Debian y Fedora

Se usa el ejecutable oficial, que no se instala: queda en la carpeta `godot/` del repo, que git ignora.

```bash
curl -L -o godot.zip https://github.com/godotengine/godot/releases/download/4.8-stable/Godot_v4.8-stable_linux.x86_64.zip
unzip godot.zip -d godot
./godot/Godot_v4.8-stable_linux.x86_64 --path . --import
./godot/Godot_v4.8-stable_linux.x86_64 --path .
```

### Arch

Arch ya trae Godot 4.8 en sus repositorios:

```bash
sudo pacman -Syu --needed git godot
godot --path . --import
godot --path .
```

### Si algo falla

- **No abre la ventana o se ve mal:** actualizá el driver de video. El juego usa OpenGL 3.3.
- **Faltan imágenes o sonidos:** volvé a correr el comando con `--import`.
- **Para editar el juego:** agregá `-e` al último comando y se abre el editor.

## Generar el ejecutable

En el editor, instalá las plantillas desde **Editor > Administrar plantillas de exportación** (una sola vez). Después, con el comando de Godot que uses:

```bash
mkdir -p exportar
godot --headless --path . --export-release Windows exportar/PixelStrike3D.exe
godot --headless --path . --export-release Linux exportar/PixelStrike3D.x86_64
```

## Controles

| Tecla | Acción |
|---|---|
| W A S D / mouse | Moverse / mirar |
| Clic izquierdo o P | Disparar (se puede mantener) |
| Clic derecho | Apuntar |
| V | Pasar la cámara al otro hombro (también en la pausa y en Opciones) |
| Espacio | Esquivar: por un momento nada te pega, y atravesar una bala carga energía |
| E | Usar lo que tenés cerca; si no hay nada, el especial del personaje con la energía llena |
| Enter o clic | Pasar los diálogos (Esc los salta) |
| Q | Gancho, cuando se marca una argolla |
| Tab | Relevarse con otro del equipo (desde el capítulo 5) |
| F | Dar una orden a un compañero, o la linterna |
| Shift | Caminar despacio, sin hacer ruido |
| M o Esc | Pausa, volúmenes y lado de la cámara (desde ahí, R reinicia o vuelve al punto de control, y T sale al menú) |
| F11 | Pantalla completa |

## Dónde está cada cosa

| Archivo | Qué tiene |
|---|---|
| `guiones/ajustes.gd` | Números del jugador, los enemigos y las oleadas, y las teclas |
| `guiones/voxel.gd` | Arma mallas de cubitos a partir de cajas y elipsoides |
| `guiones/modelo.gd` | Los personajes: dibujo, piezas y animaciones |
| `guiones/retratos.gd` | Nombre, color y cara de cada uno en los diálogos |
| `guiones/escenario.gd` | Piezas para armar mapas: pisos, rampas, edificios, carteles, fuego |
| `guiones/calle.gd` | El mapa del arcade |
| `guiones/jugador.gd`, `enemigo.gd`, `jefe.gd`, `bala.gd`, `muralla.gd`, `item.gd` | El combate |
| `guiones/principal.gd`, `menu.gd` | El arranque y el menú |
| `guiones/juego.gd` | Lo común a los dos modos: pausa, derrota, tropas y XP |
| `guiones/arcade.gd` | Las oleadas |
| `guiones/historia.gd` | Lo que usa cada capítulo: diálogos, cinemáticas, objetivos y puntos de control |
| `guiones/escena.gd` | Decorados de las cinemáticas: actores, posturas, tomas de cámara, explosiones |
| `guiones/aliado.gd`, `blanco.gd`, `peligro.gd` | Compañeros, cosas que se rompen (balizas, huevos, celdas) y zonas que avisan antes de lastimar (meteoros, franjas, ondas) |
| `guiones/bestiario.gd`, `gente.gd`, `hackeo.gd` | Los de Khar (variantes de color, drones, cazas), los vecinos y vigías, y el minijuego de hackeo |
| `guiones/infierno.gd`, `abaddon.gd` | Las piezas de los mapas de Abaddon y sus personajes |
| `guiones/interactivo.gd`, `objetos.gd` | Lo que se usa con E, barriles, corazones, cristales, chapas y persianas |
| `guiones/capitulos/` | Por capítulo: el guion, el mapa y las escenas |
| `guiones/hud*.gd`, `efectos.gd` | Interfaz y partículas |
| `guiones/sonido.gd` | Música por capas, ambientes, voces y volúmenes. Arriba está la tabla de qué suena en cada capítulo |
| `herramientas/musica.py`, `efectos.py` | Fabrican la música y los sonidos nuevos (`sonidos/*/*.ogg`). Necesitan Python con `numpy` y `scipy`, y `ffmpeg` |
| `herramientas/teclado.py` | Corta en teclas sueltas la grabación que suena en los diálogos ([Clicking keyboard ASMR](https://pixabay.com/es/sound-effects/pel%C3%ADculas-y-efectos-especiales-clicking-keyboard-asmr-sfx-356115/), de Pixabay) |

## Pruebas

```bash
godot --headless --path . --fixed-fps 60 -s pruebas/bot.gd -- 120 jade     # un bot juega 120 s al arcade con Jade
godot --headless --path . --fixed-fps 60 -s pruebas/capitulo1.gd           # un bot termina el capítulo 1
godot --headless --path . --fixed-fps 60 -s pruebas/historia.gd -- 7 1       # un bot juega el capítulo 7 desde el punto de control 1
godot --headless --path . -s pruebas/audio.gd                              # existen todos los sonidos que se nombran
godot --headless --path . --fixed-fps 60 -s pruebas/teclas.gd              # teclas y clics: menús, los dos modos y reintentar
godot --headless --path . --fixed-fps 60 -s pruebas/tienda.gd              # compras, un arma por personaje y cristales
godot --headless --path . --fixed-fps 60 -s pruebas/carrusel.gd            # selector de capítulos y porcentaje jugado
godot --headless --path . --fixed-fps 60 -s pruebas/deteccion.gd           # a qué distancia y sobre qué ven los enemigos
godot --headless --path . --fixed-fps 60 -s pruebas/estampida.gd           # los Zyraks de la estampida no desaparecen al final de la línea
godot --headless --path . --fixed-fps 60 -s pruebas/esquive.gd             # la vuelta carnero, con cada personaje
godot --headless --path . --fixed-fps 60 -s pruebas/formacion.gd           # cómo se ubican los personajes antes de cada diálogo
godot --headless --path . --fixed-fps 60 -s pruebas/reanudar.gd            # la tecla que cierra un diálogo no esquiva ni dispara
```

`pruebas/vitrina.gd`, `pruebas/vista_tienda.gd`, `pruebas/retratos.gd` y `pruebas/cine.gd` sacan fotos de los personajes, la tienda y la introducción; esas necesitan ventana. `pruebas/fotos_capitulos.gd` rehace las fotos de `imagenes/capitulos/` que usa el carrusel.
