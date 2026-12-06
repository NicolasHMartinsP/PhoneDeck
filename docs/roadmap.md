# Roadmap

Cada etapa é um milestone no GitHub; a ordem dentro da etapa é a ordem sugerida.
Tamanhos: P ≤ ~150 linhas · M ≤ ~400 · G ≤ ~1000.

## Etapa 0 · Ambiente e base
Ferramentas instaladas, fluxo de sessão testado, primeiro PR revisado.

- [ ] Instalar e verificar o ambiente `P`
- [ ] Testar o fluxo de sessão com dois agentes (Claude e Antigravity) `P`
- [ ] Primeiro PR de código: `deck ping` e `deck --version` `P`

## Etapa 1 · Agente de terminal
`deck run <botão>` executa ações lidas do deck.toml.

- [ ] Ler o deck.toml e validar páginas e botões com Pydantic `M`
- [ ] Tipos de ação como união discriminada `P`
- [ ] CLI com Typer: `deck list` `P`
- [ ] `deck run <id>` + despacho de ações + ação `comando` `M`
- [ ] Listar apps instalados: `deck apps` `M`
- [ ] Ação `abrir_app` `P`
- [ ] Teclado virtual: `deck tecla ctrl+c` `M`
- [ ] Ação `atalho` + validar as teclas ao carregar a config `P`
- [ ] Volume: ler o estado e `deck state` `M`
- [ ] Volume: ações aumentar, diminuir e alternar mudo `P`
- [ ] Pesquisa: como o KWin expõe as áreas de trabalho no D-Bus `P`
- [ ] Ação `area_de_trabalho` + estado da área atual `M`
- [ ] Ação `som`: tocar arquivos de áudio no PC `P`
- [ ] Macros: um botão que executa outros, com detecção de ciclos `M`

## Etapa 2 · Agente servidor
Ações via WebSocket, estados em tempo real, instalável por outras pessoas.

- [ ] Modelos do protocolo (mensagens) com Pydantic `P`
- [ ] Servidor WebSocket com FastAPI: `hello` e `get_layout` `M`
- [ ] `press` → executar a ação → `result` `M`
- [ ] Estados em tempo real para todos os clientes `M`
- [ ] Logs e serviço do usuário (systemd --user) `P`
- [ ] Instalação para outras pessoas: `uv tool install` + README de uso `P`

## Etapa 3 · App no celular
Grade de botões no A16: navegador primeiro, depois APK com Tauri.

- [ ] Criar o app com Vite + React + TS e uma grade estática `M`
- [ ] Tipos do protocolo em TS + hook `useAgente` com reconexão `M`
- [ ] Conectar a grade ao agente: layout real e `press` `P`
- [ ] Abas de páginas, botões de estado e feedback `M`
- [ ] Tauri 2: transformar o app em APK de desenvolvimento `M`
- [ ] Tauri: tela cheia, modo paisagem e tela sempre ligada `P`
- [ ] APK de release assinado + GitHub Release `M`

## Etapa 4 · Acabamento
Pareamento, descoberta, microfone virtual e edição pelo celular.

- [ ] Pareamento: código de 6 dígitos `M`
- [ ] Pareamento: token persistente e `deck devices` `M`
- [ ] Descoberta automática na rede (mDNS) `M`
- [ ] Pesquisa: montar o microfone virtual com `pactl` `P`
- [ ] Microfone virtual pelo agente + sons com saída `mic` `M`
- [ ] Lista de apps com ícones para o app `M`
- [ ] Modo de edição no app + salvar o deck.toml preservando comentários `G`

## Etapa 5 · Dashboard
Aba de dashboard estilo PhoneBox.

- [ ] Épico: aba Dashboard (estilo PhoneBox) `—`

## Etapa 6 · Servidor
Celular como servidor 24/7.

- [ ] Épico: área do servidor (celular 24/7) `—`

## Etapa 7 · Minecraft
Servidor Paper no Termux integrado ao painel.

- [ ] Épico: servidor Minecraft (Paper) no Termux `—`

## Etapa ✦ · Rust (opcional)
Um módulo crítico em Rust via PyO3, com benchmark.

- [ ] Épico: módulo em Rust via PyO3 (opcional) `—`

