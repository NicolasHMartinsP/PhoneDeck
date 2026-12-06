# 0002 · Contexto único para vários agentes de IA

- **Data:** 2026-12-06
- **Status:** aceita

## Contexto
Desenvolvo com mais de um agente (Claude Code e Gemini no Antigravity), em sessões separadas. Cada sessão começa sem memória da anterior, e cada ferramenta procura instruções num arquivo diferente.

## Opções consideradas
1. **Um arquivo por ferramenta** (`CLAUDE.md`, `GEMINI.md`) com o mesmo conteúdo: as cópias divergem com o tempo.
2. **`AGENTS.md` como fonte única:** o Antigravity lê `AGENTS.md` direto, e o Claude Code lê o `CLAUDE.md`, que só importa o `AGENTS.md` (`@AGENTS.md`).

## Decisão
Opção 2, mais um arquivo de estado (`docs/ESTADO.md`) que todo agente lê ao começar e atualiza ao terminar, e os atalhos `/inicio-sessao` e `/fim-sessao` nas duas ferramentas.

**Não** criar `GEMINI.md`: no Antigravity, ele tem prioridade sobre o `AGENTS.md`.

## Consequências
- ✅ Trocar de agente no meio de uma issue não perde contexto.
- ✅ O histórico de sessões vira parte do portfólio (mostra o processo).
- ⚠️ Depende de disciplina: sessão sem `/fim-sessao` deixa o ESTADO desatualizado. A checklist do PR lembra disso.
