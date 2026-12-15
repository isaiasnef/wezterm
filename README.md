# Configuración de WezTerm

Configuración de [WezTerm](https://wezfurlong.org/wezterm/) en un solo archivo, multiplataforma (Linux, macOS y Windows), con el tema **"Atelier Estuary (base16)"** y una barra de pestañas minimalista: solo el número de cada pestaña, separadas por `|`, con la pestaña activa en negrita.

## Estructura

```
wezterm.lua        # Toda la configuración
utils/
  platform.lua     # Detección de plataforma (is_win / is_linux / is_mac)
```

## Instalación

1. **Instalar WezTerm**:
   - **Linux**: según tu distribución, ver [wezfurlong.org/wezterm/install/linux.html](https://wezfurlong.org/wezterm/install/linux.html).
   - **macOS**: `brew install --cask wezterm`
   - **Windows**: `winget install wez.wezterm` o `choco install wezterm -y`

2. **Tipografía (recomendado para la apariencia)**: `JetBrainsMono Nerd Font`.
   - **Windows**: `winget install DEVCOM.JetBrainsMonoNerdFont` o `choco install nerd-fonts-jetbrainsmono -y`
   - **Linux**: descarga `JetBrainsMonoNerdFont-Regular.ttf` desde [nerdfonts.com/font-downloads](https://www.nerdfonts.com/font-downloads), cópialo a `~/.local/share/fonts/` y ejecuta `fc-cache -fv`
   - **macOS**: `brew install --cask font-jetbrains-mono-nerd-font`

3. **Copiar la configuración** a `~/.config/wezterm/` (en Windows: `%USERPROFILE%\.config\wezterm\`):
   - `wezterm.lua`
   - `utils/platform.lua`

4. **Dominio y shell por defecto**:
   - **Windows**: se autodetecta el primer dominio WSL disponible (`default_wsl_domains()`).
   - **Linux**: `default_prog = { 'fish', '-l' }` (fish como shell por defecto; requiere `fish` instalado).
   - **macOS**: dominio local por defecto (sin ajuste).

## Shell y entorno (fish + Starship)

En Linux, WezTerm lanza `fish -l` como programa por defecto. Como fish **no lee** `~/.bashrc` ni `~/.profile`, el PATH y las variables de entorno se declaran en archivos propios de fish, para que `opencode`, `node` (nvm), `bun`, `java`/`quarkus` (sdkman) y `starship` funcionen igual en bash y en fish:

| Archivo | Shell | Propósito |
| ------- | ----- | --------- |
| `~/.config/fish/conf.d/path.fish` | fish | Añade al PATH `~/.opencode/bin`, `~/.bun/bin`, `~/.local/bin` y los directorios `current` de sdkman (usa `fish_add_path`, idempotente) |
| `~/.config/fish/conf.d/nvm.fish` | fish | Resuelve dinámicamente la versión de Node por defecto de nvm leyendo `~/.nvm/alias/default` (sin versión hardcodeada) |
| `~/.config/shell/env` | bash + fish | Variables de entorno compartidas, formato `KEY="value"` |
| `~/.config/fish/conf.d/env.fish` | fish | Lee `~/.config/shell/env` y exporta cada variable (`set -gx`) |
| `~/.bashrc` | bash | Carga `~/.config/shell/env` con `set -a` y ejecuta `starship init bash` |

**Prompt:** Starship en ambos shells, con el mismo `~/.config/starship.toml`. En fish se inicializa dentro de `if status is-interactive` en `~/.config/fish/config.fish`; en bash, al final de `~/.bashrc`. El plugin `tide` de fisher fue eliminado (`fisher remove ilancosman/tide`) para no tener dos prompts a la vez.

Todos estos archivos de shell (`.bashrc`, `conf.d/*.fish`, `starship.toml`, `config.fish` y la plantilla de variables) están versionados en el repo local `~/.dotfiles`. Las claves reales viven en `~/.config/shell/env`, excluido del repo mediante `.gitignore` (en máquinas nuevas se copia desde `env.example`).

Instalación del prompt en una máquina nueva:

```bash
# Starship (Linux)
curl -sS https://starship.rs/install.sh | sh

# fish: añadir a ~/.config/fish/config.fish
starship init fish | source

# bash: añadir al final de ~/.bashrc
eval "$(starship init bash)"
```

Configura un preset si lo deseas: `starship preset nerd-font-symbols -o ~/.config/starship.toml`

**Plugin `fisher`** para fish (gestor de plugins, opcional):

```bash
curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher install jorgebucaran/fisher
fisher install patrickf1/fzf.fish
```

**Iconos en el prompt**: con `JetBrainsMono Nerd Font` instalada, los iconos de `starship` se muestran correctamente.

## Configuración general

| Opción | Valor |
| ------ | ----- |
| `color_scheme` | `Atelier Estuary (base16)` |
| `default_domain` | Windows: primer dominio WSL autodetectado. Linux: `default_prog = { 'fish', '-l' }` |
| `term` | `xterm-256color` |
| `unicode_version` | `14` |
| Fuente | `JetBrainsMono Nerd Font` (Medium), tamaño `9`, fallback `Noto Color Emoji` (Linux) o `Segoe UI Emoji` (Windows/macOS) |
| `use_fancy_tab_bar` | `false` |
| `tab_max_width` | `6` |
| `tab_bar_at_bottom` | `false` |
| `hide_tab_bar_if_only_one_tab` | `false` |

### Barra de pestañas

Los títulos se generan con el handler `format-tab-title`: una celda `|` con el fondo de la barra, luego el número centrado con espacios. La pestaña activa lleva un fondo más oscuro y el número en negrita. Los colores se derivan del esquema activo:

- Fondo de la barra: `background` del esquema (`#22221b`).
- Texto: `foreground` del esquema (`#929181`).
- Fondo de la pestaña activa: `#302f27` (base01).

## Atajos de teclado

### Convención de modificadores

| Nombre en la config | Linux / Windows | macOS |
| ------------------- | --------------- | ----- |
| `PRIMARY`           | `Ctrl + Shift`  | `Cmd` |
| `PRIMARY_REV`       | `Ctrl + Alt`    | `Cmd + Shift` |
| `TAB_NUM`           | `Alt`           | `Cmd` |
| Leader              | `Ctrl + Shift + Space` | `Ctrl + Shift + Space` |

### Pestañas

| Acción | Linux / Windows | macOS |
| ------ | --------------- | ----- |
| **Nueva pestaña** | `Ctrl + Shift + T` | `Cmd + T` |
| **Cerrar pestaña activa** | `Ctrl + Shift + W` | `Cmd + W` |
| **Pestaña siguiente** | `Ctrl + Tab` | `Ctrl + Tab` |
| **Pestaña anterior** | `Ctrl + Shift + Tab` | `Ctrl + Shift + Tab` |
| **Ir a la pestaña N (1 a 8)** | `Alt + N` | `Cmd + N` |
| **Ir a la última pestaña** | `Alt + 9` | `Cmd + 9` |

### Ventanas

| Acción | Linux / Windows | macOS |
| ------ | --------------- | ----- |
| **Nueva ventana** | `Ctrl + Shift + N` | `Cmd + N` |
| **Maximizar / restaurar ventana** | `Ctrl + Alt + M` | `Cmd + Shift + M` |
| **Pantalla completa** | `F11` | `F11` |

### Paneles

| Acción | Linux / Windows | macOS |
| ------ | --------------- | ----- |
| **Dividir horizontalmente** | `Ctrl + Shift + D` | `Cmd + D` |
| **Dividir verticalmente** | `Ctrl + Shift + E` | `Cmd + E` |
| **Cerrar panel activo** | `Ctrl + Shift + X` | `Cmd + X` |
| **Maximizar / restaurar panel (Zoom)** | `Ctrl + Shift + Enter` | `Cmd + Enter` |
| **Moverse al panel superior / inferior / izquierdo / derecho** | `Ctrl + Alt + K / J / H / L` | `Cmd + Shift + K / J / H / L` |

### Utilidades

| Acción | Atajo |
| ------ | ----- |
| **Copiar al portapapeles** | `Ctrl + Shift + C` (macOS: `Cmd + C`) |
| **Pegar desde el portapapeles** | `Ctrl + Shift + V` (macOS: `Cmd + V`) |
| **Modo copia (Copy Mode)** | `F1` |
| **Paleta de comandos** | `F2` |
| **Lanzador de pestañas y paneles** | `F3` |
| **Lanzador difuso de pestañas** | `F4` |
| **Lanzador difuso de workspaces** | `F5` |
| **Desplazarse una página hacia arriba / abajo** | `PageUp` / `PageDown` (75 % de la página) |
| **Superposición de depuración** | `F12` |

### Leader key (`Ctrl + Shift + Space`)

WezTerm **no tiene leader por defecto**: sin `config.leader`, los atajos con `LEADER` nunca se disparan. Aquí se define explícito con un timeout de 1 s.

Presiona `Ctrl + Shift + Space`, suelta las teclas y pulsa la letra correspondiente:

| Tecla tras el leader | Acción |
| --------------------- | ------ |
| `f` | Modo **tamaño de fuente**: `k` aumenta, `j` reduce, `r` restablece; `Esc` o `q` sale; expira a los 2 s. |
| `r` | Modo **redimensionar paneles**: ajuste de 3 celdas con `h`, `j`, `k`, `l` o las flechas; `Esc` o `q` sale; expira a los 2.5 s. Una tecla sin asignación en la tabla sale del modo y se envía a la shell. |
| `t` | Rota paneas horario (RotatePanes CW). |
| `q` | Rota paneas antihorario (RotatePanes CCW). |
| `s` | Muestra números sobre cada panel; escribes uno para intercambiarlo de posición con el activo (SwapWithActive). |
| `n` | Muestra números sobre cada panel; escribes uno para moverlo a una nueva pestaña (MoveToNewTab). |

Notas:

- WezTerm consume la pulsación del leader: nunca llega a la shell. Por eso `Ctrl + A` (inicio de línea) y `Ctrl + W` (borrar palabra) de bash/readline quedan libres.
- Mientras el leader está activo (hasta 1 s), WezTerm solo reconoce los atajos `LEADER`; el resto de teclas no se envían a la shell hasta que expira o se completa un atajo.

## Teclas reservadas y conflictos

Referencia para elegir atajos sin pisar a la shell, el sistema operativo u otras herramientas.

### bash / readline

Toda `Ctrl + letra` tiene función de edición de línea (las terminales no distinguen `Ctrl+Shift+letra` de `Ctrl+letra`, pero WezTerm intercepta los atajos antes de la shell):

| Tecla | Acción | Tecla | Acción |
| ----- | ------ | ----- | ------ |
| `Ctrl + A` | Inicio de la línea | `Ctrl + N` | Comando siguiente del historial |
| `Ctrl + B` | Retrocede un carácter | `Ctrl + O` | Imprime la línea siguiente del historial |
| `Ctrl + C` | Cancela la línea | `Ctrl + P` | Comando anterior del historial |
| `Ctrl + D` | Borra el carácter / fin de línea | `Ctrl + Q` | Reanuda la salida (quitar pausa) |
| `Ctrl + E` | Fin de la línea | `Ctrl + R` | Búsqueda inversa en el historial |
| `Ctrl + F` | Avanza un carácter | `Ctrl + S` | Pausa la salida (XON/XOFF) |
| `Ctrl + G` | BEEP (error) | `Ctrl + T` | Transpone caracteres |
| `Ctrl + H` | Retroceso | `Ctrl + U` | Borra hasta el inicio de la línea |
| `Ctrl + I` | Tabulador | `Ctrl + V` | Literal del carácter siguiente |
| `Ctrl + J` | Intro | `Ctrl + W` | Borra la palabra anterior |
| `Ctrl + K` | Borra hasta el fin de la línea | `Ctrl + X` | Transpone la palabra con la siguiente |
| `Ctrl + L` | Limpia la pantalla | `Ctrl + Y` | Pega el fragmento borrado |
| `Ctrl + M` | Intro | `Ctrl + Z` | Pausa la shell (SIGTSTP) |
| `Ctrl + 1..9` | Ir a la columna N (vi) | | |

También `Alt + letra` (Meta): `Alt + B`/`Alt + F` (palabra), `Alt + D` (borra palabra), `Alt + <`/`Alt + >` (inicio/fin del búfer).

### Windows / sistema

| Tecla | Reserva |
| ----- | ------- |
| `Ctrl + Space` | Cambiar IME / teclado virtual |
| `Alt + Space` | Menú de sistema de la ventana |
| `Win + …` | Acciones de Windows (no llegan al terminal) |
| `Ctrl + Alt + Del` | Bloquear / administrador de tareas |

### Atajos de esta configuración

Ya ocupados en `wezterm.lua` (no los reutilices para otra cosa):

- `Ctrl + Shift +` `C`, `V`, `T`, `W`, `N`, `D`, `E`, `X`, `Enter`
- `Ctrl + Alt +` `M`, `K`, `J`, `H`, `L`
- `Ctrl + Tab`, `Ctrl + Shift + Tab`
- `Alt + 1..9`
- `F1`–`F5`, `F11`, `F12`
- `PageUp`, `PageDown`
- Leader: `Ctrl + Shift + Space`

### opencode (TUI)

Atajos activos dentro de la TUI de opencode (fuera de ella no aplican):

- Leader propio: `Ctrl + X` (muchos atajos usan `<leader>…`, por ejemplo `<leader>q`, `<leader>n`).
- `Ctrl + P` (lista de comandos), `Ctrl + R` (renombrar sesión), `Ctrl + G` (abortar).
- Navegación de mensajes: `Ctrl + Alt +` `B`/`F`/`Y`/`E`/`U`/`D`/`G`/`Home`/`End`/`PageUp`/`PageDown`.
- `Alt + A`/`E`/`B`/`F`/`D` (movimiento visual en el editor de entrada).

### lazyvim / Neovim

- Leader de lazyvim: `<Space>` **solo dentro de Neovim**; no afecta al terminal.

### Regla general

Un atajo de terminal debe incluir `Shift` para que la shell nunca lo reciba: las terminales reportan `Ctrl+Shift+X` igual que `Ctrl+X`, y readline captura todo `Ctrl+letra`. Por eso el leader usa `Ctrl + Shift + Space` y no `Ctrl + Space`.

## Verificación rápida

1. Arranca WezTerm y abre la superposición de depuración con `F12`: no debe haber errores de Lua.
2. Abre una pestaña con `Ctrl + Shift + T`, navega con `Ctrl + Tab` / `Ctrl + Shift + Tab` y salta con `Alt + 1` .. `Alt + 9`.
3. Divide un panel con `Ctrl + Shift + D` / `E`, redimensiona con `Ctrl + Shift + Space` y luego `r` (flechas o `hjkl`), cambia el zoom con `Ctrl + Shift + Enter` y cierra el panel con `Ctrl + Shift + X`.
4. Cambia el tamaño de fuente con `Ctrl + Shift + Space` y luego `f` (`k` / `j` / `r`).
5. En la shell, verifica que `Ctrl + A` (inicio de línea), `Ctrl + W` (borrar palabra) y `Alt + B` / `Alt + F` (moverse entre palabras) no sean interceptados por WezTerm.
6. En Linux, verifica que la shell es fish y que el entorno se carga: `command -v opencode node starship` debe devolver rutas (no «command not found»), y `echo $CONTEXT7_MCP_KEY` no debe estar vacío.
