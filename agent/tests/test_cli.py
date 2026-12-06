"""Teste de fumaça: garante que o pacote importa e o CLI roda."""

from phonedeck_agent import __version__, cli


def test_versao_definida() -> None:
    assert __version__


def test_main_imprime_versao(capsys) -> None:
    cli.main()
    saida = capsys.readouterr().out
    assert __version__ in saida
