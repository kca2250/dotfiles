DOTFILES_DIR="$HOME/dotfiles"
ZSH_PLUGINS_DIR="$DOTFILES_DIR/zsh-plugins"

echo "=== dotfiles setup start ==="

# -----------------------------------------------------------------------------
# Homebrew パッケージのインストール
# -----------------------------------------------------------------------------
if ! command -v brew &>/dev/null; then
    echo "[install] Homebrew"
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
else
    echo "[skip] Homebrew already installed"
fi

FORMULAE=(
    bat
    ca-certificates
    eza
    fd
    fzf
    gettext
    gh
    go
    lazygit
    libgit2
    libssh2
    libunistring
    libuv
    lpeg
    luajit
    luv
    neovim
    openssl@3
    pcre2
    ripgrep
    tree-sitter@0.25
    unibilium
    utf8proc
    volta
    zoxide
)

CASKS=(
    1password
    adguard
    alfred
    claude-code
    ghostty
    google-chrome
    spotify
)

echo "[install] Homebrew formulae"
for formula in "${FORMULAE[@]}"; do
    if brew list --formula "$formula" &>/dev/null; then
        echo "  [skip] $formula"
    else
        echo "  [install] $formula"
        brew install "$formula"
    fi
done

echo "[install] Homebrew casks"
for cask in "${CASKS[@]}"; do
    if brew list --cask "$cask" &>/dev/null; then
        echo "  [skip] $cask"
    else
        echo "  [install] $cask"
        brew install --cask "$cask"
    fi
done

# プラグインディレクトリ作成
mkdir -p "$ZSH_PLUGINS_DIR"

# zsh-syntax-highlighting
if [ ! -d "$ZSH_PLUGINS_DIR/zsh-syntax-highlighting" ]; then
    echo "[install] zsh-syntax-highlighting"
    git clone https://github.com/zsh-users/zsh-syntax-highlighting.git "$ZSH_PLUGINS_DIR/zsh-syntax-highlighting"
else
    echo "[skip] zsh-syntax-highlighting already exists"
fi

# zsh-autosuggestions
if [ ! -d "$ZSH_PLUGINS_DIR/zsh-autosuggestions" ]; then
    echo "[install] zsh-autosuggestions"
    git clone https://github.com/zsh-users/zsh-autosuggestions.git "$ZSH_PLUGINS_DIR/zsh-autosuggestions"
else
    echo "[skip] zsh-autosuggestions already exists"
fi

# -----------------------------------------------------------------------------
# .zshrc のシンボリックリンク
# -----------------------------------------------------------------------------
if [ -f ~/.zshrc ] && [ ! -L ~/.zshrc ]; then
    mv ~/.zshrc ~/.zshrc.backup
    echo "[backup] .zshrc"
fi
ln -sf "$DOTFILES_DIR/.zshrc" ~/.zshrc
echo "[done] .zshrc linked"

# -----------------------------------------------------------------------------
# nvim のシンボリックリンク
# -----------------------------------------------------------------------------
mkdir -p ~/.config
if [ -d ~/.config/nvim ] && [ ! -L ~/.config/nvim ]; then
    mv ~/.config/nvim ~/.config/nvim.backup
    echo "[backup] nvim config"
fi
ln -sf "$DOTFILES_DIR/nvim" ~/.config/nvim
echo "[done] nvim linked"


# -----------------------------------------------------------------------------
# ghostty のシンボリックリンク
# -----------------------------------------------------------------------------
GHOSTTY_CONFIG_DIR="$HOME/.config/ghostty"

# ghostty設定ディレクトリ作成
mkdir -p "$GHOSTTY_CONFIG_DIR"

# 既存のconfigファイルがあればバックアップ（シンボリックリンクでない場合のみ）
if [ -f "$GHOSTTY_CONFIG_DIR/config" ] && [ ! -L "$GHOSTTY_CONFIG_DIR/config" ]; then
    mv "$GHOSTTY_CONFIG_DIR/config" "$GHOSTTY_CONFIG_DIR/config.backup"
    echo "[backup] ghostty config"
fi

# dotfilesにghostty設定があるか確認
if [ -f "$DOTFILES_DIR/ghostty/config" ]; then
    ln -sf "$DOTFILES_DIR/ghostty/config" "$GHOSTTY_CONFIG_DIR/config"
    echo "[done] ghostty linked"
else
    echo "[warn] ghostty config not found in dotfiles, skipping..."
fi

# -----------------------------------------------------------------------------
# Git Hooks のシンボリックリンク
# -----------------------------------------------------------------------------
GIT_HOOKS_DIR="$HOME/.config/git/hooks"

mkdir -p "$GIT_HOOKS_DIR"

if [ -f "$DOTFILES_DIR/git-hooks/pre-commit" ]; then
    ln -sf "$DOTFILES_DIR/git-hooks/pre-commit" "$GIT_HOOKS_DIR/pre-commit"
    echo "[done] git pre-commit hook linked"
fi

if [ -f "$DOTFILES_DIR/git-hooks/pre-push" ]; then
    ln -sf "$DOTFILES_DIR/git-hooks/pre-push" "$GIT_HOOKS_DIR/pre-push"
    echo "[done] git pre-push hook linked"
fi

# -----------------------------------------------------------------------------
# gitignore_global のシンボリックリンク
# -----------------------------------------------------------------------------
GITIGNORE_GLOBAL="$HOME/.gitignore_global"

# 既存のファイルがあればバックアップ（シンボリックリンクでない場合のみ）
if [ -f "$GITIGNORE_GLOBAL" ] && [ ! -L "$GITIGNORE_GLOBAL" ]; then
    mv "$GITIGNORE_GLOBAL" "$GITIGNORE_GLOBAL.backup"
    echo "[backup] gitignore_global"
fi

# dotfilesにgitignore_globalがあるか確認
if [ -f "$DOTFILES_DIR/.gitignore_global" ]; then
    ln -sf "$DOTFILES_DIR/.gitignore_global" "$GITIGNORE_GLOBAL"
    echo "[done] gitignore_global linked"
else
    echo "[warn] gitignore_global not found in dotfiles, skipping..."
fi

# -----------------------------------------------------------------------------
# Claude Code のシンボリックリンク
# -----------------------------------------------------------------------------
CLAUDE_DIR="$HOME/.claude"
CLAUDE_CONFIG_DIR="$HOME/.config/claude"

mkdir -p "$CLAUDE_DIR"

# 旧構成（commands ディレクトリ丸ごとのリンク）が残っていれば外す。スキルは skills/ に一本化済み
if [ -L "$CLAUDE_DIR/commands" ] && [ "$(readlink "$CLAUDE_DIR/commands")" = "$DOTFILES_DIR/claude/commands" ]; then
    rm "$CLAUDE_DIR/commands"
    echo "[remove] old claude commands link"
fi

# 共通ルール（CLAUDE.md）のシンボリックリンク。Codex の AGENTS.md も同じファイルを指す
link_agent_rules() {
    local target="$1" label="$2"
    if [ -f "$target" ] && [ ! -L "$target" ]; then
        mv "$target" "$target.backup"
        echo "[backup] $label"
    fi
    ln -sf "$DOTFILES_DIR/claude/CLAUDE.md" "$target"
    echo "[done] $label linked"
}

# skills はスキル単位でシンボリックリンク（スキル置き場には Herdr・Orca 等が管理するスキルも同居するため）
# Claude Code（~/.claude/skills）と Codex（~/.codex/skills）で同じスキルを使う
link_agent_skills() {
    local skills_dir="$1" label="$2"
    mkdir -p "$skills_dir"
    for skill in "$DOTFILES_DIR"/claude/skills/*/; do
        [ -d "$skill" ] || continue
        name="$(basename "$skill")"
        if [ -d "$skills_dir/$name" ] && [ ! -L "$skills_dir/$name" ]; then
            mv "$skills_dir/$name" "$skills_dir/$name.backup"
            echo "[backup] $label skill $name"
        fi
        ln -sfn "${skill%/}" "$skills_dir/$name"
        echo "[done] $label skill $name linked"
    done
}

link_agent_rules "$CLAUDE_DIR/CLAUDE.md" "claude CLAUDE.md"
link_agent_skills "$CLAUDE_DIR/skills" "claude"

# settings.json のシンボリックリンク
mkdir -p "$CLAUDE_CONFIG_DIR"

if [ -f "$CLAUDE_CONFIG_DIR/settings.json" ] && [ ! -L "$CLAUDE_CONFIG_DIR/settings.json" ]; then
    mv "$CLAUDE_CONFIG_DIR/settings.json" "$CLAUDE_CONFIG_DIR/settings.json.backup"
    echo "[backup] claude settings.json"
fi

if [ -f "$DOTFILES_DIR/claude/settings.json" ]; then
    ln -sf "$DOTFILES_DIR/claude/settings.json" "$CLAUDE_CONFIG_DIR/settings.json"
    echo "[done] claude settings.json linked"
fi

# -----------------------------------------------------------------------------
# Codex のシンボリックリンク（スキルと共通ルールは Claude Code と共有）
# -----------------------------------------------------------------------------
CODEX_DIR="$HOME/.codex"

mkdir -p "$CODEX_DIR"
link_agent_rules "$CODEX_DIR/AGENTS.md" "codex AGENTS.md"
link_agent_skills "$CODEX_DIR/skills" "codex"

# -----------------------------------------------------------------------------
# bat のシンボリックリンク
# -----------------------------------------------------------------------------
BAT_CONFIG_DIR="$HOME/.config/bat"

mkdir -p "$BAT_CONFIG_DIR"

if [ -f "$BAT_CONFIG_DIR/config" ] && [ ! -L "$BAT_CONFIG_DIR/config" ]; then
    mv "$BAT_CONFIG_DIR/config" "$BAT_CONFIG_DIR/config.backup"
    echo "[backup] bat config"
fi

if [ -f "$DOTFILES_DIR/bat/config" ]; then
    ln -sf "$DOTFILES_DIR/bat/config" "$BAT_CONFIG_DIR/config"
    echo "[done] bat linked"
else
    echo "[warn] bat config not found in dotfiles, skipping..."
fi

echo ""
echo "=== setup complete! ==="
echo ""
echo "Run 'source ~/.zshrc' or restart terminal"
