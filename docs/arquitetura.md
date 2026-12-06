# Arquitetura

> Para entender **como cada função se comporta no Linux e no Windows**, leia também [plataformas.md](plataformas.md).

## Visão geral

São dois programas conversando pela rede local:

```
┌──────── Celular ────────┐   Wi-Fi (WebSocket + JSON)   ┌──────────── PC (Linux ou Windows) ────────────┐
│ App React + TypeScript  │ ───── "botão X apertado" ──► │ Agente em Python                                │
│ (navegador → APK Tauri) │ ◄──── estados, resultados ── │ escolhe os adaptadores do sistema e executa     │
└─────────────────────────┘                              └─────────────────────────────────────────────────┘
```

O **celular não sabe nem quer saber** qual é o sistema do PC. O protocolo é o mesmo para Linux e Windows. Toda a diferença fica dentro do agente.

## O agente: portas e adaptadores

### A analogia
Pense num carregador de celular numa viagem. O carregador é sempre o mesmo; o que muda de país para país é o **adaptador de tomada**.

- **Carregador = núcleo do agente.** Lê o `deck.toml`, sabe o que cada botão faz e conversa com o celular. É idêntico em qualquer sistema.
- **Tomada = sistema operacional.** Cada um tem seu jeito de simular uma tecla, mudar o volume ou trocar de área de trabalho.
- **Adaptador = módulo que traduz** "aperte Ctrl+C" para a linguagem de cada sistema.

Esse padrão se chama **arquitetura hexagonal**, ou *ports and adapters*:

| Termo | O que é | Exemplo |
|---|---|---|
| **Porta** | O *contrato*: o que precisa ser feito | "Um teclado sabe apertar uma combinação de teclas" |
| **Adaptador** | O *como*, num sistema específico | "No Linux uso uinput; no Windows uso `SendInput`" |
| **Núcleo** | A regra do negócio, que só conhece portas | "O botão `copiar` é um atalho com Ctrl+C" |

Em Python, uma porta é um `typing.Protocol`, o equivalente à `interface` do TypeScript: ele só descreve os métodos, sem implementar nada.

```python
class Teclado(Protocol):
    def combinacao(self, teclas: list[str]) -> None: ...
```

### As camadas

```
 Entradas      cli.py (Etapa 1)              servidor.py (Etapa 2)
                     └──────────────┬──────────────┘
 Núcleo                config.py + acoes.executar()        ← só conhece PORTAS
                                    │
 Portas        Teclado · Audio · Som · AreasDeTrabalho · Apps · Comando
                                    │
 Adaptadores   adaptadores/linux/   adaptadores/windows/   adaptadores/comum/
                                    │
 Sistema       uinput, PipeWire, KWin…        SendInput, Core Audio…
```

**Regra principal: cada camada só conhece a de baixo.**
- A CLI e o servidor chamam o núcleo; nenhum dos dois sabe que existe evdev ou Windows.
- O núcleo usa portas; ele nunca importa nada específico de um sistema.
- Cada adaptador cuida de uma coisa, num sistema, e não conhece os outros.

### Como o agente escolhe os adaptadores

Ao iniciar, o `plataforma.py` olha o ambiente e monta o "kit":

1. **Qual sistema?** `sys.platform` → `"linux"` ou `"win32"`.
2. **No Linux, qual sessão gráfica?** `XDG_SESSION_TYPE` → `x11` ou `wayland`.
3. **No Linux, qual ambiente?** `XDG_CURRENT_DESKTOP` → `KDE`, `GNOME`, `Hyprland`…

### Capacidades (quando algo não existe)

Nem todo recurso existe em todo lugar. Por exemplo, "ir direto para a área de trabalho 3" não tem API oficial no Windows. Nesses casos, o adaptador declara a **capacidade** como indisponível, e o botão aparece **desativado no celular com o motivo**. O agente nunca quebra por isso.

### Estrutura de pastas (alvo)

```
agent/src/phonedeck_agent/
  cli.py            ← entrada 1: terminal
  servidor.py       ← entrada 2: WebSocket
  protocolo.py      ← formato das mensagens
  config.py         ← núcleo: modelos do deck.toml
  acoes/__init__.py ← núcleo: executar(acao)
  portas.py         ← contratos (Protocol)
  plataforma.py     ← detecta o sistema e monta o kit de adaptadores
  adaptadores/
    linux/          teclado.py  audio.py  areas.py  apps.py
    windows/        teclado.py  audio.py  areas.py  apps.py
    comum/          som.py  comando.py      ← funcionam igual nos dois
```

Cada arquivo nasce numa issue; não precisa existir tudo de uma vez.

### Dependências por sistema

Bibliotecas que só existem num sistema são declaradas com **marcadores de ambiente** no `pyproject.toml`, para que o `uv` instale só o que serve:

```toml
dependencies = [
  "evdev; sys_platform == 'linux'",
  "pycaw; sys_platform == 'win32'",
]
```

E os adaptadores só são **importados** quando o sistema certo é detectado. Por isso o núcleo nunca faz `import evdev`.

### Por que vale a pena

1. **A Etapa 2 sai quase de graça:** o servidor é só uma segunda entrada chamando o mesmo `executar()`.
2. **Dá para testar sem o sistema real:** os adaptadores separam "rodar o comando" de "interpretar o resultado", e os testes do núcleo usam adaptadores falsos (*fakes*).
3. **Windows (e outros ambientes Linux) entram sem mexer no núcleo:** é só escrever adaptadores novos.

## O app (celular · React + TS) — `app/`

Mesmo raciocínio, em versão menor:
- **Componentes de tela** (`Grade`, `Botao`, `Abas`) só desenham; não falam com a rede.
- **O hook `useAgente`** é a única peça que fala com o WebSocket.
- **`protocolo.ts`** tem os tipos das mensagens, iguais aos do `protocolo.py`.

O app começa como página web no navegador do celular e depois vira APK com Tauri 2. Ele não muda nada se o PC for Linux ou Windows.

## Segurança (regra de ouro)

O celular **nunca** envia comandos. Ele envia só o **ID** de um botão que já existe no `deck.toml` do PC, e o agente decide o que fazer. A partir da Etapa 4, só aparelhos pareados (com token) podem apertar botões.

## Protocolo v0 (rascunho)

Mensagens JSON via WebSocket, sempre com um campo `type`.

**Celular → Agente**

```jsonc
{ "type": "hello", "client": "a16", "version": 0, "token": "…" }  // token a partir da Etapa 4
{ "type": "get_layout" }
{ "type": "press", "button": "copiar" }
```

**Agente → Celular**

```jsonc
{ "type": "hello", "version": 0, "platform": "linux" }               // "linux" ou "windows"
{ "type": "layout", "pages": [ { "id": "principal", "name": "Principal",
    "buttons": [
      { "id": "copiar", "name": "Copiar", "icon": "edit-copy", "available": true },
      { "id": "area-3", "name": "Área 3", "icon": "desktop", "available": false,
        "reason": "ir direto para uma área não é suportado no Windows" } ] } ] }
{ "type": "result", "button": "copiar", "ok": true }
{ "type": "result", "button": "abrir-obs", "ok": false, "error": "app não encontrado" }
{ "type": "state", "key": "microfone_mudo", "value": true }
{ "type": "error", "message": "mensagem inválida" }
```

## Por que Wi-Fi e não Bluetooth?
Na rede local, o atraso é imperceptível, dá para depurar pelo navegador, e o mesmo código funciona no navegador, no APK, no Linux e no Windows.

## Para estudar
- Arquitetura hexagonal, texto original: https://alistair.cockburn.us/hexagonal-architecture/
- `typing.Protocol`: https://docs.python.org/3/library/typing.html#typing.Protocol
- Marcadores de ambiente (PEP 508): https://peps.python.org/pep-0508/#environment-markers
- `sys.platform`: https://docs.python.org/3/library/sys.html#sys.platform
