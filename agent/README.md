# phonedeck-agent

Agente do PhoneDeck que roda no PC. Veja o [README principal](../README.md) e o [AGENTS.md](../AGENTS.md).

```bash
uv sync            # instala dependências e cria .venv
uv run deck        # roda o CLI
uv run pytest      # testes
uv run ruff check . && uv run ruff format --check .
```

Estrutura (cresce conforme as issues):

```
src/phonedeck_agent/
  __init__.py   versão
  cli.py        comando `deck`
tests/          testes com pytest
```
