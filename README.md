# ii-zuno-music-bar

Controles adicionales de **Zuno exclusivamente** en la barra superior del shell **end-4 (`ii`)**
sobre Hyprland y Quickshell. Muestra título/artista y controles anterior, reproducir/pausar y
siguiente. No muestra los metadatos ni envía órdenes a Firefox, Spotify u otros reproductores. Si
Zuno no está activo, el componente se oculta. El reproductor `Media` original de end-4 se mantiene
con sus controles; solo se oculta el título/artista de ambos reproductores para evitar textos
superpuestos. El grupo de la barra calcula su ancho a partir de los elementos visibles, y el control
de Zuno muestra el icono de la aplicación del tema del sistema.

El widget selecciona el reproductor MPRIS cuyo bus es exactamente
`org.mpris.MediaPlayer2.zuno`. El proyecto está pensado para CachyOS/Arch Linux con end-4 instalado
en `~/.config/quickshell/ii`.

## Instalación

Con el proyecto descargado:

```bash
./install.sh --dry-run
./install.sh
```

Instalación directa con `curl` (cuando el repositorio esté publicado):

```bash
curl -fsSL https://raw.githubusercontent.com/pasaldo/ii-zuno-music-bar/master/install.sh | bash -s -- --dry-run
curl -fsSL https://raw.githubusercontent.com/pasaldo/ii-zuno-music-bar/master/install.sh | bash
```

El instalador solo modifica `modules/ii/bar/BarContent.qml` mediante un parche: conserva el
reproductor original y añade el control de Zuno junto a él. También instala
`modules/ii/bar/ZunoMedia.qml` y el icono `Logo.png` como `zuno.png` en
`~/.local/share/icons/hicolor/256x256/apps/`, para que no dependa del tema de iconos del sistema.
Si ya existe un icono distinto con ese nombre, el instalador se detiene en vez de sobrescribirlo.
Conserva un backup de la barra en
`~/.local/state/ii-zuno-music-bar/`. No reinicia Quickshell por su cuenta.

Opciones: `--dry-run`, `--verify`, `--uninstall`, `--force` (solo tras revisar cambios upstream),
`--qs-dir DIR`, `--help`.

Al instalar, reinicia end-4 con `Ctrl+Super+R`. Actualiza con `git pull && ./install.sh` y revierte
con `./uninstall.sh`.

## Pruebas

```bash
python3 -m unittest discover -s tests -v
./install.sh --dry-run
./install.sh --verify
```

`qmllint` se ejecuta si está disponible. La validación visual requiere la sesión de Quickshell en
ejecución y comprobar Zuno activo/inactivo y Firefox activo.

## Plan de validación

Consulta [docs/06-plan-de-trabajo.md](docs/06-plan-de-trabajo.md) para las fases, decisiones y
criterios de aceptación. La validación cubrirá Zuno activo, Zuno cerrado, y Firefox activo junto a
Zuno para comprobar el aislamiento.

## Estructura

```text
ii-zuno-music-bar/
├── README.md
├── docs/
│   └── 06-plan-de-trabajo.md
├── overlay/quickshell/ii/modules/ii/bar/
│   └── ZunoMedia.qml
├── patches/                 ← parche de BarContent.qml y baseline SHA-256
├── scripts/                 ← apply.sh, revert.sh, verify.sh, lib.sh
├── tests/
│   └── test_contract.py
├── install.sh
└── uninstall.sh
```
