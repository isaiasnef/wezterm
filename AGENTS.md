# AGENTS.md

Configuración de WezTerm en Lua de un solo archivo. Es un repositorio git (rama `main`, remoto `origin/main`). No tiene CI. Archivos de formateo/lint presentes (`.stylua.toml`, `.luacheckrc`) pero sin herramientas instaladas. La única lógica externa es `utils/platform.lua`.

## Estructura

```
wezterm.lua          # Punto de entrada: toda la configuración
utils/
  platform.lua       # Devuelve { is_win, is_linux, is_mac } a partir de wezterm.target_triple
```

## Secciones de `wezterm.lua` (en orden)

1. `wezterm.config_builder()` + `config.color_scheme = "Atelier Estuary (base16)"`.
2. Derivación de los colores de la barra de pestañas desde `wezterm.get_builtin_color_schemes()[config.color_scheme]`:
   - `bar_bg` = `scheme.background` (`#22221b`, base00).
   - `bar_fg` = `scheme.foreground` (`#929181`, base05).
   - `active_bg` = `'#302f27'` (base01; hardcodeado porque el esquema no lo expone).
3. Dominio y shell por defecto: Windows usa el primer dominio WSL de `wezterm.default_wsl_domains()`; Linux fija `default_prog = { 'fish', '-l' }`; macOS queda en el dominio local. Además `term = "xterm-256color"`, `unicode_version = 14`.
4. Fuente: `font_with_fallback` (`JetBrainsMono Nerd Font` Medium + emoji según plataforma: `Noto Color Emoji` en Linux, `Segoe UI Emoji` en Windows/macOS), `font_size = 9`, `hide_tab_bar_if_only_one_tab = false`.
5. Leader: `config.leader` explícito (`Ctrl + Shift + Space`, timeout 1 s).
6. Atajos: tabla `mod` con modificadores por plataforma y `config.keys` completo (F1–F5, F11, F12, `PageUp`/`PageDown`, portapapeles, pestañas, ventanas, paneles), activaciones del leader `f/r/t/q/s/n`.
7. `config.key_tables`: `resize_font` (timeout 2 s) y `resize_pane` (timeout 2.5 s, `until_unknown`).
8. Pestañas: `use_fancy_tab_bar = false`, `tab_max_width = 6`, `tab_bar_at_bottom = false` y `config.colors.tab_bar`.
9. Handler `format-tab-title`: separador `|` + número centrado (1 o 2 espacios); la pestaña activa usa `active_bg` y `Intensity = 'Bold'` en el número.
10. `return config`.

## Convenciones

- **Modificadores** (tabla `mod`, en `config.keys`):
  - `PRIMARY`: `CTRL|SHIFT` en Linux/Windows, `SUPER` en macOS.
  - `PRIMARY_REV`: `CTRL|ALT` en Linux/Windows, `SUPER|SHIFT` en macOS.
  - `TAB_NUM`: `ALT` en Linux/Windows, `SUPER` en macOS.
- **Leader**: explícito en `config.leader` (`Ctrl + Shift + Space`, timeout 1 s). WezTerm no tiene leader por defecto: sin `config.leader`, los atajos con `mods = "LEADER"` nunca se disparan. El leader se elige con `Shift` para que readline (que captura todo `Ctrl + letra`) nunca lo reciba; `Ctrl + A` y `Ctrl + W` quedan libres para la shell.
- **Colores**: no hardcodear `bar_bg`/`bar_fg`; derivarlos del esquema activo. Solo `active_bg` (base01) está hardcodeado.
- **Código en inglés** (claves de la tabla de configuración, nombres de módulos); secciones y documentación en español.
- **Cambios**: editar `wezterm.lua` directamente y conservar el orden de secciones; si se agrega una sección, numerarla para mantener la secuencia.

## Dependencias externas del shell (fuera de este repo)

En Linux, WezTerm lanza `fish -l` (`default_prog`). Fish no lee `~/.bashrc` ni `~/.profile`, así que el entorno de la shell vive en archivos externos a este repositorio. Si se modifica `default_prog` o la shell por defecto, hay que revisar:

- `~/.config/fish/conf.d/path.fish`: PATH de usuario (opencode, bun, `.local/bin`, sdkman `current`) vía `fish_add_path`.
- `~/.config/fish/conf.d/nvm.fish`: resolución dinámica de la versión de Node por defecto de nvm.
- `~/.config/shell/env` + `~/.config/fish/conf.d/env.fish`: variables de entorno compartidas bash/fish (formato `KEY="value"`).
- Prompt: Starship en ambos shells (`starship init fish` en `config.fish`, `starship init bash` en `.bashrc`). Tide fue eliminado.

No mover estas rutas ni los archivos a `wezterm.lua`: la configuración de WezTerm solo define la terminal, no el entorno de la shell. Estos archivos están versionados en el repo local `~/.dotfiles` (espejo de `$HOME`; `shell/env` con secretos reales excluido vía `.gitignore`).

## Validación

- No hay herramientas de formateo/lint instaladas en el checkout; no inventar comandos de CI.
- Para validar la sintaxis: arrancar WezTerm y abrir `F12` (sin errores de Lua), o `wezterm show-keys` (parsea la configuración sin abrir la GUI).
