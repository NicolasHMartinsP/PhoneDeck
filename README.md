# 📱 PhoneDeck

Transforme um celular Android parado num **stream deck sem fio** para o seu PC, **Linux ou Windows**: atalhos, volume, microfone, áreas de trabalho, apps, soundboard (inclusive no Discord e no OBS) e, mais tarde, um dashboard estilo PhoneBox.

> 🚧 **Em construção, aos poucos e em público.** Este também é um projeto de estudo e portfólio, feito com desenvolvimento assistido por IA (Claude e Gemini/Antigravity). Veja [como trabalho com IA](#como-este-projeto-é-feito).

## Como funciona

```
┌──────── Celular ────────┐   Wi-Fi (WebSocket + JSON)   ┌──────── PC (Linux ou Windows) ────────┐
│ App React + TypeScript  │ ───── "botão X apertado" ──► │ Agente em Python                        │
│ (navegador → APK Tauri) │ ◄──── estados, resultados ── │ adaptadores para cada sistema           │
└─────────────────────────┘                              └─────────────────────────────────────────┘
```

O celular só envia **qual botão** foi apertado. O que cada botão faz fica definido num arquivo no PC ([`deck.example.toml`](config/deck.example.toml)), e o agente executa usando os adaptadores do sistema em que está rodando. Detalhes em [docs/arquitetura.md](docs/arquitetura.md) e [docs/plataformas.md](docs/plataformas.md).

## Roadmap

| Etapa | Entrega | Status |
|---|---|---|
| 0 · Ambiente e base | Ferramentas e fluxo de trabalho prontos | ⏳ |
| 1 · Agente de terminal | `deck run <botão>` executa ações do `deck.toml` | ⬜ |
| 2 · Agente servidor | Ações via WebSocket, estados em tempo real | ⬜ |
| 2b · Windows | Adaptadores do Windows (teclado, áudio, apps, áreas) | ⬜ |
| 3 · App no celular | Grade de botões no Android (navegador → APK) | ⬜ |
| 4 · Acabamento | Pareamento, descoberta automática, edição no celular, soundboard no microfone | ⬜ |
| 5 · Dashboard | CPU, RAM, temperatura, bateria, processos, clima, timer | ⬜ |
| 6 · Servidor | Painel do celular como servidor 24/7 | ⬜ |
| 7 · Minecraft | Servidor Paper no Termux integrado ao painel | ⬜ |
| ✦ · Rust (opcional) | Um módulo crítico reescrito em Rust via PyO3, com benchmark | ⬜ |

Issues por etapa: [docs/roadmap.md](docs/roadmap.md) · Onde estamos agora: [docs/ESTADO.md](docs/ESTADO.md)

## Stack

| Parte | Tecnologia | Por quê |
|---|---|---|
| Agente (PC) | Python 3.12+, uv, FastAPI, Pydantic | Ótimo acesso ao sistema; [decisão 0001](docs/decisoes/0001-stack.md) |
| Adaptadores | Linux: evdev (uinput), `pactl`, D-Bus · Windows: `SendInput`, pycaw · Ambos: sounddevice, platformdirs | [decisão 0003](docs/decisoes/0003-multiplataforma.md) |
| App (celular) | React, TypeScript, Vite, Tauri 2 | Uma base web que vira APK |

**Requisitos para usar (quando estiver pronto):**
- **Linux:** Wayland ou X11, com PipeWire ou PulseAudio. Áreas de trabalho: KDE Plasma primeiro (outros ambientes aceitam contribuições).
- **Windows:** 10 ou 11. Microfone virtual opcional via [VB-CABLE](https://vb-audio.com/Cable/).

Desenvolvido e testado primeiro em CachyOS + KDE Plasma 6.

## Desenvolvimento

```bash
git clone https://github.com/NicolasHMartinsP/PhoneDeck.git && cd PhoneDeck
./scripts/setup-cachyos.sh         # ambiente no CachyOS/Arch (leia antes!)
./scripts/verificar-ambiente.sh
cd agent && uv sync && uv run deck --help
```

Guia completo: [docs/guia/00-ambiente.md](docs/guia/00-ambiente.md).

## Como este projeto é feito

- **Eu escrevo o código; a IA orienta e revisa.** As regras para os agentes estão em [AGENTS.md](AGENTS.md), um arquivo único lido pelo Claude Code e pelo Antigravity.
- **Continuidade entre sessões e entre agentes:** [docs/ESTADO.md](docs/ESTADO.md) registra onde parei, e os comandos `/inicio-sessao` e `/fim-sessao` mantêm esse arquivo atualizado.
- **Passos pequenos:** uma issue, uma branch, um PR de até 1000 linhas (a CI confere).
- **Decisões documentadas** em [docs/decisoes/](docs/decisoes/).
