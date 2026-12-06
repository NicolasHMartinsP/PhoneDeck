# Áudio virtual: soundboard no Discord, WhatsApp e OBS

**Objetivo:** quando eu aperto um botão de som, ele toca **nas minhas caixas** e também **sai no meu microfone**, misturado com a minha voz, para quem está no Discord, no WhatsApp ou numa gravação do OBS.

## A ideia (PipeWire)

```
 Microfone real ──┐
                  ├──► [ deck_mix ] (sink virtual) ──monitor──► [ Deck Mic ] (fonte virtual)
 Sons do deck ────┘                                                  │
       │                                                             ├─► Discord: entrada = "Deck Mic"
       └──► caixas / fone (para você ouvir também)                   ├─► WhatsApp Web: microfone = "Deck Mic"
                                                                     └─► OBS: captura de áudio = "Deck Mic"
```

1. **`deck_mix`** é um *sink* (saída) virtual, como uma "mesa de som" invisível.
2. Um **loopback** joga o microfone real dentro do `deck_mix`.
3. O agente toca cada som **duas vezes**: uma no `deck_mix` e outra na sua saída normal.
4. **`Deck Mic`** é uma fonte (entrada) virtual criada a partir do *monitor* do `deck_mix`. Muitos apps escondem fontes do tipo "monitor", por isso o remapeamento para um microfone "de verdade".

O **WhatsApp** no Linux é o WhatsApp Web: escolha o microfone nas configurações de câmera e microfone do navegador.

## Caminhos de implementação (investigar na issue)

- **Rápido para testar:** `pactl load-module` (o `pipewire-pulse` entende os módulos clássicos do PulseAudio): `module-null-sink`, `module-loopback`, `module-remap-source`. Some no reboot, o que é ótimo para experimentar.
- **Permanente:** um arquivo de configuração do PipeWire em `~/.config/pipewire/pipewire.conf.d/`, ou o agente cria tudo ao iniciar e remove ao sair.

> ⚠️ Teste o volume do loopback antes de entrar numa call. Microfone em loopback com fone aberto pode dar microfonia.

Ferramentas úteis para enxergar o grafo de áudio: **qpwgraph** ou **Helvum** (`sudo pacman -S qpwgraph`), além de `wpctl status` e `pactl list short sinks`.
