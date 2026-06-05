# 🖥️ Terminal Setup

Setup de terminal customizado, reprodutível em **um comando**. Entrega prompt
[Spaceship](https://spaceship-prompt.sh/), syntax highlighting, sugestões por
histórico (texto cinza) e autocomplete colorido.

| Plataforma | Stack | Resultado |
|---|---|---|
| **macOS** | Zsh + Oh My Zsh + Zinit + Spaceship | ✅ idêntico |
| **Linux** (apt/dnf/pacman) | Zsh + Oh My Zsh + Zinit + Spaceship | ✅ idêntico |
| **WSL** (Windows) | igual ao Linux | ✅ idêntico |
| **Windows nativo** | PowerShell 7 + Oh My Posh + PSReadLine | ≈ aproximado |

---

## 🍎 macOS / 🐧 Linux / 🪟 WSL

Instalação em um comando:

```bash
git clone https://github.com/<user>/terminal-setup.git
cd terminal-setup
bash scripts/setup.sh
```

Ou direto, sem clonar:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/<user>/terminal-setup/main/scripts/setup.sh)
```

O script:
1. Detecta o SO e o gerenciador de pacotes (`brew`, `apt`, `dnf`, `pacman`).
2. Instala `zsh`, `git`, `curl`, Oh My Zsh, Zinit e Spaceship.
3. Instala a **MesloLGS Nerd Font**.
4. Copia o `.zshrc` portátil (faz backup do antigo) e cria `~/.zshrc.local`.
5. Define o `zsh` como shell padrão.

**Passos manuais (1 minuto):**
- Selecione a fonte **MesloLGS NF** nas preferências do seu app de terminal
  (iTerm2 / Terminal.app / GNOME Terminal). Sem isso os ícones viram quadradinhos.
- Ajuste `~/.zshrc.local` com seus PATHs pessoais (Java, Android SDK, etc.).

---

## 🪟 Windows nativo (PowerShell)

> Se você usa **WSL**, siga a seção de Linux acima — fica idêntico.
> Esta seção é só pro PowerShell nativo, onde o resultado é *aproximado*.

No PowerShell (de preferência **como Administrador**):

```powershell
git clone https://github.com/<user>/terminal-setup.git
cd terminal-setup
./scripts/setup.ps1
```

Ou direto:

```powershell
irm https://raw.githubusercontent.com/<user>/terminal-setup/main/scripts/setup.ps1 | iex
```

O script instala PowerShell 7, Windows Terminal, Oh My Posh, PSReadLine e
Terminal-Icons; aplica o tema `spaceship-like` e configura o `$PROFILE`.

**Passos manuais:**
- Use o perfil **PowerShell (pwsh 7)** no Windows Terminal.
- Settings → Appearance → Font face → **MesloLGM Nerd Font**.

---

## 📂 Estrutura

```
terminal-setup/
├── README.md
├── scripts/
│   ├── setup.sh        # macOS / Linux / WSL
│   └── setup.ps1       # Windows nativo
└── config/
    ├── .zshrc                  # config portátil (versionada)
    ├── .zshrc.local.example    # PATHs pessoais (copie p/ ~/.zshrc.local)
    └── spaceship-like.omp.json # tema do Oh My Posh (Windows)
```

## ❓ FAQ

**Por que `~/.zshrc.local`?** Para separar o que é portátil (vai pro git e serve
pra todo mundo) do que é específico da sua máquina (Java, SDKs, caminhos com seu
usuário). Assim o repo funciona pra qualquer pessoa.

**Por que o Windows nativo é "aproximado"?** Zsh, Oh My Zsh e Spaceship não rodam
no PowerShell. O Oh My Posh recria um prompt visualmente parecido, mas é uma
recriação — não o Spaceship real. Para resultado idêntico no Windows, use WSL.

## 📄 Licença

MIT — use, copie e compartilhe à vontade.
