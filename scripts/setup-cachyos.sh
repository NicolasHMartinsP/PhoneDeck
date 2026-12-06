#!/usr/bin/env bash
# =============================================================================
#  setup-cachyos.sh — prepara o ambiente de desenvolvimento do PhoneDeck
#  Para: CachyOS / Arch Linux com KDE Plasma (Wayland). Cada bloco pergunta antes.
#
#    1. Pacotes (pacman): Python, uv, Node, pnpm, gh, ferramentas de áudio
#    2. Permissão SEGURA para o teclado virtual (/dev/uinput)
#    3. Login no GitHub CLI
#    4. (Etapa 3) Android Studio, adb e variáveis do Android
#
#  Leia antes de rodar. Usa sudo nos blocos 1, 2 e 4.
# =============================================================================
set -euo pipefail

verde()    { printf '\033[1;32m%s\033[0m\n' "$*"; }
amarelo()  { printf '\033[1;33m%s\033[0m\n' "$*"; }
passo()    { echo; verde "==> $*"; }
pergunta() { read -rp "$1 [S/n] " r; [[ -z "$r" || "$r" =~ ^[sSyY]$ ]]; }

[[ $EUID -eq 0 ]] && { echo "Rode como seu usuário normal (o script chama sudo quando precisa)."; exit 1; }
command -v pacman >/dev/null || { echo "Este script é para CachyOS/Arch (pacman)."; exit 1; }

# ----------------------------------------------------------------- 1. pacman ---
PACOTES=(
  base-devel git github-cli linux-api-headers   # básico; headers para compilar o evdev
  python uv                                     # agente
  nodejs pnpm                                   # app React/TS (Etapa 3)
  libpulse wireplumber pipewire-audio qpwgraph  # pactl, wpctl, pw-play e visualizador
)
passo "1/4 Pacotes do sistema"
printf '   %s\n' "${PACOTES[@]}"
if pergunta "Instalar/atualizar esses pacotes com pacman?"; then
  sudo pacman -S --needed "${PACOTES[@]}"
fi

# ----------------------------------------------------------------- 2. uinput ---
passo "2/4 Permissão para o teclado virtual (/dev/uinput)"
cat <<'TXT'
   O agente cria um teclado virtual para enviar atalhos (Ctrl+C, Alt+Tab...).
   Em vez de te colocar no grupo 'input' (que permitiria LER todos os teclados,
   ou seja, capturar o que você digita), criamos um grupo 'uinput' que só pode
   CRIAR dispositivos virtuais. Menos permissão = mais seguro.
TXT
if pergunta "Configurar grupo 'uinput' + regra udev?"; then
  sudo groupadd -f uinput
  sudo usermod -aG uinput "$USER"
  echo 'KERNEL=="uinput", GROUP="uinput", MODE="0660", OPTIONS+="static_node=uinput"' \
    | sudo tee /etc/udev/rules.d/60-phonedeck-uinput.rules >/dev/null
  echo uinput | sudo tee /etc/modules-load.d/phonedeck-uinput.conf >/dev/null
  sudo modprobe uinput
  sudo udevadm control --reload-rules
  sudo udevadm trigger --name-match=uinput || true
  amarelo "Faça logout/login (ou reinicie) para o grupo 'uinput' valer."
fi

# --------------------------------------------------------------- 3. GitHub ---
passo "3/4 GitHub CLI (issues e PRs pelo terminal)"
if command -v gh >/dev/null; then
  if gh auth status &>/dev/null; then
    echo "Já logado no GitHub."
  elif pergunta "Fazer login no GitHub agora (gh auth login)?"; then
    gh auth login
  fi
fi

# --------------------------------------------------------- 4. Android (Etapa 3) ---
passo "4/4 Android (só necessário na Etapa 3, pode pular agora)"
if pergunta "Configurar Android Studio, adb e variáveis do Android agora?"; then
  sudo pacman -S --needed android-tools
  if [[ ! -d /opt/android-studio ]]; then
    AUR=""
    command -v paru >/dev/null && AUR=paru
    [[ -z "$AUR" ]] && command -v yay >/dev/null && AUR=yay
    if [[ -n "$AUR" ]]; then "$AUR" -S --needed android-studio
    else amarelo "Instale o Android Studio pelo AUR (paru -S android-studio)."; fi
  fi
  FISH_CONF="$HOME/.config/fish/conf.d/phonedeck-android.fish"
  mkdir -p "$(dirname "$FISH_CONF")"
  cat > "$FISH_CONF" <<'FISH'
# PhoneDeck: ambiente Android para o Tauri
set -gx JAVA_HOME /opt/android-studio/jbr
set -gx ANDROID_HOME $HOME/Android/Sdk
if test -d $ANDROID_HOME/ndk
    set -gx NDK_HOME $ANDROID_HOME/ndk/(ls -1 $ANDROID_HOME/ndk | sort -V | tail -n1)
end
fish_add_path -g $ANDROID_HOME/platform-tools
FISH
  echo "Criado: $FISH_CONF"
  amarelo "No Android Studio → SDK Manager, instale: Platform-Tools, Build-Tools, Command-line Tools e NDK."
  amarelo "O Rust (rustup) também é exigido pelo Tauri; ele entra na issue da Etapa 3."
fi

echo
verde "Pronto! Próximos passos:"
cat <<'TXT'
  1. Logout/login (grupo uinput).
  2. ./scripts/verificar-ambiente.sh
  3. cd agent && uv sync && uv run deck --help
TXT
