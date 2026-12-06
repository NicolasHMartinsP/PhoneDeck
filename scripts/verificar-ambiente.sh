#!/usr/bin/env bash
# verificar-ambiente.sh — confere se o ambiente do PhoneDeck está pronto.
# Não muda nada no sistema; só olha. Cole a saída na issue se algo falhar.
set -uo pipefail

ok=0; falhou=0
check() {  # check "descrição" comando...
  local desc="$1"; shift
  if "$@" &>/dev/null; then printf '  ✅ %s\n' "$desc"; ok=$((ok+1))
  else printf '  ❌ %s\n' "$desc"; falhou=$((falhou+1)); fi
}
versao() { "$@" 2>/dev/null | head -n1; }

echo "== Ferramentas"
for c in python uv git gh node pnpm wpctl pw-play pactl; do
  check "$c  $(versao "$c" --version)" command -v "$c"
done
check "Python 3.12 ou mais novo" python -c 'import sys; sys.exit(sys.version_info < (3, 12))'
check "gh logado no GitHub" gh auth status

echo "== Sistema"
check "sessão Wayland (XDG_SESSION_TYPE=${XDG_SESSION_TYPE:-?})" test "${XDG_SESSION_TYPE:-}" = wayland
check "KDE Plasma (XDG_CURRENT_DESKTOP=${XDG_CURRENT_DESKTOP:-?})" grep -q KDE <<<"${XDG_CURRENT_DESKTOP:-}"
check "/dev/uinput com permissão de escrita" test -w /dev/uinput
check "usuário no grupo uinput" grep -qw uinput <<<"$(id -nG)"
check "PipeWire respondendo (wpctl status)" wpctl status

echo "== Projeto"
raiz="$(cd "$(dirname "$0")/.." && pwd)"
check "agente instala e roda (uv run deck --help)" bash -c "cd '$raiz/agent' && uv run --quiet deck --help"

echo "== Android (Etapa 3, opcional agora)"
if command -v adb &>/dev/null && adb devices | grep -q 'device$'; then
  printf '  ✅ celular via adb: %s\n' "$(adb shell getprop ro.product.model 2>/dev/null | tr -d '\r')"
else
  printf '  ⚪ nenhum celular via adb (normal até a Etapa 3)\n'
fi

echo
echo "Resultado: $ok ok, $falhou faltando."
if [[ $falhou -eq 0 ]]; then echo "Tudo pronto! 🚀"; else echo "Veja docs/guia/00-ambiente.md para corrigir os itens ❌."; fi
