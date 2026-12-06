# 0001 · Python no agente, React + TypeScript no app, Rust opcional

- **Data:** 2026-12-06
- **Status:** aceita

## Contexto
O projeto tem dois lados: um **agente no PC** (Linux/KDE/Wayland), que mexe no sistema (teclado virtual, áudio, janelas), e um **app no celular**, que é uma interface de botões. Também é um projeto de **estudo e portfólio**. Conheço Python e React, quero aprender TypeScript e tenho interesse em Rust.

Nada aqui exige muito desempenho: apertar uma tecla ou ler a CPU uma vez por segundo é trabalho minúsculo para qualquer linguagem.

## Opções consideradas
1. **Rust no agente e no app (Slint):** binário único e ótimo para portfólio, mas exige aprender do zero uma linguagem difícil antes de entregar qualquer coisa. Alto risco de abandono.
2. **TypeScript nos dois lados:** tipos compartilhados, mas o acesso ao Linux é fraco (o teclado virtual exigiria ferramenta externa).
3. **Python no agente + React/TS no app:** Python tem bibliotecas maduras para o Linux (`evdev` com uinput, `psutil`, D-Bus) e eu já o conheço; o app usa React, que eu sei, e me ensina TypeScript.

## Decisão
Opção 3. O Rust entra **depois**, como etapa opcional: um módulo específico (por exemplo, o coletor de métricas) reescrito em Rust e chamado pelo Python via **PyO3/maturin**, com benchmark comparando os dois.

## Consequências
- ✅ Entrega rápida desde a Etapa 1; o aprendizado se concentra em TypeScript, arquitetura e boas práticas.
- ✅ Para outras pessoas, o agente se instala com `uv tool install` (ou AUR), e o APK sai no GitHub Releases.
- ⚠️ Os tipos do protocolo existem em dois lugares (Pydantic e TS). Mitigação: exemplos de mensagens testados nos dois lados e, talvez no futuro, gerar o TS a partir do JSON Schema do Pydantic.
- 🔁 Revisitar se aparecer um gargalo real de desempenho.
