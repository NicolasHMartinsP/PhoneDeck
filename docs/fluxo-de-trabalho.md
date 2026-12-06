# Fluxo de trabalho

## Uma sessão de estudo, do começo ao fim

```
/inicio-sessao  →  escolher/retomar issue  →  estudar  →  escrever  →  testar  →  commit  →  /fim-sessao
```

1. **Abrir a sessão** no Claude Code ou no Antigravity com `/inicio-sessao`. O agente lê o `docs/ESTADO.md` e diz onde paramos.
2. **Issue nova?** Pegue a próxima do milestone atual (ordem em `docs/roadmap.md`), atribua a você e crie a branch:
   `git switch -c etapa1/12-ler-config`
3. **Estudar e escrever.** Se travar, peça ajuda no nível certo (tabela abaixo).
4. **Commits pequenos:** `feat(agent): ler deck.toml`
5. **Encerrar** com `/fim-sessao`, mesmo que a issue não tenha terminado. O ESTADO guarda onde você parou.
6. **Issue pronta?** Abra o PR com `Closes #12`, preencha o template e peça: "revisa o PR #13".
7. Ajuste o que for **[bloqueante]**, faça o merge e siga para a próxima.

## Tamanho do PR

| Tamanho | Linhas alteradas (sem lockfiles) | |
|---|---|---|
| P | até 150 | ideal |
| M | até 400 | ótimo |
| G | até 1000 | aceitável, mas veja se dá para dividir |
| — | mais de 1000 | **a CI bloqueia**: divida a issue |

## Pedindo ajuda sem perder o aprendizado

| Nível | Peço assim | Recebo |
|---|---|---|
| 1 · Conceito | "que conceito resolve isso?" | A ideia e onde ler |
| 2 · Direção | "que funções ou bibliotecas eu uso?" | O caminho, sem código |
| 3 · Esboço | "me dá um esboço" | Pseudocódigo ou assinaturas |
| 4 · Código | "pode escrever" | A solução, explicada |

Regra pessoal: tentar os níveis 1 e 2 antes do 3. O nível 4 só depois de uns 30 minutos travado.

## Trocando de agente no meio do caminho

Pode começar uma issue no Claude e continuar no Antigravity (ou o contrário). Para isso funcionar:
- sempre encerrar com `/fim-sessao`;
- fazer commit (e push) antes de trocar de ferramenta;
- registrar dúvidas em "Bloqueios / dúvidas em aberto" no ESTADO.

## Definição de pronto

- [ ] Critérios de aceite da issue cumpridos
- [ ] `uv run ruff check .`, `uv run ruff format --check .` e `uv run pytest` passando
- [ ] PR com menos de 1000 linhas
- [ ] `docs/ESTADO.md` atualizado
