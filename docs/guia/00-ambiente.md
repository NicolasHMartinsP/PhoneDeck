# Guia 00: Montando o ambiente (CachyOS + KDE)

Tempo estimado: 20 a 40 minutos. O Android Studio só entra na Etapa 3.

> Este guia é para o ambiente de **desenvolvimento** em CachyOS/Arch. Outras distros usam os mesmos programas com outro gerenciador de pacotes. O guia para desenvolver e testar no **Windows** entra na Etapa 2b.

## 1. Clonar e rodar o setup

```bash
git clone https://github.com/NicolasHMartinsP/PhoneDeck.git
cd PhoneDeck
less scripts/setup-cachyos.sh      # leia antes de rodar qualquer script com sudo!
./scripts/setup-cachyos.sh
```

O script pergunta antes de cada bloco:

| Bloco | O que faz | Para quê |
|---|---|---|
| 1 | `python`, `uv`, `nodejs`, `pnpm`, `github-cli`, `libpulse`, `qpwgraph`, `linux-api-headers` | Rodar o agente e o app, mexer no áudio, compilar o `evdev` |
| 2 | Grupo `uinput` + regra udev | O agente criar um teclado virtual **sem** poder ler o seu teclado |
| 3 | `gh auth login` | Ver e criar issues/PRs pelo terminal (os agentes também usam) |
| 4 *(Etapa 3)* | Android Studio, adb e variáveis do Android para o fish | Gerar o APK com o Tauri |

## 2. Depois do script

1. **Logout e login**, para o grupo `uinput` valer.
2. Rode a verificação e instale as dependências do agente:

```bash
./scripts/verificar-ambiente.sh
cd agent && uv sync && uv run deck --help
```

## 3. Editor e agentes

- Ao abrir a pasta, o VS Code ou o Antigravity sugerem as extensões do projeto (`.vscode/extensions.json`): Python, Ruff, TOML, ESLint e Prettier.
- **Claude Code:** rode `claude` na raiz do repositório e use `/inicio-sessao`.
- **Antigravity:** abra a pasta do repositório. O `AGENTS.md` é carregado sozinho; use `/inicio-sessao`.

## 4. Problemas comuns

| Sintoma | Causa provável | Solução |
|---|---|---|
| `uv sync` falha compilando `evdev` | Faltam headers do kernel ou gcc | `sudo pacman -S --needed base-devel linux-api-headers` |
| ❌ `/dev/uinput com permissão` | Ainda não fez logout | Logout/login; `ls -l /dev/uinput` deve mostrar o grupo `uinput` |
| `gh: not logged in` | Bloco 3 pulado | `gh auth login` |
| fish não vê alguma variável | Terminal aberto antes do setup | Abra um terminal novo |
