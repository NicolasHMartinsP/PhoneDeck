# Áudio virtual: soundboard no Discord, WhatsApp e OBS

**Objetivo:** quando eu aperto um botão de som, ele toca **nas minhas caixas** e também **sai no meu microfone**, misturado com a minha voz, para quem está no Discord, no WhatsApp ou numa gravação do OBS.

A ideia é a mesma nos dois sistemas; o que muda é quem fornece a "mesa de som" virtual.

## A ideia geral

```
 Microfone real ──┐
                  ├──► [ mesa virtual ] ──► [ microfone virtual ] ──► Discord / WhatsApp / OBS
 Sons do deck ────┘
       └──► caixas / fone (para você ouvir também)
```

O agente toca cada som **duas vezes**: uma na mesa virtual e outra na sua saída normal. A biblioteca `sounddevice` deixa escolher o dispositivo de saída, e o mesmo código serve para os dois sistemas.

## Linux (PipeWire ou PulseAudio): nativo

```
 Microfone real ──loopback──┐
                            ├──► [ deck_mix ] (sink virtual) ──monitor──► [ Deck Mic ] (fonte virtual)
 Sons do deck ──────────────┘
```

1. **`deck_mix`** é um *sink* (saída) virtual.
2. Um **loopback** joga o microfone real dentro do `deck_mix`.
3. **`Deck Mic`** é uma fonte (entrada) criada a partir do *monitor* do `deck_mix`. Muitos apps escondem fontes do tipo "monitor", por isso o remapeamento para um microfone "de verdade".

**Caminhos de implementação:**
- **Para testar:** `pactl load-module` com `module-null-sink`, `module-loopback` e `module-remap-source`. O PipeWire entende esses módulos clássicos do PulseAudio. Tudo some no reboot, o que é ótimo para experimentar.
- **No agente:** ele cria os módulos ao iniciar e remove ao sair.

Ferramentas para **ver** o grafo de áudio: `qpwgraph` ou Helvum, além de `pactl list short sinks` e `pactl list short sources`.

## Windows: precisa de driver de terceiros

O Windows não cria dispositivos de áudio virtuais sozinho. A solução mais comum é o **VB-CABLE** (gratuito):

1. Instalar o VB-CABLE. Aparecem dois dispositivos: **"CABLE Input"** (uma saída) e **"CABLE Output"** (uma entrada/microfone).
2. O agente toca os sons em **"CABLE Input"** e também na saída normal.
3. No Discord, no WhatsApp ou no OBS, escolher **"CABLE Output"** como microfone.
4. **Para a sua voz entrar junto**, escolha uma das opções:
   - **Voicemeeter** (do mesmo fabricante): uma mesa de som virtual completa;
   - ou, nas configurações do microfone real, **Propriedades → Escutar → "Escutar este dispositivo"**, enviando para "CABLE Input".

No `deck.toml`, o nome do dispositivo virtual será configurável, para funcionar com VB-CABLE, Voicemeeter ou outro.

## Cuidados (os dois sistemas)

- ⚠️ Teste o volume antes de entrar numa call. Microfone em loopback com fone aberto pode dar **microfonia**.
- O WhatsApp no Linux é o WhatsApp Web: escolha o microfone nas configurações de câmera e microfone do navegador.

## Para estudar
- PipeWire no Arch Wiki (vale para qualquer distro): https://wiki.archlinux.org/title/PipeWire
- Módulos do PulseAudio (null-sink, loopback, remap-source): https://www.freedesktop.org/wiki/Software/PulseAudio/Documentation/User/Modules/
- sounddevice, escolha de dispositivo: https://python-sounddevice.readthedocs.io/
- VB-CABLE: https://vb-audio.com/Cable/
- Voicemeeter: https://vb-audio.com/Voicemeeter/
