#!/usr/bin/env bash
# ============================================================================
#  setup.sh — reproduz o terminal customizado (Spaceship + Oh My Zsh + Zinit)
#  Plataformas: macOS, Linux (apt/dnf/pacman) e WSL.
#
#  Uso:
#     ./setup.sh
#  ou direto do GitHub:
#     bash <(curl -fsSL https://raw.githubusercontent.com/<user>/<repo>/main/scripts/setup.sh)
# ============================================================================
set -euo pipefail

# --- Helpers ---------------------------------------------------------------
RESET=$'\033[0m'; BOLD=$'\033[1m'; BLUE=$'\033[34m'; GREEN=$'\033[32m'; YEL=$'\033[33m'; RED=$'\033[31m'
info()  { printf "%s\n" "${BLUE}${BOLD}==>${RESET} $*"; }
ok()    { printf "%s\n" "${GREEN}  ✓${RESET} $*"; }
warn()  { printf "%s\n" "${YEL}  !${RESET} $*"; }
err()   { printf "%s\n" "${RED}  ✗${RESET} $*" >&2; }
have()  { command -v "$1" >/dev/null 2>&1; }

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

# --- Detecta SO e gerenciador de pacotes -----------------------------------
OS="unknown"; PM=""
case "$(uname -s)" in
  Darwin) OS="macos" ;;
  Linux)
    OS="linux"
    grep -qi microsoft /proc/version 2>/dev/null && OS="wsl"
    ;;
esac

detect_pm() {
  if [ "$OS" = "macos" ]; then PM="brew"; return; fi
  if have apt-get; then PM="apt"; elif have dnf; then PM="dnf"; \
  elif have pacman; then PM="pacman"; else PM=""; fi
}
detect_pm

info "Sistema detectado: ${BOLD}${OS}${RESET} (gerenciador: ${PM:-nenhum})"

# --- Instala dependências base (zsh, git, curl) ----------------------------
pkg_install() {
  case "$PM" in
    brew)   brew install "$@" ;;
    apt)    sudo apt-get update -qq && sudo apt-get install -y "$@" ;;
    dnf)    sudo dnf install -y "$@" ;;
    pacman) sudo pacman -Sy --noconfirm "$@" ;;
    *)      err "Sem gerenciador de pacotes suportado. Instale manualmente: $*"; return 1 ;;
  esac
}

# Homebrew no macOS, se faltar
if [ "$OS" = "macos" ] && ! have brew; then
  info "Instalando Homebrew…"
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  # garante o brew no PATH desta sessão (Apple Silicon e Intel)
  [ -x /opt/homebrew/bin/brew ] && eval "$(/opt/homebrew/bin/brew shellenv)"
  [ -x /usr/local/bin/brew ]    && eval "$(/usr/local/bin/brew shellenv)"
fi

info "Instalando dependências base (zsh, git, curl)…"
for dep in zsh git curl; do
  if have "$dep"; then ok "$dep já instalado"; else pkg_install "$dep" && ok "$dep instalado"; fi
done

# --- Oh My Zsh -------------------------------------------------------------
if [ -d "$HOME/.oh-my-zsh" ]; then
  ok "Oh My Zsh já presente"
else
  info "Instalando Oh My Zsh…"
  RUNZSH=no KEEP_ZSHRC=yes CHSH=no \
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
  ok "Oh My Zsh instalado"
fi

ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

# --- Spaceship prompt ------------------------------------------------------
SPACESHIP_DIR="$ZSH_CUSTOM/themes/spaceship-prompt"
if [ -d "$SPACESHIP_DIR" ]; then
  ok "Spaceship já presente"
else
  info "Instalando Spaceship prompt…"
  git clone --depth=1 https://github.com/spaceship-prompt/spaceship-prompt.git "$SPACESHIP_DIR"
  ln -sf "$SPACESHIP_DIR/spaceship.zsh-theme" "$ZSH_CUSTOM/themes/spaceship.zsh-theme"
  ok "Spaceship instalado"
fi
# (fast-syntax-highlighting, autosuggestions e completions são instalados pelo
#  próprio Zinit no primeiro start do zsh, via .zshrc — nada a fazer aqui.)

# --- Nerd Font (Meslo) -----------------------------------------------------
install_font() {
  info "Instalando Nerd Font (MesloLGS NF)…"
  if [ "$OS" = "macos" ]; then
    brew install --cask font-meslo-lg-nerd-font 2>/dev/null && { ok "Fonte instalada via Homebrew"; return; }
  fi
  # Linux/WSL: baixa o MesloLGS NF (fonte canônica, hospedada pelo Powerlevel10k)
  # URL usa %20; arquivo local usa espaço.
  local fdir="$HOME/.local/share/fonts"
  mkdir -p "$fdir"
  local base="https://github.com/romkatv/powerlevel10k-media/raw/master"
  local variant
  for variant in "Regular" "Bold" "Italic" "Bold Italic"; do
    local url_name="MesloLGS%20NF%20${variant// /%20}.ttf"
    local file_name="MesloLGS NF ${variant}.ttf"
    curl -fsSL "$base/$url_name" -o "$fdir/$file_name" || warn "Não baixou $file_name"
  done
  have fc-cache && fc-cache -f "$fdir" >/dev/null 2>&1 || true
  ok "Fonte instalada em $fdir"
}
install_font || warn "Falha ao instalar a fonte — instale uma Nerd Font manualmente."

# --- Copia configs ---------------------------------------------------------
backup() { [ -e "$1" ] && cp "$1" "$1.backup.$(date +%Y%m%d%H%M%S 2>/dev/null || echo bak)" && warn "Backup: $1.backup.*"; }

info "Instalando ~/.zshrc…"
backup "$HOME/.zshrc"
cp "$REPO_DIR/config/.zshrc" "$HOME/.zshrc"
ok "~/.zshrc instalado"

if [ ! -f "$HOME/.zshrc.local" ]; then
  cp "$REPO_DIR/config/.zshrc.local.example" "$HOME/.zshrc.local"
  ok "~/.zshrc.local criado a partir do exemplo (ajuste seus PATHs aí)"
else
  ok "~/.zshrc.local já existe (mantido)"
fi

# --- Define zsh como shell padrão ------------------------------------------
if [ "${SHELL:-}" != "$(command -v zsh)" ]; then
  info "Definindo zsh como shell padrão…"
  if chsh -s "$(command -v zsh)" 2>/dev/null; then
    ok "Shell padrão alterado para zsh (efetivo no próximo login)"
  else
    warn "Não consegui rodar chsh. Rode manualmente: chsh -s \"$(command -v zsh)\""
  fi
else
  ok "zsh já é o shell padrão"
fi

# --- Final -----------------------------------------------------------------
printf "\n%s\n" "${GREEN}${BOLD}Pronto!${RESET}"
echo "Passos finais:"
echo "  1) Abra um novo terminal (ou rode: exec zsh) — o Zinit baixa os plugins no 1º start."
echo "  2) Selecione a fonte ${BOLD}MesloLGS NF${RESET} nas preferências do seu app de terminal"
echo "     (iTerm2 / Terminal / GNOME Terminal / Windows Terminal) para os ícones renderizarem."
echo "  3) Edite ~/.zshrc.local com seus PATHs pessoais, se precisar."
