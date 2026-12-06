"""Ponto de entrada do comando `deck`.

Por enquanto só mostra a versão. Os subcomandos (`list`, `run`, `state`...)
nascem nas issues da Etapa 0 e da Etapa 1. Veja docs/roadmap.md.
"""

from phonedeck_agent import __version__


def main() -> None:
    print(f"phonedeck-agent v{__version__}")
    print("Nada implementado ainda. Próximo passo: issue #3 (deck ping e deck --version).")


if __name__ == "__main__":
    main()
