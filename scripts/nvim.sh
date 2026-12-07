#!/usr/bin/env bash
# desc: Neovim config, its dependencies, md-to-pdf, plugins
. "$(dirname "$0")/lib.sh" "$@"

step "Neovim dependencies"
# tree-sitter-cli and a C compiler build the parsers, ripgrep feeds telescope
have nvim || pkg neovim || true
pkg "ripgrep tree-sitter-cli gcc git curl" "ripgrep tree-sitter-cli build-essential git curl" || true
if have nvim && ! nvim --headless -c 'lua if vim.fn.has("nvim-0.12") == 0 then vim.cmd.cquit() end' +qa 2>/dev/null; then
    warn "this config needs Neovim 0.12+, get it from https://github.com/neovim/neovim/releases"
fi

step "Config"
link "$ROOT/nvim" "$HOME/.config/nvim" || true

step "md-to-pdf (markdown -> HTML -> PDF through puppeteer, :MdPdf)"
# puppeteer drives the system browser, its own Chromium download is skipped
have chromium || have chromium-browser || have google-chrome-stable || pkg chromium || true
if have md-to-pdf; then
    say "already installed: md-to-pdf"
elif have mise; then
    if ! mise which npm >/dev/null 2>&1 && [ "$DRY_RUN" != 1 ]; then
        say "needs node: ./setup mise --tools, then rerun"
    elif confirm "Install md-to-pdf with mise?" \
        && ! run env PUPPETEER_SKIP_DOWNLOAD=1 mise use -g npm:md-to-pdf@5; then
        # Never bypassed from here: read the error above, check the release it
        # names, and only then exempt that one version yourself.
        warn "mise refused md-to-pdf. If it is the trust policy on a puppeteer dependency:"
        say "review the package@version it names, then put under [tools] in ~/.config/mise/config.toml"
        say '  "npm:md-to-pdf" = { version = "5", trust_policy_excludes = ["<package>@<version>"] }'
        say "and run: PUPPETEER_SKIP_DOWNLOAD=1 mise install"
    fi
elif have npm; then
    confirm "Install md-to-pdf with npm -g?" && run env PUPPETEER_SKIP_DOWNLOAD=1 npm install -g 'md-to-pdf@^5.2.5'
else
    say "needs node: ./setup mise --tools, then rerun"
fi

step "mermaid (diagrams in :MdPdf, pinned and checksummed)"
MERMAID_VER=12.4.1
MERMAID_SUM=9b5293fd4b93ee841010d1089147c585d2a29a7f9605070d2a0d8d3c32f90820
MERMAID_FILE="${XDG_DATA_HOME:-$HOME/.local/share}/md-to-pdf/mermaid.min.js"
mermaid() {
    local tmp
    if [ -f "$MERMAID_FILE" ] && [ "$(sha256sum "$MERMAID_FILE" | cut -d' ' -f1)" = "$MERMAID_SUM" ]; then
        say "already installed: mermaid $MERMAID_VER"
        return 0
    fi
    confirm "Download mermaid $MERMAID_VER to $MERMAID_FILE?" || return 0
    printf ' +  download mermaid %s to %s\n' "$MERMAID_VER" "$MERMAID_FILE"
    [ "$DRY_RUN" = 1 ] && return 0
    tmp="$(mktemp)"
    curl -fsSL -o "$tmp" "https://cdn.jsdelivr.net/npm/mermaid@$MERMAID_VER/dist/mermaid.min.js" \
        || { rm -f "$tmp"; warn "download failed"; return 1; }
    [ "$(sha256sum "$tmp" | cut -d' ' -f1)" = "$MERMAID_SUM" ] \
        || { rm -f "$tmp"; warn "checksum mismatch, not installed"; return 1; }
    mkdir -p "$(dirname "$MERMAID_FILE")" && mv "$tmp" "$MERMAID_FILE"
}
mermaid || true

step "Plugins"
# LSP servers and codelldb are installed by Mason on first start
if have nvim && confirm "Install plugins at the versions from lazy-lock.json?"; then
    run nvim --headless "+Lazy! restore" +qa
fi

say "zig + zls: ./setup mise    completions: ./setup llm"
