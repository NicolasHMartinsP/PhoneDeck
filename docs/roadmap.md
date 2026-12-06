# Roadmap

Cada etapa é um milestone no GitHub; a ordem dentro da etapa é a ordem sugerida.
Tamanhos: P ≤ ~150 linhas · M ≤ ~400 · G ≤ ~1000.

## Etapa 0 · Ambiente e base
Ferramentas instaladas, fluxo de sessão testado, primeiro PR revisado.

- [ ] #1 Instalar e verificar o ambiente `P`
- [ ] #2 Testar o fluxo de sessão com dois agentes (Claude e Antigravity) `P`
- [ ] #3 Primeiro PR de código: `deck ping` e `deck --version` `P`

## Etapa 1 · Agente de terminal
`deck run <botão>` executa ações lidas do deck.toml.

- [ ] #4 Ler o deck.toml e validar páginas e botões com Pydantic `M`
- [ ] #5 Tipos de ação como união discriminada `P`
- [ ] #6 CLI com Typer: `deck list` `P`
- [ ] #7 `deck run <id>` + despacho de ações + ação `comando` `M`
- [ ] #8 Listar apps instalados: `deck apps` `M`
- [ ] #9 Ação `abrir_app` `P`
- [ ] #10 Teclado virtual: `deck tecla ctrl+c` `M`
- [ ] #11 Ação `atalho` + validar as teclas ao carregar a config `P`
- [ ] #12 Volume: ler o estado e `deck state` `M`
- [ ] #13 Volume: ações aumentar, diminuir e alternar mudo `P`
- [ ] #14 Pesquisa: como o KWin expõe as áreas de trabalho no D-Bus `P`
- [ ] #15 Ação `area_de_trabalho` + estado da área atual `M`
- [ ] #16 Ação `som`: tocar arquivos de áudio no PC `P`
- [ ] #17 Macros: um botão que executa outros, com detecção de ciclos `M`

## Etapa 2 · Agente servidor
Ações via WebSocket, estados em tempo real, instalável por outras pessoas.

- [ ] #18 Modelos do protocolo (mensagens) com Pydantic `P`
- [ ] #19 Servidor WebSocket com FastAPI: `hello` e `get_layout` `M`
- [ ] #20 `press` → executar a ação → `result` `M`
- [ ] #21 Estados em tempo real para todos os clientes `M`
- [ ] #22 Logs e serviço do usuário (systemd --user) `P`
- [ ] #23 Instalação para outras pessoas: `uv tool install` + README de uso `P`

## Etapa 3 · App no celular
Grade de botões no A16: navegador primeiro, depois APK com Tauri.

- [ ] #24 Criar o app com Vite + React + TS e uma grade estática `M`
- [ ] #25 Tipos do protocolo em TS + hook `useAgente` com reconexão `M`
- [ ] #26 Conectar a grade ao agente: layout real e `press` `P`
- [ ] #27 Abas de páginas, botões de estado e feedback `M`
- [ ] #28 Tauri 2: transformar o app em APK de desenvolvimento `M`
- [ ] #29 Tauri: tela cheia, modo paisagem e tela sempre ligada `P`
- [ ] #30 APK de release assinado + GitHub Release `M`

## Etapa 4 · Acabamento
Pareamento, descoberta, microfone virtual e edição pelo celular.

- [ ] #31 Pareamento: código de 6 dígitos `M`
- [ ] #32 Pareamento: token persistente e `deck devices` `M`
- [ ] #33 Descoberta automática na rede (mDNS) `M`
- [ ] #34 Pesquisa: montar o microfone virtual com `pactl` `P`
- [ ] #35 Microfone virtual pelo agente + sons com saída `mic` `M`
- [ ] #36 Lista de apps com ícones para o app `M`
- [ ] #37 Modo de edição no app + salvar o deck.toml preservando comentários `G`

## Etapa 5 · Dashboard
Aba de dashboard estilo PhoneBox.

- [ ] #38 Épico: aba Dashboard (estilo PhoneBox) `—`

## Etapa 6 · Servidor
Celular como servidor 24/7.

- [ ] #39 Épico: área do servidor (celular 24/7) `—`

## Etapa 7 · Minecraft
Servidor Paper no Termux integrado ao painel.

- [ ] #40 Épico: servidor Minecraft (Paper) no Termux `—`

## Etapa ✦ · Rust (opcional)
Um módulo crítico em Rust via PyO3, com benchmark.

- [ ] #41 Épico: módulo em Rust via PyO3 (opcional) `—`

