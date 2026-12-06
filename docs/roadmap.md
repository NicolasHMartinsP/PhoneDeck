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
- [ ] #6 CLI com Typer: `deck list` e pasta de config por sistema `P`
- [ ] #7 `deck run <id>` + despacho de ações + ação `comando` `M`
- [ ] #42 Portas, detecção de sistema e capacidades `M`
- [ ] #8 Listar apps instalados: `deck apps` (adaptador Linux: `.desktop`) `M`
- [ ] #9 Ação `abrir_app` (adaptador Linux) `P`
- [ ] #10 Teclado virtual no Linux (uinput): `deck tecla ctrl+c` `M`
- [ ] #11 Ação `atalho` + validar as teclas ao carregar a config `P`
- [ ] #12 Volume: ler o estado e `deck state` (adaptador Linux: `pactl`) `M`
- [ ] #13 Volume: ações aumentar, diminuir e alternar mudo (adaptador Linux) `P`
- [ ] #14 Pesquisa: áreas de trabalho no Linux (KDE primeiro, panorama dos outros) `P`
- [ ] #15 Ação `area_de_trabalho` (adaptador KDE) + capacidades `M`
- [ ] #16 Ação `som`: tocar áudio com sounddevice (Linux e Windows) `M`
- [ ] #17 Macros: um botão que executa outros, com detecção de ciclos `M`

## Etapa 2 · Agente servidor
Ações via WebSocket, estados em tempo real, instalável por outras pessoas.

- [ ] #18 Modelos do protocolo (mensagens) com Pydantic `P`
- [ ] #19 Servidor WebSocket com FastAPI: `hello` e `get_layout` `M`
- [ ] #20 `press` → executar a ação → `result` `M`
- [ ] #21 Estados em tempo real para todos os clientes `M`
- [ ] #22 Logs e serviço do usuário no Linux (systemd --user) `P`
- [ ] #23 Instalação para outras pessoas: `uv tool install` + README de uso `P`

## Etapa 2b · Windows
Adaptadores do Windows: o agente funciona no Windows 10/11 com o mesmo deck.toml.

- [ ] #43 CI no Windows + guia do ambiente no Windows `P`
- [ ] #44 Teclado no Windows (`SendInput`) `M`
- [ ] #45 Volume e microfone no Windows (pycaw) `M`
- [ ] #46 Listar e abrir apps no Windows (Menu Iniciar + Store) `M`
- [ ] #47 Áreas de trabalho no Windows (próxima/anterior) `P`
- [ ] #48 Iniciar com o Windows + firewall `P`
- [ ] #49 Microfone virtual no Windows (VB-CABLE) + instalação no README `P`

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
- [ ] #34 Pesquisa: montar o microfone virtual no Linux com `pactl` `P`
- [ ] #35 Microfone virtual pelo agente (Linux) + sons com saída `mic` `M`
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

