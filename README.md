# Pixel Strike 3D (prototipo)

Byte Hunter en tercera persona contra oleadas sin fin, en un cruce de Nova Baires. Hecho en Godot 4.8 con GDScript.

![Captura del prototipo](docs/captura.png)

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
| Espacio | Esquivar: por un momento nada te pega, y atravesar una bala carga energía |
| E | Tiro Strike, con la energía llena |
| M o Esc | Pausa (R reinicia desde ahí) |
| F11 | Pantalla completa |

## Dónde está cada cosa

| Archivo | Qué tiene |
|---|---|
| `guiones/ajustes.gd` | Números del jugador, los enemigos y las oleadas, y las teclas |
| `guiones/voxel.gd` | Arma mallas de cubitos a partir de cajas y elipsoides |
| `guiones/modelo.gd` | Los personajes: dibujo, piezas y animaciones |
| `guiones/calle.gd` | El escenario |
| `guiones/jugador.gd`, `enemigo.gd`, `bala.gd`, `item.gd` | El combate |
| `guiones/juego.gd` | Estados de la partida, oleadas y XP |
| `guiones/hud.gd`, `efectos.gd`, `sonido.gd` | Interfaz, partículas y audio |

## Pruebas

Una hace jugar a un bot 150 segundos y revisa oleadas, daño, pausa, derrota y reinicio. La otra manda teclas y clics:

```bash
godot --headless --path . --fixed-fps 60 -s pruebas/bot.gd -- 150
godot --headless --path . --fixed-fps 60 -s pruebas/teclas.gd
```
