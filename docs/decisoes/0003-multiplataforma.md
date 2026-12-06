# 0003 · Agente multiplataforma (Linux e Windows) com portas e adaptadores

- **Data:** 2026-12-06
- **Status:** aceita

## Contexto
Quero usar o PhoneDeck no Linux e no Windows, e que outras pessoas também possam usar. A primeira versão da documentação estava amarrada ao meu ambiente (CachyOS, KDE, Wayland). Cada sistema faz as mesmas coisas de jeitos muito diferentes: simular teclas, controlar volume, trocar de área de trabalho e listar apps (veja `docs/plataformas.md`).

## Opções consideradas
1. **Só Linux:** mais simples, mas não atende o meu uso nem o de outras pessoas.
2. **`if sys.platform == ...` espalhado pelo código:** rápido no começo, mas vira bagunça e fica impossível de testar.
3. **Portas e adaptadores (arquitetura hexagonal):** o núcleo conhece só contratos (`typing.Protocol`); cada sistema tem seus adaptadores, escolhidos ao iniciar.

## Decisão
Opção 3.
- Núcleo sem nenhum código específico de sistema.
- Adaptadores em `adaptadores/linux/`, `adaptadores/windows/` e `adaptadores/comum/`.
- Dependências específicas com marcadores de ambiente (`; sys_platform == 'linux'`).
- **Capacidades:** o que não existe num sistema aparece desativado no celular, com o motivo.
- Ordem: Linux primeiro; Windows num milestone próprio depois do agente servidor (Etapa 2b).
- Escolhas por sistema: `pactl` no lugar de `wpctl` (funciona com PipeWire e PulseAudio); `sounddevice` para sons nos dois sistemas; `platformdirs` para a pasta de config.

## Consequências
- ✅ O app do celular e o protocolo não mudam entre sistemas.
- ✅ Testes do núcleo usam adaptadores falsos e rodam em qualquer máquina; a CI pode rodar em Linux e Windows.
- ✅ Suportar um ambiente novo (GNOME, Hyprland…) é escrever um adaptador, uma boa porta de entrada para contribuições.
- ⚠️ Mais arquivos e uma camada a mais de abstração.
- ⚠️ No Windows, o microfone virtual depende de driver de terceiros e "ir para a área N" fica indisponível.
