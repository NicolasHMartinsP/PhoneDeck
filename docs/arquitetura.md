# Arquitetura

## Componentes

### Agente (PC · Python) — `agent/`
Programa que roda em segundo plano no Linux. Ele:

- lê o `deck.toml` (páginas, botões e ações);
- abre um servidor **WebSocket** na rede local;
- executa as ações quando um botão é apertado;
- envia **estados** de volta (microfone mudo, volume, área de trabalho atual) e, mais tarde, métricas do dashboard.

Módulos previstos (cada um nasce em uma issue):

| Módulo | Responsabilidade | Ferramentas candidatas |
|---|---|---|
| `config.py` | Ler e validar o `deck.toml` | `tomllib` (stdlib), Pydantic |
| `cli.py` | Comandos `deck list`, `deck run`… | Typer |
| `acoes/` | Um arquivo por tipo de ação e o despacho central | — |
| `acoes/teclado.py` | Teclado virtual para atalhos | `evdev` (uinput) |
| `acoes/audio.py` | Volume, mudo e sons | `wpctl`, `pw-play` via `subprocess` |
| `acoes/areas.py` | Áreas de trabalho do KWin | D-Bus (`dbus-fast` ou `jeepney`) |
| `acoes/apps.py` | Listar e abrir apps `.desktop` | parser próprio + `gtk-launch` |
| `servidor.py` | WebSocket e protocolo | FastAPI + uvicorn |
| `protocolo.py` | Mensagens tipadas | Pydantic |
| `pareamento.py` | Código de pareamento e token | `secrets`, `hashlib` |
| `descoberta.py` | Anunciar o agente na rede (mDNS) | `zeroconf` |

### App (celular · React + TS) — `app/`
- **Aba Controle:** grade de botões com páginas, ícones e estados.
- **Aba Dashboard** (Etapa 5): widgets.
- Começa como página web aberta no navegador do celular e depois vira APK com Tauri 2.

## Segurança (regra de ouro)

O celular **nunca** envia comandos. Ele envia só o **ID** de um botão que já existe no `deck.toml` do PC, e o agente decide o que fazer. A partir da Etapa 4, só aparelhos pareados (com token) podem apertar botões.

## Protocolo v0 (rascunho)

Mensagens JSON via WebSocket, sempre com um campo `type`. Os modelos ficam em `agent/src/phonedeck_agent/protocolo.py` (Pydantic) e são espelhados em `app/src/protocolo.ts` (TypeScript).

**Celular → Agente**

```jsonc
{ "type": "hello", "client": "a16", "version": 0, "token": "…" }  // token a partir da Etapa 4
{ "type": "get_layout" }
{ "type": "press", "button": "copiar" }
```

**Agente → Celular**

```jsonc
{ "type": "layout", "pages": [ { "id": "principal", "name": "Principal",
    "buttons": [ { "id": "copiar", "name": "Copiar", "icon": "edit-copy" } ] } ] }
{ "type": "result", "button": "copiar", "ok": true }
{ "type": "result", "button": "abrir-obs", "ok": false, "error": "app não encontrado" }
{ "type": "state", "key": "microfone_mudo", "value": true }
{ "type": "error", "message": "mensagem inválida" }
```

## Por que Wi-Fi e não Bluetooth?
Na rede local, o atraso é imperceptível, dá para depurar pelo navegador e o mesmo código funciona no navegador e no APK.
