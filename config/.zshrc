# ============================================================================
#  .zshrc portátil — Spaceship + Oh My Zsh + Zinit
#  Funciona igual em macOS, Linux e WSL.
#  Gerado a partir do setup original. Caminhos pessoais ficam em ~/.zshrc.local
# ============================================================================

# --- Oh My Zsh -------------------------------------------------------------
export ZSH="$HOME/.oh-my-zsh"

ZSH_THEME="spaceship"

plugins=(git)

source $ZSH/oh-my-zsh.sh

# --- Zinit (instala-se sozinho no primeiro start) --------------------------
if [[ ! -f $HOME/.local/share/zinit/zinit.git/zinit.zsh ]]; then
    print -P "%F{33} %F{220}Instalando %F{33}Zinit (gerenciador de plugins)…%f"
    command mkdir -p "$HOME/.local/share/zinit" && command chmod g-rwX "$HOME/.local/share/zinit"
    command git clone https://github.com/zdharma-continuum/zinit "$HOME/.local/share/zinit/zinit.git" && \
        print -P "%F{33} %F{34}Instalação concluída.%f%b" || \
        print -P "%F{160} Falha no clone.%f%b"
fi

source "$HOME/.local/share/zinit/zinit.git/zinit.zsh"
autoload -Uz _zinit
(( ${+_comps} )) && _comps[zinit]=_zinit

# Annexes do Zinit
zinit light-mode for \
    zdharma-continuum/zinit-annex-as-monitor \
    zdharma-continuum/zinit-annex-bin-gem-node \
    zdharma-continuum/zinit-annex-patch-dl \
    zdharma-continuum/zinit-annex-rust

# Plugins de visual e autocomplete (syntax highlight, sugestão em cinza, completions)
zinit light zdharma-continuum/fast-syntax-highlighting
zinit light zsh-users/zsh-autosuggestions
zinit light zsh-users/zsh-completions

# --- Spaceship prompt ------------------------------------------------------
SPACESHIP_PROMPT_ORDER=(
  time          # Hora
  user          # Usuário
  dir           # Diretório atual
  host          # Hostname
  node          # Node.js
  git           # Git (branch + status)
  hg            # Mercurial
  exec_time     # Tempo de execução
  line_sep      # Quebra de linha
  jobs          # Jobs em background
  exit_code     # Código de saída
  char          # Caractere do prompt
)
SPACESHIP_USER_SHOW=always
SPACESHIP_PROMPT_ADD_NEWLINE=false
SPACESHIP_CHAR_SYMBOL="❯"
SPACESHIP_CHAR_SUFFIX=" "

# --- Configurações pessoais (PATH, JAVA_HOME, SDKs etc.) -------------------
# Tudo que é específico da sua máquina mora aqui e NÃO vai pro git.
[ -f "$HOME/.zshrc.local" ] && source "$HOME/.zshrc.local"
