# Plataformas: como cada função funciona no Linux e no Windows

Este guia explica, função por função, **por que** cada sistema exige um adaptador diferente. Para a estrutura do código, veja [arquitetura.md](arquitetura.md).

> Ordem do projeto: implementamos **primeiro o Linux** (onde o desenvolvimento acontece) e depois o **Windows**, num milestone próprio. As portas são desenhadas desde o início para os dois.

## Resumo

| Função | Linux | Windows | Dificuldade no Windows |
|---|---|---|---|
| Atalhos de teclado | uinput (qualquer sessão) · portal RemoteDesktop (Wayland) · XTest (X11) | `SendInput` | Fácil |
| Volume e microfone | `pactl` (PipeWire ou PulseAudio) | Core Audio (`pycaw`) | Fácil |
| Tocar sons | `sounddevice` | `sounddevice` | Fácil (mesmo código) |
| Microfone virtual | Nativo (PipeWire/PulseAudio) | Driver de terceiros (VB-CABLE) | Média |
| Áreas de trabalho | Um adaptador por ambiente gráfico | Atalho Win+Ctrl+setas, ou biblioteca não oficial | Difícil |
| Listar/abrir apps | Arquivos `.desktop` | Atalhos `.lnk` + apps da Store | Média |
| Pasta de configuração | `~/.config/phonedeck` | `%APPDATA%\phonedeck` | Fácil (`platformdirs`) |
| Rodar em segundo plano | `systemctl --user` | Agendador de Tarefas (no logon) | Fácil |
| Métricas (dashboard) | `psutil` | `psutil` (exceto temperatura) | Média |

---

## Atalhos de teclado (teclado virtual)

**Ideia:** o agente "finge" ser um teclado e aperta Ctrl+C, Alt+Tab e outras combinações.

### Windows
É o caso mais simples. A função `SendInput` do sistema coloca eventos de teclado na fila de entrada, como se viessem de um teclado físico.

⚠️ **Limitação (UIPI):** um programa comum não consegue enviar teclas para janelas abertas **como administrador**. Se o agente precisar controlar uma janela assim, ele também precisa rodar como administrador. Na maioria dos casos, não precisa.

### Linux
Depende do sistema gráfico em uso:

- **X11** (o sistema antigo): qualquer programa pode simular teclas pela extensão XTest. É assim que o `xdotool` funciona.
- **Wayland** (o padrão atual em KDE, GNOME e outros): simular teclas foi **bloqueado de propósito**, para que um programa malicioso não consiga digitar no seu lugar. Há dois caminhos:
  1. **uinput:** cria um teclado virtual **no nível do kernel**. O ambiente gráfico enxerga um teclado "de verdade". Funciona em X11 e Wayland, em qualquer distro e ambiente. O custo é dar permissão de escrita em `/dev/uinput` (o `scripts/setup-cachyos.sh` faz isso com um grupo próprio, sem usar o grupo `input`).
  2. **Portal RemoteDesktop + libei:** é o caminho "oficial" do ecossistema. O app pede permissão e o sistema mostra uma janela para o usuário autorizar. É mais seguro e não precisa de permissão especial, mas é mais novo e tem menos documentação.

**Escolha do projeto:** uinput primeiro, por funcionar em qualquer ambiente. O portal pode virar um segundo adaptador no futuro.

## Volume e microfone

### Linux
Quase toda distro atual usa **PipeWire**; algumas mais antigas usam **PulseAudio**. O PipeWire tem uma camada de compatibilidade com o PulseAudio, então o comando **`pactl` funciona nos dois casos**. Por isso ele é preferível ao `wpctl`, que só existe com PipeWire.

```bash
pactl get-sink-volume @DEFAULT_SINK@        # volume da saída padrão
pactl set-sink-volume @DEFAULT_SINK@ +5%
pactl set-source-mute @DEFAULT_SOURCE@ toggle
```

### Windows
Quem cuida do áudio é a **Core Audio API**. Em Python, a biblioteca **`pycaw`** dá acesso ao volume e ao mudo da saída e da entrada (microfone) padrão.

## Tocar sons

Aqui dá para ter **um adaptador só para os dois sistemas**: a biblioteca **`sounddevice`**, junto com a **`soundfile`** (que lê wav, ogg, flac e mp3), funciona no Linux e no Windows. Ela também deixa **escolher o dispositivo de saída**, o que é essencial para o microfone virtual.

## Microfone virtual (soundboard no Discord, WhatsApp e OBS)

**Ideia:** um som do deck sai no seu microfone, misturado com a sua voz. Detalhes em [audio-virtual.md](audio-virtual.md).

- **Linux:** já vem pronto. O PipeWire ou o PulseAudio criam dispositivos de áudio virtuais por comando (`pactl load-module ...`), sem instalar nada.
- **Windows:** **não existe nativamente.** É preciso instalar um driver de terceiros, como o **VB-CABLE** (gratuito). O agente toca o som no dispositivo "CABLE Input", e o Discord usa "CABLE Output" como microfone. Para misturar a sua voz, use o **Voicemeeter** (do mesmo fabricante) ou a opção **"Escutar este dispositivo"** do microfone real, direcionada ao cabo. Isso fica documentado como pré-requisito opcional.

## Áreas de trabalho

É a função mais fragmentada.

### Linux
- **X11:** existe um padrão, o **EWMH**, que quase todos os gerenciadores de janela seguem. A ferramenta `wmctrl` usa esse padrão.
- **Wayland:** **cada ambiente tem o seu jeito.** KDE: D-Bus do KWin. Hyprland: `hyprctl`. Sway: `swaymsg`. GNOME: bem limitado, sem uma API pública estável para isso.

Resultado: um adaptador por ambiente. Começamos pelo KDE; os outros aparecem como "não suportado" até alguém escrever o adaptador. Uma boa oportunidade de contribuição para outras pessoas.

### Windows
- A API oficial (`IVirtualDesktopManager`) só consulta e move janelas entre áreas; **ela não troca de área**.
- O que sempre funciona: simular o atalho **Win+Ctrl+← / →** pelo adaptador de teclado. Só dá para ir à área vizinha, não "direto para a 3".
- Ir direto para uma área exige bibliotecas **não oficiais**, como a VirtualDesktopAccessor, que usam partes internas do Windows. Elas exigem versões específicas do Windows 11 e quebram entre atualizações.

**Escolha do projeto:** no Windows, as ações "próxima" e "anterior" via atalho. "Ir para N" aparece como capacidade indisponível.

## Listar e abrir programas

- **Linux:** o padrão freedesktop.org define os arquivos **`.desktop`** (nome, ícone, comando). Todos os ambientes seguem esse padrão. Eles ficam em `/usr/share/applications`, `~/.local/share/applications` e nas pastas do Flatpak (veja `XDG_DATA_DIRS`).
- **Windows:** os atalhos **`.lnk`** do Menu Iniciar (`%ProgramData%` e `%APPDATA%\Microsoft\Windows\Start Menu\Programs`), mais os apps da **Microsoft Store**. O comando `Get-StartApps` do PowerShell lista os dois, com o ID de cada app. Para abrir: `os.startfile()` para `.lnk`, ou `explorer.exe shell:AppsFolder\<ID>` para apps da Store.

## Pasta de configuração

| Sistema | Onde fica o `deck.toml` |
|---|---|
| Linux | `~/.config/phonedeck/` (especificação XDG Base Directory) |
| Windows | `%APPDATA%\phonedeck\` |

A biblioteca **`platformdirs`** resolve isso: `user_config_dir("phonedeck")` devolve a pasta certa em cada sistema.

## Rodar em segundo plano

- **Linux:** um serviço de usuário do systemd (`systemctl --user enable --now phonedeck-agent`).
- **Windows:** uma tarefa no **Agendador de Tarefas** que inicia no logon, ou um atalho na pasta **Inicializar** (`shell:startup`).

⚠️ **Não use um "Serviço do Windows".** Serviços rodam numa sessão isolada (a *sessão 0*), separada da área de trabalho do usuário, e por isso **não conseguem** simular teclas nem abrir janelas na tela.

## Rede e firewall

O agente abre uma porta na rede local (padrão 8790):
- **Windows:** o Windows Defender Firewall pergunta na primeira execução. Permita só em **redes privadas**.
- **Linux:** depende da distro. Se houver firewall ativo (`ufw` ou `firewalld`), libere a porta só para a rede local.

## Métricas (Etapa 5, dashboard)

A biblioteca **`psutil`** funciona nos dois sistemas para CPU, RAM, disco, rede, processos e bateria. A exceção é a **temperatura**: o `psutil` só lê sensores no Linux (e no FreeBSD). No Windows é preciso outra fonte, como o **LibreHardwareMonitor**.

---

## Fontes para estudar

### Padrão de arquitetura
- Arquitetura hexagonal, texto original: https://alistair.cockburn.us/hexagonal-architecture/
- `typing.Protocol`: https://docs.python.org/3/library/typing.html#typing.Protocol

### Linux
- uinput (documentação do kernel): https://www.kernel.org/doc/html/latest/input/uinput.html
- Portal RemoteDesktop: https://flatpak.github.io/xdg-desktop-portal/docs/doc-org.freedesktop.portal.RemoteDesktop.html
- libei: https://gitlab.freedesktop.org/libinput/libei
- Especificação dos arquivos `.desktop`: https://specifications.freedesktop.org/desktop-entry-spec/latest/
- XDG Base Directory: https://specifications.freedesktop.org/basedir-spec/latest/
- EWMH (áreas de trabalho no X11): https://specifications.freedesktop.org/wm-spec/latest/
- PipeWire: https://docs.pipewire.org/
- PipeWire no Arch Wiki (vale para qualquer distro): https://wiki.archlinux.org/title/PipeWire
- Serviços de usuário do systemd: https://wiki.archlinux.org/title/Systemd/User

### Windows (Microsoft Learn)
- `SendInput`: https://learn.microsoft.com/en-us/windows/win32/api/winuser/nf-winuser-sendinput
- Core Audio: https://learn.microsoft.com/en-us/windows/win32/coreaudio/core-audio-apis-in-windows-vista
- `IVirtualDesktopManager`: https://learn.microsoft.com/en-us/windows/win32/api/shobjidl_core/nn-shobjidl_core-ivirtualdesktopmanager
- Serviços e a sessão 0: https://learn.microsoft.com/en-us/windows/win32/services/interactive-services
- `Get-StartApps`: https://learn.microsoft.com/en-us/powershell/module/startlayout/get-startapps

### Bibliotecas Python
- python-evdev: https://python-evdev.readthedocs.io/
- pycaw: https://github.com/AndreMiras/pycaw
- sounddevice: https://python-sounddevice.readthedocs.io/
- soundfile: https://python-soundfile.readthedocs.io/
- platformdirs: https://pypi.org/project/platformdirs/
- psutil (cada função diz em quais sistemas funciona): https://psutil.readthedocs.io/

### Ferramentas de terceiros
- VB-CABLE: https://vb-audio.com/Cable/
- Voicemeeter: https://vb-audio.com/Voicemeeter/
- VirtualDesktopAccessor: https://github.com/Ciantic/VirtualDesktopAccessor
- LibreHardwareMonitor: https://github.com/LibreHardwareMonitor/LibreHardwareMonitor
