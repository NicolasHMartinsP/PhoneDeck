#!/usr/bin/env bash
# =============================================================================
#  instalar-mc.sh — Servidor Minecraft (Paper) 24/7 no Android via Termux
#  Feito para o Galaxy A16 5G, mas funciona em qualquer Android ARM64.
#
#  Uso (dentro do Termux):
#     bash instalar-mc.sh                 # instala / atualiza
#     bash instalar-mc.sh --geyser        # + Geyser/Floodgate (amigos no Bedrock)
#     bash instalar-mc.sh --sem-chunky    # não baixa o Chunky
#     MC_RAM=2048 bash instalar-mc.sh     # força o heap do Java (em MB)
#     MC_VERSAO=26.3 bash instalar-mc.sh  # força a versão do Minecraft
#
#  Depois:  mc start | stop | restart | console | status | backup | update | rcon
# =============================================================================
set -euo pipefail

# ----------------------------------------------------------------- config ---
MC_DIR="${MC_DIR:-$HOME/minecraft}"
BACKUP_DIR="${BACKUP_DIR:-$HOME/mc-backups}"
CONF="$MC_DIR/.instalador.conf"
QUER_GEYSER=0
QUER_CHUNKY=1

for arg in "$@"; do
  case "$arg" in
    --geyser)      QUER_GEYSER=1 ;;
    --sem-chunky)  QUER_CHUNKY=0 ;;
    -h|--help)     sed -n '2,15p' "$0"; exit 0 ;;
    *) echo "Opção desconhecida: $arg"; exit 1 ;;
  esac
done

verde() { printf '\033[1;32m%s\033[0m\n' "$*"; }
amarelo() { printf '\033[1;33m%s\033[0m\n' "$*"; }
vermelho() { printf '\033[1;31m%s\033[0m\n' "$*" >&2; }
passo() { echo; verde "==> $*"; }

# ------------------------------------------------------------ verificações ---
if [[ "${PREFIX:-}" != *com.termux* ]]; then
  vermelho "Este script deve rodar dentro do Termux (instale pelo F-Droid)."
  exit 1
fi
if [[ "$(uname -m)" != "aarch64" ]]; then
  amarelo "Aviso: arquitetura $(uname -m). O Java 25 do Termux só é confiável em aarch64."
fi

mkdir -p "$MC_DIR" "$BACKUP_DIR"
# shellcheck disable=SC1090
[[ -f "$CONF" ]] && source "$CONF"

# ------------------------------------------------------------- pacotes ---
passo "Atualizando pacotes e instalando Java 25, jq, tmux..."
yes | pkg update -y >/dev/null 2>&1 || true
pkg install -y openjdk-25 jq curl tmux coreutils >/dev/null
java -version 2>&1 | head -n1

# ------------------------------------------------------ perguntas (1ª vez) ---
if [[ -z "${CONTATO:-}" ]]; then
  echo
  echo "A API de downloads do PaperMC exige um contato (e-mail ou URL) no User-Agent."
  read -rp "Seu e-mail ou URL de contato: " CONTATO
  [[ -z "$CONTATO" ]] && { vermelho "Contato é obrigatório pela PaperMC."; exit 1; }
fi
UA="a16-mc-termux/1.0 ($CONTATO)"

if [[ ! -f "$MC_DIR/eula.txt" ]] || ! grep -q 'eula=true' "$MC_DIR/eula.txt"; then
  echo
  echo "Para rodar o servidor você precisa aceitar a EULA do Minecraft:"
  echo "  https://aka.ms/MinecraftEULA"
  read -rp "Você leu e aceita a EULA? [s/N] " r
  [[ "$r" =~ ^[sSyY]$ ]] || { vermelho "Sem aceitar a EULA o servidor não inicia."; exit 1; }
  echo "eula=true" > "$MC_DIR/eula.txt"
fi

# --------------------------------------------------------- RAM automática ---
mem_total_mb=$(( $(awk '/MemTotal/ {print $2}' /proc/meminfo) / 1024 ))
if [[ -z "${MC_RAM:-}" ]]; then
  if   (( mem_total_mb < 5000 )); then MC_RAM=1536   # aparelho de 4 GB
  elif (( mem_total_mb < 7000 )); then MC_RAM=2560   # 6 GB
  else                                 MC_RAM=3584   # 8 GB
  fi
fi
passo "RAM do aparelho: ${mem_total_mb} MB  →  heap do servidor: ${MC_RAM} MB"
(( mem_total_mb < 5000 )) && amarelo "Aparelho de 4 GB: pense em até ~4 jogadores e distância de visão curta."

# ------------------------------------------------------- baixar o Paper ---
api="https://fill.papermc.io/v3/projects/paper"
jget() { curl -fsSL -H "User-Agent: $UA" "$1"; }

passo "Procurando a última versão estável do Paper..."
if [[ -n "${MC_VERSAO:-}" ]]; then
  versoes="$MC_VERSAO"
else
  versoes=$(jget "$api" | jq -r '.versions | to_entries[] | .value[]' | sort -V -r)
fi

versao="" ; url="" ; sha=""
for v in $versoes; do
  builds=$(jget "$api/versions/$v/builds" 2>/dev/null) || continue
  build_json=$(jq -c 'first(.[] | select(.channel == "STABLE" or .channel == "RECOMMENDED")) // empty' <<<"$builds")
  [[ -z "$build_json" ]] && continue
  versao="$v"
  build_id=$(jq -r '.id' <<<"$build_json")
  url=$(jq -r '.downloads."server:default".url' <<<"$build_json")
  sha=$(jq -r '.downloads."server:default".checksums.sha256 // empty' <<<"$build_json")
  break
done
[[ -z "$url" || "$url" == "null" ]] && { vermelho "Não achei build estável do Paper."; exit 1; }
echo "Paper $versao (build $build_id)"

jar="$MC_DIR/paper.jar"
if [[ -f "$jar" && -n "$sha" ]] && echo "$sha  $jar" | sha256sum -c --status 2>/dev/null; then
  echo "paper.jar já está nessa versão."
else
  [[ -f "$jar" ]] && cp "$jar" "$jar.anterior"
  curl -fL --progress-bar -H "User-Agent: $UA" -o "$jar.tmp" "$url"
  if [[ -n "$sha" ]]; then
    echo "$sha  $jar.tmp" | sha256sum -c --status || { vermelho "Checksum não confere!"; rm -f "$jar.tmp"; exit 1; }
    echo "Checksum SHA-256 OK."
  fi
  mv "$jar.tmp" "$jar"
fi

# ---------------------------------------------------- server.properties ---
passo "Ajustando server.properties para celular..."
props="$MC_DIR/server.properties"
touch "$props"
set_prop() {  # set_prop chave valor  (só define se a chave ainda não existir)
  grep -q "^$1=" "$props" || echo "$1=$2" >> "$props"
}
[[ -z "${RCON_SENHA:-}" ]] && RCON_SENHA=$(head -c 32 /dev/urandom | base64 | tr -dc 'A-Za-z0-9' | head -c 20)
set_prop motd "Servidor no A16 \\u00a7a24/7"
set_prop view-distance 6
set_prop simulation-distance 4
set_prop max-players 8
set_prop sync-chunk-writes false
set_prop network-compression-threshold 256
set_prop enable-rcon true
set_prop rcon.port 25575
set_prop rcon.password "$RCON_SENHA"
set_prop spawn-protection 0

# ------------------------------------------------------- plugins opcionais ---
mkdir -p "$MC_DIR/plugins"
baixar_plugin() {  # baixar_plugin nome url
  echo "  - $1"
  curl -fsSL -H "User-Agent: $UA" -o "$MC_DIR/plugins/$1.jar.tmp" "$2" \
    && mv "$MC_DIR/plugins/$1.jar.tmp" "$MC_DIR/plugins/$1.jar" \
    || { rm -f "$MC_DIR/plugins/$1.jar.tmp"; amarelo "    falhou ao baixar $1 (siga sem ele)"; }
}

if (( QUER_CHUNKY )); then
  passo "Baixando Chunky (pré-gerar o mapa)..."
  mr="https://api.modrinth.com/v2/project/chunky/version"
  q_loader='loaders=%5B%22paper%22%5D'
  chunky_url=$(jget "$mr?$q_loader&game_versions=%5B%22$versao%22%5D" 2>/dev/null \
               | jq -r '(.[0].files // []) | (map(select(.primary)) + .)[0].url // empty' 2>/dev/null || true)
  if [[ -z "$chunky_url" ]]; then
    amarelo "  Chunky ainda sem build marcada para $versao; usando a mais recente."
    chunky_url=$(jget "$mr?$q_loader" 2>/dev/null \
                 | jq -r '(.[0].files // []) | (map(select(.primary)) + .)[0].url // empty' 2>/dev/null || true)
  fi
  [[ -n "$chunky_url" ]] && baixar_plugin Chunky "$chunky_url" || amarelo "  Não achei o Chunky."
fi

if (( QUER_GEYSER )); then
  passo "Baixando Geyser + Floodgate (jogadores Bedrock)..."
  gm="https://download.geysermc.org/v2/projects"
  baixar_plugin Geyser-Spigot   "$gm/geyser/versions/latest/builds/latest/downloads/spigot"
  baixar_plugin floodgate-spigot "$gm/floodgate/versions/latest/builds/latest/downloads/spigot"
  amarelo "  Bedrock usa a porta UDP 19132. Geyser pode demorar uns dias para suportar versões novas."
fi

# ------------------------------------------------------------ salvar conf ---
cat > "$CONF" <<EOF
CONTATO="$CONTATO"
MC_RAM=$MC_RAM
RCON_SENHA="$RCON_SENHA"
EOF
chmod 600 "$CONF"

# ------------------------------------------------------------ comando mc ---
passo "Criando o comando 'mc'..."
cat > "$PREFIX/bin/mc" <<'MCEOF'
#!/usr/bin/env bash
# mc — controla o servidor Minecraft rodando no tmux
MC_DIR="${MC_DIR:-$HOME/minecraft}"
BACKUP_DIR="${BACKUP_DIR:-$HOME/mc-backups}"
MANTER_BACKUPS="${MANTER_BACKUPS:-7}"
SESSAO=mc
source "$MC_DIR/.instalador.conf"

rodando() { tmux has-session -t "$SESSAO" 2>/dev/null; }
enviar()  { tmux send-keys -t "$SESSAO" "$*" Enter; }

iniciar() {
  if rodando; then echo "Já está rodando. Use: mc console"; return; fi
  termux-wake-lock 2>/dev/null || true
  cd "$MC_DIR" || exit 1
  tmux new-session -d -s "$SESSAO" \
    "while true; do
       java -Xms512M -Xmx${MC_RAM}M -XX:+UseG1GC -XX:MaxGCPauseMillis=200 \
            -XX:+ParallelRefProcEnabled -XX:+DisableExplicitGC \
            -jar paper.jar --nogui;
       [ -f .parar ] && { rm -f .parar; break; };
       echo 'Servidor caiu; reiniciando em 10 s (Ctrl+C para cancelar)...'; sleep 10;
     done"
  echo "Servidor iniciando (heap ${MC_RAM} MB). Veja o log com: mc console"
}

parar() {
  rodando || { echo "Não está rodando."; return; }
  touch "$MC_DIR/.parar"
  enviar "stop"
  echo -n "Salvando e desligando"
  for _ in $(seq 1 60); do rodando || break; sleep 1; echo -n "."; done; echo
  rodando && tmux kill-session -t "$SESSAO"
  termux-wake-unlock 2>/dev/null || true
  echo "Parado."
}

backup() {
  mkdir -p "$BACKUP_DIR"
  arq="$BACKUP_DIR/mundo-$(date +%Y%m%d-%H%M).tar.gz"
  if rodando; then enviar "save-off"; enviar "save-all flush"; sleep 8; fi
  ( cd "$MC_DIR" && tar -czf "$arq" world world_nether world_the_end 2>/dev/null )
  rodando && enviar "save-on"
  ls -1t "$BACKUP_DIR"/mundo-*.tar.gz 2>/dev/null | tail -n +$((MANTER_BACKUPS+1)) | xargs -r rm -f
  echo "Backup: $arq ($(du -h "$arq" | cut -f1))"
}

case "${1:-}" in
  start)   iniciar ;;
  stop)    parar ;;
  restart) parar; sleep 2; iniciar ;;
  console) rodando && { echo "(saia sem desligar: Ctrl+B e depois D)"; sleep 1; tmux attach -t "$SESSAO"; } || echo "Não está rodando." ;;
  status)  rodando && echo "Rodando ✅" || echo "Parado ⛔"; ;;
  backup)  backup ;;
  cmd)     shift; rodando && enviar "$*" || echo "Não está rodando." ;;
  update)  bash "$MC_DIR/instalar-mc.sh" && echo "Rode 'mc restart' para aplicar." ;;
  rcon)    echo "RCON: porta 25575, senha: $RCON_SENHA  (NUNCA exponha essa porta na internet)" ;;
  *) echo "uso: mc {start|stop|restart|console|status|backup|cmd <comando>|update|rcon}" ;;
esac
MCEOF
chmod +x "$PREFIX/bin/mc"
if [[ -f "$0" && "$0" == *.sh ]]; then cp "$0" "$MC_DIR/instalar-mc.sh" 2>/dev/null || true; fi

# ---------------------------------------------------- iniciar no boot ---
passo "Configurando início automático (Termux:Boot)..."
mkdir -p "$HOME/.termux/boot"
cat > "$HOME/.termux/boot/10-minecraft.sh" <<'EOF'
#!/data/data/com.termux/files/usr/bin/sh
termux-wake-lock
sleep 20            # espera o Wi-Fi subir
mc start
EOF
chmod +x "$HOME/.termux/boot/10-minecraft.sh"

# ------------------------------------------------------------------ fim ---
ip_local=$(ip -4 addr show wlan0 2>/dev/null | awk '/inet /{print $2}' | cut -d/ -f1 || true)
echo
verde "Pronto! Paper $versao instalado em $MC_DIR"
cat <<EOF

  Iniciar agora ............ mc start
  Ver o console ............ mc console   (sair sem desligar: Ctrl+B, D)
  Pré-gerar o mapa ......... mc cmd "chunky radius 1500"  e depois  mc cmd "chunky start"
  Backup ................... mc backup

  Na sua rede, conecte em:   ${ip_local:-<IP do celular>}:25565

  Checklist para ficar 24/7 de verdade:
   1. Instale o app Termux:Boot (F-Droid) e abra-o uma vez.
   2. Config. > Apps > Termux > Bateria > "Sem restrições" (faça o mesmo no Termux:Boot).
   3. Config. > Bateria > Proteção da bateria > "Máxima" (para em 80%).
   4. Opções do desenvolvedor > desative as restrições de processos filhos, se existir.
   5. No roteador, reserve um IP fixo (DHCP) para o celular.
   6. Para amigos de fora: playit.gg (túnel) ou Tailscale. Nunca libere a porta 25575 (RCON).
EOF
