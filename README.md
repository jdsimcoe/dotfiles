### dotfiles

Personal machine setup split into:

- `brew.sh` for Homebrew taps/formulae/casks
- `.macos` for macOS system defaults/preferences
- separate config files/directories (`.hushlogin`, `.zprofile`, `.zshrc`, `.config/starship.toml`, `.config/starship-plain.toml`, `.config/nvim`, `.config/ghostty/*`, `.config/karabiner/*`, `.config/zed/settings.json`)
- `fonts/` with Pragma, Berkeley Mono, and Ranade, all installed by setup
- `script/setup` as the master bootstrap script for new machines
- `script/clean` as an optional manual maintenance/cleanup script (not run by setup)
- `script/icons` as a persistent custom-app-icon registry with a LaunchAgent that re-applies them
- `script/camera` with a LaunchAgent that keeps the Logitech BRIO webcam on its saved image profile through uvcc
- `keyboards/` with keymap backups and flashing notes; `script/flash-cleaver` flashes and verifies the Cleaver HE (see [`keyboards/cleaver/README.md`](keyboards/cleaver/README.md))

#### Starship prompt

A minimal Vercel/Geist-inspired prompt: directory, Git branch (or commit when detached), Git state and dirty markers, the last exit code when non-zero, then `▲`. No background blocks; the terminal background shows through.

```text
dotfiles main ▲            clean
dotfiles main !+? ▲        modified, staged, untracked
dotfiles main 1 ▲          last command failed (▲ turns red, white otherwise)
dotfiles main ▲            just pulled/pushed/fetched and in sync (green, one prompt)
dotfiles main MERGING = ▲  merge with conflicts
```

`.config/starship.toml` uses Unicode glyphs (`▲ ▼ ⇡ ⇣ ⇕ ✘ »`; the read-only lock and tag symbols are Nerd Font glyphs) and only named ANSI colors, so every color comes from the terminal theme and switches with it (Atelier Cave Dark / Light, the default, or `vercel-dark` / `vercel-light`). The `▲` is bold in the terminal foreground (white on Vercel Dark) after a successful command and `bold red` after a failed one, as in Vercel's official [terminal setup](https://vercel.com/geist/terminal) but without its green success color (bold is not brightened). Hex values below are the Atelier Cave and Vercel palette entries:

| Role | Color | Atelier Cave Dark / Light | Vercel Dark / Light |
| --- | --- | --- | --- |
| `▲` marker, success | `bold` terminal foreground | `#E2DFE7` / `#26232A` | `#EDEDED` / `#24292F` |
| `▲` marker, right after a successful `git pull` / `push` / `fetch` (or `gcp`) leaves `HEAD` at its upstream; one prompt only, set by `.zshrc` | `bold green` (2) | `#2A9292` / `#2A9292` | `#63C174` / `#18703A` |
| `▲` marker and exit code, failure | `bold red` / `red` (1) | `#BE4678` / `#BE4678` | `#E5484D` / `#CF2F36` |
| `▼` vi command mode | terminal foreground | `#E2DFE7` / `#26232A` | `#EDEDED` / `#24292F` |
| Branch / commit, read-only lock | `white` (7) | `#8B8792` / `#585260` | `#A0A0A0` / `#4F5359` |
| Directory (bold) | `bold purple` (5) | `#955AE7` / `#955AE7` | `#BF7AF0` / `#7E3AB8` |
| Dirty / in-progress | `yellow` (3) | `#A06E3B` / `#A06E3B` | `#F1A10D` / `#8A5300` |

In `Geist Dark`, ANSI 7 is `#EDEDED`, so the branch is as bright as regular text there.

`.config/starship-plain.toml` is the same layout in ASCII with the 16 named ANSI colors (directory bold purple, dirty yellow, failure red, everything else the terminal foreground), so it follows the terminal's own palette. ASCII substitutions: `▲`→`>`, `▼`→`<`, `⇡`→`^`, `⇣`→`v`, `⇕`→`^v`, `✘`→`x`, `»`→`r`, lock→`ro`, tag→`tag`.

`.zshrc` picks the fancy one in Ghostty (`TERM_PROGRAM=ghostty` or `TERM=xterm-ghostty`), macOS Terminal (`TERM_PROGRAM=Apple_Terminal`), iTerm2 (`TERM_PROGRAM=iTerm.app`) and Rex (`TERM_PROGRAM=rex`) and the plain one everywhere else (e.g. the Codex app terminal). To use the fancy prompt in another terminal with Unicode/Nerd Font glyphs, add `export STARSHIP_FANCY=1` to `~/.zshrc.local` (or a terminal-specific check there); `STARSHIP_FANCY=0` forces plain, and an exported `STARSHIP_CONFIG` always wins.

#### New machine setup

```bash
cd ~/Developer/dotfiles
chmod +x script/setup
./script/setup
```

This will:

- back up existing files into `~/.dotfiles-backups/<timestamp>/`
- symlink repo files into place (`.hushlogin`, `.zprofile`, `.zshrc`, Starship, Neovim, Ghostty config and themes, Claude Code themes, Karabiner, Zed settings)
- copy bundled fonts (Pragma, Berkeley Mono, Ranade) into `~/Library/Fonts/`
- set global Git defaults like `push.autoSetupRemote=true`, `user.email`, and `user.name`
- switch your login shell to zsh
- run `brew.sh` (unless you pass `--skip-brew`), which also installs Node.js LTS through fnm
- install cliamp settings and visualizers, with ANSIgray and ANSIbrot as defaults
- install the webcam LaunchAgent (`script/camera install`) when uvcc is on PATH
- run `.macos` (unless you pass `--skip-macos`), including setting Mail's message list and message fonts to System 12

Example:

```bash
./script/setup --skip-macos
```

Validate that your managed files are still symlinked back to the repo:

```bash
./script/doctor
```

#### Ghostty terminal

**Atelier Cave (default).** Ghostty uses
`theme = dark:Atelier Cave Dark.ghostty,light:Atelier Cave Light.ghostty`, so it
follows the macOS appearance. These are Bram de Haan's violet
[Atelier Cave](https://atelierbram.github.io/syntax-highlighting/atelier-schemes/cave/)
colors. ANSI 1–6 are the official accents (base08 red `#be4678`, base0B teal
`#2a9292`, base0A yellow `#a06e3b`, base0D blue `#576ddb`, base0E violet
`#955ae7`, base0C cyan `#398bc6`), and ANSI 9–14 are the same hues 12% lighter
(dark) or darker (light). That way Claude Code's ANSI 12 inline code stays readable.
Dark text is base06 `#e2dfe7` on base00 `#19171c`, ANSI 7 base05 and ANSI 8
base03. Light text is base01 `#26232a` on base07 `#efecf4`, ANSI 7 base02 and
ANSI 8 base04. The cursor is yellow (base0A), and selection is violet at 30% (dark) or
22% (light) over the background. `.macos` imports both files into Rex as
"Atelier Cave Dark" and "Atelier Cave Light", and sets Rex to follow the system
appearance. Herdr (`.config/herdr-app/themes/atelier-cave-*.json`), Claude Code
(`.claude/themes/atelier-cave-*.json`) and Neovim (`:colorscheme atelier-cave`)
use the same values. The Vercel themes below are still in `themes/`.

The Ghostty config is symlinked to `~/Library/Application Support/com.mitchellh.ghostty/config`
and custom color themes (Geist Dark, Atom Zed Dark, Atelier Forest Dark/Light,
Vercel's official `vercel-dark.ghostty` / `vercel-light.ghostty`) to
`~/.config/ghostty/themes/`, where Ghostty resolves the config's `theme =`
value. The two official Vercel themes come from
[vercel.com/geist/terminal](https://vercel.com/geist/terminal):
`./script/update-vercel-themes` (also run by setup) downloads them again and
replaces the committed copies only when the download is a valid Ghostty theme,
so `git diff` shows any upstream change. It then writes
`Vercel Dark.ghostty`: `vercel-dark.ghostty` with bright blue (palette 12)
set to the saturated Geist blue `#52a9ff` instead of the pastel `#97c9fe`,
because Claude Code colors inline code with ANSI 12 and ignores custom theme
overrides there. `Vercel Light.ghostty` (committed, not generated) pairs with
it: `vercel-light.ghostty`'s background, foreground and grays with the same
Geist hues and saturations, darkened only until they read on `#fbfbfa` (normal
slots at 4.6:1, WCAG AA; bright slots at 7.2:1). herdr's `vercel-dark.json` and
`vercel-light.json` use the same colors. `.macos` imports both files into Rex,
which names them "Vercel Dark" and "Vercel Light" and selects each for its
appearance, skipping any already imported; this needs Rex open with Remote
Control on under Settings > Rex Server. To follow the system appearance, use
`theme = dark:Vercel Dark.ghostty,light:Vercel Light.ghostty`. Their Starship
setup expects GeistMono Nerd Font Mono, which `brew.sh` installs as the
`font-geist-mono-nerd-font` cask. Bundled fonts live under [`fonts/`](fonts/) (Pragma, Berkeley Mono,
Ranade) and are copied into `~/Library/Fonts/` by setup.

Herdr's own config lives in [`.config/herdr-app/`](.config/herdr-app/): the
`my-main` layout, `keys.json`, `settings.json`, `programs.json`, `my-icons/`
and my mods (`linear`, `vercel`, and `my-spaces`, `space-icon`, `my-tabs` and
`my-new-menu`, which are clones of shipped mods: project icons in the Spaces
list, and Settings and Add machine in the tab bar's + menu). They're copied,
not linked, because Herdr's file watcher doesn't follow symlinks and a linked
mod never hot-reloads. After editing them in Herdr, run `./script/herdr-sync`
to copy them into the repo; setup copies them back (`--restore`) and doctor
reports drift (`--check`). Herdr's generated `gpui-kit.d.ts`/`jsconfig.json`
and hidden caches stay out. Add a new mod to `MODS` in the script.

Before Atelier Cave, Ghostty used `theme = dark:Vercel Dark.ghostty,light:Vercel Dark.ghostty`: Vercel's
official dark theme (with the saturated bright blue) in both appearances, written as a pair so the light override is
visible (set `light:Vercel Light.ghostty` to follow the macOS appearance; `Geist Dark`, the earlier
Geist-inspired theme, is still in `themes/`). The font is
`font-family = "GeistMono Nerd Font Mono"` at `font-size = 14`, as in Vercel's
setup; `brew.sh` installs it (`font-geist-mono-nerd-font` cask), or run
`brew install --cask font-geist-mono-nerd-font` on its own. The Paper Mono font settings
(`font-family = "Paper Mono"`, ss03, size 16, cell height +4, width -5%, and
`font-variation*` weight pins `wght=400` regular/italic, `wght=700`
bold/bold-italic) are kept in `config` but commented out; uncomment them (and remove the
GeistMono lines) to restore Paper Mono, which is **not** bundled
here.
`window-colorspace = display-p3` (macOS only) makes Ghostty interpret the theme's
hex values (which the prompt's ANSI colors resolve to) as Display P3 instead of the default sRGB,
so on a wide-gamut display they render more saturated, closer to the wide-gamut
`oklch()` variants vercel.com serves, but no longer the exact sRGB hex.

Reload with Cmd+Shift+, (`reload_config`). Colors update in open windows; font
settings may only apply to new windows/tabs, so open one (or restart Ghostty)
to check weights.

#### ANSI colors in terminal apps

These apps use the terminal's own colors, so changing the Rex or Ghostty
theme recolors them. fx is the exception: its themes take only hex, so it uses the
Merino pair below, which has to change by hand with the terminal theme. The Atelier Cave and Vercel themes below are fixed
palettes you can still select.

| App | Setting |
| --- | --- |
| Claude Code | `custom:ansi-dark` (`.claude/themes/ansi-dark.json`, on `dark-ansi`); in a light terminal choose the built-in `light-ansi` |
| OpenCode | theme `system` (`~/.config/opencode/cli.json`), derived from the terminal's palette |
| Codex | theme `ansi` |
| Neovim | `:colorscheme ansi` (`lua/ansi.lua`), the default |
| Starship | named ANSI colors |

#### Claude Code theme

`.claude/themes/vercel-dark.json` is linked into `~/.claude/themes/`. It builds
on Claude Code's `dark-ansi` theme, which uses the paler bright ANSI slots 9–14
for most colors. The theme moves those tokens to the saturated normal slots 1–6
(the Geist red, green, amber, blue, purple, and teal in `vercel-dark.ghostty`).
Shimmers, diff word highlights, and the orange and pink subagent colors stay on
the bright slots so they remain distinct. Its message background is pure black
(`#000000`, `#111111` on hover); sidebar and memory backgrounds use `#1a1a1a`.
These use fixed colors because ANSI 8 is Geist's light `#8f8f8f`.

`.claude/themes/vercel-light.json` builds on `light-ansi` for Vercel Light. In
that palette ANSI 7 and 15 are dark grays, so its backgrounds are fixed Geist
light grays (`#ebebeb`, `#f2f2f2`) and selection is `#dce3ec`.

`.claude/themes/atelier-cave-dark.json` / `atelier-cave-light.json` build on
`dark-ansi` / `light-ansi`, whose bright slots are readable in the Atelier Cave
Ghostty themes. Claude's mark uses Atelier orange (base09 `#aa573c`), and the
message, sidebar and selection backgrounds use Cave grays.

`.claude/themes/ansi-dark.json` has no hex values. `custom:ansi-dark` is the
current choice in `~/.claude/settings.json`.

Use `/theme` in Claude Code to select `ansi-dark`, `atelier-cave-dark`, `atelier-cave-light`, `vercel-dark`, `vercel-light`, or
**Auto (match terminal)**. The choice is saved; `.zshrc` does not override it.
Auto follows the terminal's reported appearance using Claude's built-in dark
and light themes, rather than switching between the custom Vercel themes.
To follow macOS, the terminal must also follow the system appearance: set
Rex's appearance to System, or use the Ghostty dark/light theme pair above.
For custom Vercel colors, select the matching theme manually with `/theme`.

For a single launch, use `claude --settings '{"theme":"custom:vercel-light"}'`
(or `custom:vercel-dark`, or `auto`).

#### fx theme

`.fx/themes/merino-dark.json` / `merino-light.json` are the current choice
(`fx theme set merino-dark`). They use the hex values of Rex's Merino Dark and
Merino Light, with purple for running work, and leave the background and text
color to the terminal. fx switches files when the terminal changes mode.

`.fx/themes/atelier-cave-dark.json` / `atelier-cave-light.json` are linked into
`~/.fx/themes/`; select one with `fx theme set atelier-cave-dark`. fx switches
to the light file when the terminal turns light. Each file sets the Cave background and text
color (OSC 11 / OSC 10), so fx looks the same in any terminal. Like Ghostty and
Neovim, violet is the one accent, kept to the activity marker and the prompt
rail. Inline code is teal (Neovim's raw markup color), links are blue, warnings
ochre, headings and list markers stay neutral, and code uses the base16 roles of
the Neovim theme. Text slots
use the brighter (dark) or deeper (light) ANSI 9–14 variants so they read at
small sizes. Check either file with `fx theme check atelier-cave-dark`.

#### Neovim

`.config/nvim` is LazyVim, symlinked to `~/.config/nvim`. Plugin commits are
pinned in `lazy-lock.json`; update with `:Lazy sync`.

**Theme.** `:colorscheme ansi` (the default) turns `termguicolors` off and uses
the terminal's 16 colors. Selections are reversed instead of filled, because no
slot is a subtle surface in both dark and light themes. GUIs such as neorex have
no terminal palette, so they load `atelier-cave`.

`:colorscheme atelier-cave` is Atelier Cave Dark or
Atelier Cave Light, following `'background'`, with the same 16 ANSI colors,
background, foreground and selection as the Ghostty / Rex themes. It reuses the
`vercel` highlights (UI roles and plugins) with the Cave palette and base16's
syntax roles: keywords violet, strings teal, functions blue, types yellow,
numbers and constants orange, properties and tags red, escapes cyan, `self` /
`this` magenta. `atelier-cave-dark` / `atelier-cave-light` pin one variant. The code
lives in `lua/atelier_cave.lua` and `colors/atelier-cave*.lua`.

`:colorscheme vercel` is Vercel Dark or Vercel Light,
following `'background'`. Its 16 ANSI colors, background, foreground and
selection are the official [Geist terminal themes](https://vercel.com/geist/terminal),
the same values as `vercel-dark.ghostty` / `vercel-light.ghostty` and Rex's
"Vercel Dark", so `:terminal` matches too. The UI uses the Starship prompt's
roles: purple for paths and the one accent, ANSI 7 gray for the branch and
secondary text, amber for changed, red for failures, green for added. Syntax
follows Geist's code blocks: keywords purple, strings and constants green,
functions, types and tags blue, properties red, attributes amber. The
statusline has no blocks or separators: `▼` in normal mode, `▲` in insert,
then the branch and a bold purple path. `vercel-dark` / `vercel-light` pin one
variant. In a terminal, Neovim asks Ghostty or Rex for its background color;
embedded UIs like neorex can't answer, so there it follows the macOS appearance.
The code lives in `lua/vercel/init.lua`, `colors/` and `lua/lualine/themes/vercel.lua`.

**Vercel tooling** (`lua/plugins/vercel.lua`, extras in `lazyvim.json`). This
matches `vercel/front`'s CI and `.vscode/settings.json`:

| Tool | Setup |
| --- | --- |
| TypeScript | the native TS7 server (`tsc --lsp`, formerly tsgo) instead of vtsls; it uses the repo's `node_modules/.bin/tsc`, with Mason's TS7 as the fallback |
| oxlint | LSP, with the repo's `oxlint.config.ts`. In `front` that config also loads the `rulesdir/*` design system rules (Geist tokens, typography, legacy components) as JS plugins, so they show up while you type without an ESLint server |
| oxfmt | formats JS/TS/JSON on save; Prettier handles CSS, YAML and Markdown, as in `lint-staged.config.mjs` |
| Tailwind | LSP, with `cva` / `cx` / `cn` / `clsx` class functions |
| tsc.nvim | `:TSC` (`<leader>ct`) type-checks in the background: the whole monorepo from its root, one package from inside it |

Editor diagnostics don't see `eslint-suppressions.json`, so older, suppressed
violations still show up in files that have them. CI only fails on new ones.

**Claude Code.** [claudecode.nvim](https://github.com/coder/claudecode.nvim)
(the `ai.claudecode` extra) implements Claude Code's IDE protocol. Run
`claude` in its own Ghostty or Rex pane and type `/ide` (or start it with
`claude --ide`). Claude then sees the current file, selection and diagnostics,
and its edits open as Neovim diffs: `:w` or `<leader>aa` accepts, `:q` or
`<leader>ad` rejects. `<leader>as` sends a visual selection. The plugin doesn't
open its own terminal (`terminal.provider = "none"`).

##### neorex (experimental)

[neorex](https://github.com/alexrlocke/neorex) is a Neovim frontend for
[Rex](https://www.superlogical.com/rex/), written in Zig. One Neovim runs in the
background behind all your panes. `:split` and `:vsplit` open real Rex panes,
and pickers open as Rex floating panes, while buffers, registers, undo and
language servers stay shared. Its README calls it "very early and rough". It
needs macOS, Rex, Zig 0.17 and a Neovim 0.13-dev build. On older Neovim,
statuslines may not show.

Build and run it:

```bash
brew install zig                    # 0.17
brew install --HEAD neovim          # 0.13-dev; replaces stable (brew reinstall neovim to go back)
git clone https://github.com/alexrlocke/neorex ~/Developer/neorex
cd ~/Developer/neorex && zig build
~/Developer/neorex/zig-out/bin/neorex some/file.ts   # inside a Rex pane
```

For a short command, add `alias nr="$HOME/Developer/neorex/zig-out/bin/neorex"`
to `~/.zshrc.local`. `neorex help` lists its debug commands.

Under neorex, this config uses the same files; nothing needs to be switched on:

- The theme follows the macOS appearance (see above). Every highlight is a solid
  color, because neorex takes `Normal`'s background as the default and blends
  floats over it.
- With one Neovim behind every pane, Claude Code's `/ide` connects once and
  covers all of them.
- Limitations (from neorex's README): `<C-w>` resize, swap and move do nothing
  (use Rex's pane controls); sidebar and layout plugins don't get the
  placement they expect; there's only one tab page; long messages still say
  "Press ENTER". LazyVim's global statusline (`laststatus=3`) shows once per
  pane.

#### Node.js

Node is managed by [fnm](https://github.com/Schniz/fnm), not the Homebrew
`node` formula: Homebrew no longer bottles node for Intel macOS, so on Intel
Macs `brew install node` compiles from source for hours. fnm downloads
official prebuilt nodejs.org binaries for both architectures. `brew.sh`
installs fnm, the current LTS, and `corepack` (no longer bundled with Node
25+), `vercel` and `uvcc` through npm, then enables corepack. `.zshrc` activates fnm with `--use-on-cd`, so
directories with a `.node-version` or `.nvmrc` switch versions automatically.

```bash
fnm install 24        # install another version
fnm default 24        # make it the default
fnm list              # what's installed
```

Older machines that still have the Homebrew `node`, `corepack`, or
`vercel-cli` formulae can drop them with:

```bash
brew uninstall --ignore-dependencies vercel-cli corepack node
```

#### Mail system font

The macOS setup applies **System Font Regular 12** to Mail's message list and messages. It generates the archived AppKit font on the current Mac rather than storing an OS-specific binary value in the repo.

To reapply it independently or choose another integer size:

```bash
./script/set-mail-system-font 12
```

Run it from a terminal app with Full Disk Access, then relaunch that terminal app before executing the script. No `sudo` is required.

#### cliamp: ANSIgray + ANSIbrot

New-machine `script/setup` installs cliamp through its Homebrew tap, along with
Python, ffmpeg, and yt-dlp, then restores the saved cliamp configuration and
all seven visualizer plugins. To install or refresh only cliamp:

```bash
./script/setup-cliamp
source ~/.zshrc
amp
```

The saved settings include 0 dB volume, YouTube Music as the default provider,
Safari as the cookie source, playlist expansion, Tidal lossless, flat EQ,
automatic sample rate, 32-bit output, `~/Music`, shuffle off, and 1× speed.
Existing machine-specific settings are preserved; missing settings are filled
from `.config/cliamp/config.toml`. The installer sets ANSIgray and ANSIbrot as
the defaults and backs up changed files before installing them.

- **ANSIgray** reads the terminal's foreground/background and neutral ANSI slots
  0, 7, 8, and 15 at every `amp` launch. It resolves them to the hex values
  required by cliamp and chooses neutral accents for dark or light backgrounds.
- **ANSIbrot** renders directly with the terminal's normal and bright ANSI
  color slots 1–6 and 9–14. Its colors follow any terminal palette, including
  bright pink, yellow, and green where the terminal defines them.

The original Mandelbrot, led-burst, Nightrider, Nova, tubeamp, and vu-meter
plugins are also saved. All seven plugins are linked to the repo and trusted
by the installer. Re-run setup-cliamp after editing them, then relaunch the
player so cliamp loads the updated Lua code.

While cliamp is running, switch ANSIbrot from a second terminal tab:

```bash
cliamp plugins call ANSIbrot palette vivid
cliamp plugins call ANSIbrot palette ansi
cliamp plugins call ANSIbrot palette grayscale
```

The visualizer defaults to "vivid", the normal ANSI slots 1–6, which hold the
saturated Geist colors under `vercel-dark.ghostty`; "ansi" mixes in the paler
bright slots 9–14. Its palette choice persists. The interface remains
grayscale. "Grayscale" uses the terminal's neutral slots, preserving any tint
assigned by the terminal theme.

The launcher requires OSC 4, 10, and 11 color-query support. If queries are
unavailable, it uses the last resolved ANSIgray theme or a neutral first-run
fallback. Plain `cliamp` uses cached colors; use `amp` to refresh them.
`amp` also starts every session with shuffle off. cliamp saves the in-app
shuffle toggle to `config.toml`, so without this one toggle would stick across
launches. Toggle shuffle in the app as usual, or run `amp --shuffle` to start
shuffled.
`CLIAMP_CONFIG_DIR` and `XDG_CONFIG_HOME` are honored.

`amp` also filters emoji from YouTube titles returned by yt-dlp. It removes
emoji sequences and tidies leftover whitespace while preserving letters,
accents, numbers, and ordinary punctuation. This affects cliamp's imported
titles; it does not edit YouTube or change standalone yt-dlp commands. Relaunch
`amp` and reopen the playlist to refresh titles already held in memory. This
filter covers the configured browser-cookie YouTube providers; titles loaded
from saved playlists or the separate Google OAuth provider are not filtered.

Runtime config and generated colors are kept outside the repo. Authentication
tokens, browser cookies, history, resume state, logs, and sockets stay local;
sign in to Tidal and Safari again on a new machine. There are currently no
saved local playlists or favorites to restore. Edit the saved config template
to change defaults for future installs.

#### Local secrets

Keep machine-only zsh overrides in `~/.zshrc.local`.
See [`.zshrc.local.example`](/Users/jdsimcoe/Developer/dotfiles/.zshrc.local.example) for placeholders.

#### Optional maintenance

Run the prompted cleanup script manually when needed:

```bash
./script/clean
```

For aggressive unattended maintenance every Friday at 23:59, install the
system LaunchDaemon once:

```bash
./script/setup-nightly-clean
```

The Mac wakes at 23:57, runs Mole cleanup/optimization, purges package-manager
and Xcode caches, removes old diagnostics and local APFS snapshots, and rotates
its logs. It restarts afterward only when the console has been idle for at
least 30 minutes. It does not install macOS updates.

To run the same job ad hoc, use the `clean` alias (`sudo script/nightly-clean --once`). No LaunchDaemon or wake schedule is needed, and it never restarts the Mac:

```bash
clean --plan      # show scope and whether the weekly job is loaded
clean --dry-run   # preview Mole and list the other cleanup steps
clean             # live cleanup
```

The live run deletes local Time Machine snapshots and Xcode archives older than 90 days. Review the dry run first.

Logs are stored in `/Library/Logs/com.jdsimcoe.nightly-clean/` for 60 days.

Bluetooth helpers:

```bash
./script/bt-reset
./script/bt-watch 120
./script/bt-snapshot
```

- `bt-reset` cycles Bluetooth power with `blueutil` if installed (not in `brew.sh`: it has no Intel bottle and needs full Xcode to build), otherwise restarts `bluetoothd`
- `bt-watch` streams `bluetoothd` and sleep/wake-related logs for a short window
- `bt-snapshot` saves a support bundle with Bluetooth state, recent `bluetoothd` logs, and recent sleep/wake history

#### Fix app ownership

Re-take ownership of apps that iru (endpoint management) chowns back to root, which blocks [Pictogram](https://pictogramapp.com) from applying custom icons. Prompts for sudo, then runs `chown -R $USER:staff` and `chmod -R u+rwX` on each app.

```bash
chmod +x script/chowny

# Fix the default list (Claude.app)
./script/chowny

# Or fix specific apps
./script/chowny "/Applications/Claude.app" "/Applications/Slack.app"
```

Edit the `default_apps` array at the top of the script to change the defaults. iru re-chowns apps on its next sweep, so re-run after each reset, then re-apply the icon in Pictogram.

#### Custom app icons

Some apps (Arc, for one) rewrite their own Finder icon on launch via `NSWorkspace.setIcon`, and Sparkle auto-updates replace the whole bundle — so one-off icon changes don't stick. `script/icons` keeps a registry in `~/.config/icons/` (icon copies in `store/`, originals in `backup/`, applied-state hashes in `state/`) and a LaunchAgent that re-applies them at login, every 5 minutes, and whenever `/Applications` or a registered app changes.

Quick path: `iconize Beeper` pairs `/Applications/Beeper.app` with `Beeper.icns` (or `.png`) from iCloud Drive's `Icons/` folder, in overlay mode, and installs the LaunchAgent if needed. Use `iconize Arc "Arc Candy"` when the icon file has a different name.

```bash
icons add                 # interactive: pick app, paste icon path, choose mode
icons add Arc ~/Documents/Icons/Arc.icns
icons add Slack ~/Documents/Icons/Slack.png --bundle
icons list
icons apply               # re-apply everything (what the LaunchAgent runs)
icons install             # LaunchAgent: at login, every 5 min, and when /Applications or a registered app changes
icons restore Arc / icons rm Arc / icons doctor
```

`overlay` mode is the safe default: it sets a Finder custom icon and locks it with `chflags uchg` so the app's own `setIcon` rewrite fails (side effect: if an updater moves the old bundle to the Trash, Finder will ask before deleting the locked icon file). `bundle` mode replaces the real `.icns` inside the bundle and ad-hoc re-signs, which breaks the Developer ID signature — expect keychain/permission re-prompts and the app's updater may refuse to update, so use it only when overlay isn't enough. Non-`.icns` images (`.png`/`.jpg`/`.tiff`) are converted automatically; Icon Composer `.icon` bundles should first go through `macos-icon` to produce an `.icns`. If iru re-chowns the app back to root, run `script/chowny` and then `icons apply`.

#### Logitech BRIO webcam

The BRIO is a standard UVC camera, so [uvcc](https://github.com/joelpurra/uvcc) can set its image controls without Logi software. `.config/camera/uvcc.json` is the profile (currently `saturation: 130` and `contrast: 160`, both 0–255 with default 128, plus white balance pinned at 3700K, which measured neutral under the office lighting; re-measure if that changes). Controls live in the camera and reset when it re-enumerates, so a LaunchAgent runs `script/camera apply` at login and every 30 seconds, and only writes when a value has drifted.

```bash
script/camera status      # snapshot vs. camera values, agent state
script/camera apply       # re-apply now (what the LaunchAgent runs)
script/camera export      # all current camera values, to copy keys into the snapshot
script/camera install     # LaunchAgent: at login and every 30s
script/camera uninstall
```

Keep the snapshot to the keys you want pinned: `uvcc import` applies them in order, and pinning e.g. `auto_focus` or `white_balance_temperature` overrides the camera's automatic modes. Logs go to `~/Library/Logs/com.jdsimcoe.camera/launchd.log`.

The install bakes the current `node`/`uvcc` directories into the agent's `PATH`, so re-run `script/camera install` after switching Node versions.
