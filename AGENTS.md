# AGENTS.md: instruções para qualquer agente de IA (Claude, Gemini/Antigravity e outros)

Este é o arquivo **canônico** de contexto do projeto. O `CLAUDE.md` só importa este arquivo. Não crie `GEMINI.md`: no Antigravity ele teria prioridade sobre este e as regras se dividiriam.

## 1. O projeto em 30 segundos

**PhoneDeck** transforma um Android parado (Galaxy A16 5G) num **stream deck sem fio** para o PC. Depois vêm um dashboard estilo PhoneBox, uma área de servidor e um servidor de Minecraft.

- **Agente (PC):** Python, em `agent/`. **Multiplataforma (Linux e Windows)** com *portas e adaptadores*: o núcleo só conhece contratos (`portas.py`), e cada sistema tem seus adaptadores (`adaptadores/linux/`, `adaptadores/windows/`, `adaptadores/comum/`). Linux primeiro; Windows na Etapa 2b.
- **App (celular):** React + TypeScript, em `app/`. Grade de botões. Primeiro roda no navegador, depois vira APK com Tauri 2.
- **Comunicação:** WebSocket com JSON na rede local. O celular envia só o **ID do botão**; o PC decide o que fazer.
- **Ambiente de desenvolvimento do dono:** CachyOS, KDE Plasma 6, Wayland, shell fish. É só onde ele testa: **não escreva código ou docs que assumam esse ambiente** fora dos adaptadores.
- **Rust:** etapa opcional futura (módulo via PyO3). **Não sugira Rust antes disso.**

Detalhes: `docs/arquitetura.md` (estrutura) e `docs/plataformas.md` (Linux × Windows). Decisões e porquês: `docs/decisoes/`.

## 2. Projeto de aprendizado: o dono escreve, você guia

O dono sabe React e Python e está aprendendo TypeScript, boas práticas e o trabalho com agentes. Este repositório também é **portfólio**.

- **Não escreva a solução da issue** a menos que ele peça explicitamente ("pode escrever", "me mostra o código").
- Ajude em **níveis**, começando pelo mais baixo:
  1. **Conceito:** a ideia e onde ler.
  2. **Direção:** quais módulos, funções ou bibliotecas usar, e em que ordem.
  3. **Esboço:** pseudocódigo ou assinaturas, sem o corpo.
  4. **Código:** só quando pedido, explicado linha a linha.
- Erro é aula: explique **o que** ele significa e **por quê**, antes de corrigir.
- Tarefas de infraestrutura (CI, configs, scripts) podem ser feitas por você se ele pedir.

## 3. Protocolo de sessão (obrigatório)

Toda sessão, em qualquer ferramenta, segue isto. Assim a próxima sessão, com o mesmo agente ou com outro, sabe onde parou.

**Ao começar:**
1. Ler `docs/ESTADO.md`: etapa atual, issue em andamento, último passo e próximo passo.
2. Ler a issue em andamento no GitHub (`gh issue view <n>`) e a branch atual (`git status`, `git log --oneline -5`).
3. Resumir para o dono, em 3 a 5 linhas, onde paramos e qual é o próximo passo, e confirmar antes de seguir.

**Ao terminar** (ou quando o dono disser "encerrar sessão"):
1. Atualizar `docs/ESTADO.md`: seção "Agora", "Próximo passo" e uma linha nova no topo do "Diário de sessões" (máximo de 10 entradas; apague a mais antiga).
2. Se uma decisão importante foi tomada, criar `docs/decisoes/NNNN-titulo.md`.
3. Commitar com `docs(estado): ...` na branch atual.

Atalhos: `/inicio-sessao` e `/fim-sessao` (Claude Code em `.claude/commands/`, Antigravity em `.agents/workflows/`).

## 4. Regras de trabalho

- **Uma issue → uma branch → um PR.** Branch: `etapaN/<numero>-<slug>`, por exemplo `etapa1/12-ler-config`.
- **PR pequeno:** ideal até 400 linhas e máximo de 1000, sem contar lockfiles. A CI bloqueia acima de 1000. Se crescer, divida a issue.
- **Commits:** `tipo(área): descrição` em pt-BR. Tipos: `feat`, `fix`, `docs`, `refactor`, `test`, `chore`. Áreas: `agent`, `app`, `docs`, `ci`, `infra`.
- **Idioma:** docs, issues, commits e comentários em **pt-BR**. Identificadores do código podem ser pt-BR ou inglês, desde que consistentes; os modelos de configuração espelham as chaves do `deck.toml` (pt-BR).
- **Segurança:** o agente executa ações no PC. Nunca aceite comandos arbitrários pela rede; o celular só manda IDs de botões definidos no `deck.toml`.
- **Não adicione dependências** que a issue não pede sem explicar o motivo no PR.
- **Código específico de sistema só dentro de `adaptadores/`.** Dependências de um sistema só usam marcador de ambiente (`"evdev; sys_platform == 'linux'"`). O que não existe num sistema vira **capacidade indisponível**, nunca um erro.

## 5. Comandos

```bash
# Agente (Python, gerenciado com uv)
cd agent
uv sync                         # instala as dependências
uv run deck --help              # roda o CLI
uv run pytest                   # testes
uv run ruff check . && uv run ruff format --check .   # lint e formatação

# App (a partir da Etapa 3)
cd app && pnpm install && pnpm dev --host

# Ambiente
./scripts/verificar-ambiente.sh
```

## 6. Revisão de PR (quando pedirem "revisa o PR #n")

Comente em pt-BR, nesta ordem:
1. **Funciona?** Confira os critérios de aceite da issue.
2. **Bugs e riscos**, incluindo segurança.
3. **Clareza e boas práticas:** tipos, nomes, tratamento de erro, testes.
4. **Uma coisa para aprender**, com link.

Marque o que é **[bloqueante]** e o que é **[sugestão]**. Diga também o que ficou bom.

## 7. Mapa do repositório

```
AGENTS.md            ← você está aqui (contexto para IAs)
docs/ESTADO.md       ← onde paramos (ler sempre primeiro)
docs/roadmap.md      ← etapas e issues
docs/arquitetura.md  ← componentes, portas/adaptadores e protocolo
docs/plataformas.md  ← como cada função funciona no Linux e no Windows
docs/decisoes/       ← registros de decisão (ADR)
docs/pesquisa/       ← anotações de investigação (D-Bus, PipeWire…)
docs/guia/           ← guias passo a passo
agent/               ← agente Python
app/                 ← app React + TS (Etapa 3)
config/              ← deck.example.toml (especificação dos botões)
scripts/             ← setup e verificação do ambiente
extras/              ← rascunhos para etapas futuras
```
