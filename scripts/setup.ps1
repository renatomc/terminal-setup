<#
================================================================================
  setup.ps1 — reproduz (aproximadamente) o terminal customizado no Windows nativo
  Stack equivalente: PowerShell 7 + Oh My Posh + PSReadLine + Terminal-Icons
  Tema "spaceship-like" imita a aparência do Spaceship do macOS/Linux.

  Uso (rode no PowerShell, de preferência como Administrador para os installs):
     ./setup.ps1
  ou direto do GitHub:
     irm https://raw.githubusercontent.com/<user>/<repo>/main/scripts/setup.ps1 | iex
================================================================================
#>
$ErrorActionPreference = "Stop"

function Info($m) { Write-Host "==> $m" -ForegroundColor Blue }
function Ok($m)   { Write-Host "  + $m" -ForegroundColor Green }
function Warn($m) { Write-Host "  ! $m" -ForegroundColor Yellow }

$RepoDir = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)

# --- Verifica winget --------------------------------------------------------
if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
  Warn "winget não encontrado. Atualize o 'App Installer' pela Microsoft Store e rode de novo."
  return
}

function Winget-Install($id) {
  $installed = winget list --id $id -e 2>$null | Select-String $id
  if ($installed) { Ok "$id já instalado" }
  else {
    Info "Instalando $id…"
    winget install --id $id -e --accept-source-agreements --accept-package-agreements
    Ok "$id instalado"
  }
}

# --- Instala ferramentas ----------------------------------------------------
Winget-Install "Microsoft.PowerShell"          # PowerShell 7
Winget-Install "Microsoft.WindowsTerminal"     # Windows Terminal
Winget-Install "JanDeDobbeleer.OhMyPosh"       # prompt (equivalente ao Spaceship)

# Recarrega PATH para enxergar o oh-my-posh recém-instalado
$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" +
            [System.Environment]::GetEnvironmentVariable("Path","User")

# --- Módulos do PowerShell --------------------------------------------------
Info "Instalando módulos (PSReadLine, Terminal-Icons)…"
if (-not (Get-Module -ListAvailable -Name PSReadLine | Where-Object { $_.Version -ge [version]"2.2.0" })) {
  Install-Module PSReadLine -Force -SkipPublisherCheck -Scope CurrentUser
}
if (-not (Get-Module -ListAvailable -Name Terminal-Icons)) {
  Install-Module Terminal-Icons -Repository PSGallery -Force -Scope CurrentUser
}
Ok "Módulos prontos"

# --- Nerd Font --------------------------------------------------------------
Info "Instalando Nerd Font (Meslo)…"
try { oh-my-posh font install meslo; Ok "Fonte Meslo instalada" }
catch { Warn "Não consegui instalar a fonte automaticamente. Rode: oh-my-posh font install meslo" }

# --- Copia o tema -----------------------------------------------------------
$ThemeDst = Join-Path $env:POSH_THEMES_PATH "spaceship-like.omp.json"
if (-not $env:POSH_THEMES_PATH) { $ThemeDst = Join-Path $HOME ".spaceship-like.omp.json" }
Copy-Item (Join-Path $RepoDir "config\spaceship-like.omp.json") $ThemeDst -Force
Ok "Tema copiado para $ThemeDst"

# --- Configura o $PROFILE (equivalente ao .zshrc) ---------------------------
$ProfileDir = Split-Path -Parent $PROFILE
if (-not (Test-Path $ProfileDir)) { New-Item -ItemType Directory -Path $ProfileDir -Force | Out-Null }

if (Test-Path $PROFILE) {
  Copy-Item $PROFILE "$PROFILE.backup.$(Get-Date -Format yyyyMMddHHmmss)" -Force
  Warn "Backup do profile antigo criado"
}

$ProfileContent = @"
# === Terminal customizado (gerado por setup.ps1) ===========================
# Prompt estilo Spaceship via Oh My Posh
oh-my-posh init pwsh --config "$ThemeDst" | Invoke-Expression

# Ícones de arquivo no ls/dir
Import-Module Terminal-Icons

# Sugestão em cinza pelo histórico (equivale ao zsh-autosuggestions)
Set-PSReadLineOption -PredictionSource History
Set-PSReadLineOption -PredictionViewStyle InlineView
Set-PSReadLineOption -Colors @{ InlinePrediction = '#888888' }

# Aceitar sugestão com seta para a direita (parecido com o zsh)
Set-PSReadLineKeyHandler -Key RightArrow -Function AcceptSuggestion
"@

Set-Content -Path $PROFILE -Value $ProfileContent -Encoding UTF8
Ok "`$PROFILE configurado em $PROFILE"

# --- Final ------------------------------------------------------------------
Write-Host ""
Write-Host "Pronto!" -ForegroundColor Green
Write-Host "Passos finais:"
Write-Host "  1) Abra o Windows Terminal usando o perfil 'PowerShell' (pwsh, o 7)."
Write-Host "  2) Settings -> Defaults -> Appearance -> Font face -> 'MesloLGM Nerd Font'."
Write-Host "  3) Abra uma nova aba para carregar o prompt."
