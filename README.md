# Setup
```
git clone https://github.com/Czandal/dev-setup && cd dev-setup
./setup            # menu, pick what you want
./setup nvim mise  # or name it
./setup -n all     # dry run, prints commands only
```
Every script in `scripts/` also runs on its own, asks before each sudo/AUR/rc-file change
and can be rerun safely. Arch first, `apt` where a package exists.

# NVIM
```
./setup nvim
```
Installs ripgrep, tree-sitter-cli, [md-to-pdf](https://github.com/simonhaenisch/md-to-pdf), links
`nvim/` to `~/.config/nvim` (old config is moved to `nvim.bak.<date>`) and restores plugins.
Needs Neovim 0.12+. LSP servers and `codelldb` (zig debugging) come from Mason on first start.

Markdown goes to PDF through puppeteer (system chromium, node from mise): `:MdPdf`, `:MdHtml`
(add `!` to open the result), `:MdPreview` re-renders on every save. ```` ```mermaid ```` fences become diagrams
(mermaid is downloaded pinned and checksummed to `~/.local/share/md-to-pdf/`). `:MdBook` opens it in the default browser as a
book (A5, serif, `#` story, `##` chapter, `---` scene break, `~ Author` line under a quote). Look is tuned in `nvim/md-to-pdf/`
(`style.css`, `book.css`), per document in its front-matter.
Paranoid mise may refuse a puppeteer dependency published without provenance; the script then
prints the exemption to add yourself once you have checked that release.

Zig and zls come from mise (below), zls has to match the zig minor version.

NOTE: If you run `sudo nvim`, then your config won't be loaded
If you'd like you can
```
sudo ln -s $PWD/nvim /root/.config/nvim
```
but this might not be desired (all plugins running wild with root permission)
Much more sensible would be copying of `remap.lua` only

## Local models
```
./setup llm
```
Installs ollama, creates `korektor-pl` (correction plugin for Polish) and `redaktor-pl` (stylistic
feedback on Polish prose for book writers), both under `<leader>b` on a selection,
and installs llama-server. Before running neovim if you'd like some autocompletions start it
(tweak accordingly to the power of your machine):
```sh
llama-server --fim-qwen-3b-default -fa on --port 8012 --batch-size 1024 --cache-reuse 256
```

# General
1. Toolchains: [mise](https://mise.jdx.dev) instead of volta, pyenv, luaver and tarballs
```
./setup mise
```
Paranoid and clean by default: installs no tools, never auto-installs, and loads nothing from a
repo (`mise.toml`, `.env`, `.nvmrc`, ...) until you `mise trust` it, again after every change.
To get my toolchain:
```
mise use -g node@24.3.0 python@3.13.1 go@1.26.8 zig@0.17.1 zls@0.17.0 lua@5.1.5
```
(same as `./setup mise --tools`). Per project: `mise use node@18 && mise trust`.

2. ZSH and OMZ
```
./setup shell
```
zsh, ohmyzsh, autosuggestions and syntax highlighting. Theme is "agnoster", if you want it to
work on terminal without powerline fonts I suggest "avit".

3. Docker, AWS CLI, GPU stats (`amdgpu_top` on AMD, `nvtop` otherwise), Vesktop for Discord and
[git-who](https://github.com/sinclairtarget/git-who), funny utility to brag how important
of a GIT contributor you are (`git-who -l`)
```
./setup tools
```
App missing in the launcher? `scripts/desktop-entry.sh <exec> <name> [comment] [icon]`

`./setup tools` installs the AWS CLI. Recreate the local `soko*` profiles in
`~/.aws/config` with:
```
./setup aws
```
That writes profile config only. It does not create or copy access keys.

4. Pulsar: `npm install pulsar-client` ships its own binaries now. If you still need the C++ client,
it lives [here](https://downloads.apache.org/pulsar/) under `pulsar-client-cpp-*` (use `debtap` or `dpkg`).

# Claude Code
```
./setup claude
```
Installs the CLI (AUR `claude-code`, native installer elsewhere), links `claude/settings.json` to
`~/.claude/settings.json`, writes `~/.claude/CLAUDE.md` from `claude/CLAUDE.md` plus the optional
gitignored `claude/CLAUDE.local.md` (the old file is backed up), adds the official plugin marketplace
with gopls, and asks for each MCP server's URL and token, both skippable. Nothing private is in the
repo. `CLAUDE.md` is generated, so rerun after editing it.

# Cursor
```
./setup cursor
```
Installs cursor-bin (AUR) and links `cursor/settings.json` to `~/.config/Cursor/User/settings.json`.
MCP servers you enter are merged into `~/.cursor/mcp.json`: existing entries are kept, the old file is
backed up, the file is written with mode 600. Cursor's state and account data are not in the repo.

# For GNOME Arch based
```
./setup gnome
```
Installs ptyxis (tilix is unmaintained) and debtap. Install extensions yourself:
* Clipboard history
* Extension List
* Search Light (configure it!!!)
* System Monitor

# Fonts
```
./setup fonts
```
Installs the fonts in use and pins them, so every machine renders the same:
* UI Adwaita Sans 11 (documents 12), terminal and GNOME monospace Adwaita Mono 11, grayscale
  antialiasing, slight hinting (gsettings; GNOME Console follows the system font)
* `sans-serif`/`serif`/`monospace` → Noto Sans / Noto Serif / Noto Sans Mono, `emoji` → Noto Color
  Emoji, nvim icons from FantasqueSansM Nerd Font Mono: `fonts/50-dev-setup.conf` linked to
  `~/.config/fontconfig/conf.d/` (browsers and the md-to-pdf output use these)
* DejaVu and Liberation for code blocks in books and Arial/Times metrics
* what `nvim/md-to-pdf` asks for: Inter and JetBrains Mono (`style.css`), Libertinus (`book.css`
  fallback) from packages, EB Garamond (`book.css`) downloaded from google/fonts at a pinned
  commit, checksummed, to `~/.local/share/fonts/eb-garamond`

Ends with an `fc-match` check that warns about anything missing. On apt, Adwaita and the nerd font
are not packaged, install them by hand.

# Audio setup

1. `./setup audio`, then `./setup tidal` (below)

## TIDAL
```
./setup tidal
```
Installs [SONE](https://github.com/lullabyX/sone) (AUR `sone-bin`, Flathub elsewhere). Tidal Hi-Fi
and the web player run on Chromium, which resamples everything to 48 kHz, so the DAC never
follows the track. SONE hands PipeWire the track's own rate. Its exclusive ALSA mode skips
PipeWire entirely; the Flatpak needs `flatpak override --user --device=all` for that (the script
asks).

## Pipewire
```
./setup audio
# other rates: RATES="44100 48000 96000 192000" ./setup audio
```
Installs pipewire, pipewire-pulse and wireplumber (replaces pulseaudio, it asks first) and writes
`~/.config/pipewire/pipewire.conf.d/10-rates.conf` so the output follows the sample rate of the
track instead of resampling:
```
context.properties = {
    default.clock.allowed-rates = [ 44100 48000 88200 96000 176400 192000 ]
}
```
List every rate your audio output supports. Check with `pw-top` while something plays.

## Pulseaudio

If pipewire does not want to work, go to `/etc/pulse/daemon.conf`
```
nice-level = -11
resample-method = soxr-vhq
avoid-resampling = no # tried setting it to yes, had troubles afterwards with audio quality
default-sample-format = float32le
default-sample-rate = 96000
alternate-sample-rate = 44100
```
and remove `load-module module-suspend-on-idle` from `default.pa` in the same directory.
Only one audio server at a time: `systemctl --user status pipewire pulseaudio`
