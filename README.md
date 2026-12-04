# XTOYBOX (MGPlay)

Cliente open-source de **PS Remote Play** para iPhone/iPad, inspirado no PS Remote Play oficial e no [Chiaki](https://github.com/chiaki-ng/chiaki-ng). Pareie seu iPhone com um PS4 pela rede local, espelhe a tela e o som do console e controle o jogo com um **gamepad virtual na tela** (ou um controle físico), com menu de opções em tempo real.

## Funcionalidades

- **Pareamento com PS4** (como o Chiaki): descoberta automática na rede local ou IP manual + PIN de 8 dígitos exibido no console (Configurações → Configurações do Sistema → Adicionar Dispositivo).
- **Streaming de vídeo e áudio**: H.264 via VideoToolbox + AAC via AudioEngine.
- **Gamepad virtual completo**: analógicos, direcional, botões de face, L1/L2/R1/R2, Share, PS, Options, touchpad.
- **Controle físico**: DualShock 4 / DualSense / MFi via Game Controller (iOS).
- **Menu em jogo** com abas **Game / Image / Audio / Session** (volume, qualidade de imagem, indicador na tela, estatísticas de vídeo, tempo de sessão, sair do jogo).
- **Configurações**: idioma, qualidade de vídeo (720p/1080p · 30/60 FPS), opacidade/escala do gamepad virtual, conta PSN, etc.
- **Persistência**: consoles pareados e preferências salvos no dispositivo.

## Como compilar

1. Instale o **Xcode 16 ou superior** (macOS).
2. Faça o clone deste repositório e abra `MGPlay.xcodeproj`.
3. Em *Signing & Capabilities*, selecione seu **Team** (deixe o bundle id ou mude `com.mgplay.xtoybox`).
4. Conecte o iPhone (iOS 16+) e rode (⌘R).

> O projeto usa *file system synchronized groups* (formato do Xcode 16). Se preferir, há um `project.yml` para regenerar com [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`xcodegen generate`).

## Como usar

1. No PS4: **Configurações → Configurações do Sistema → Adicionar Dispositivo** (mostra um PIN de 8 dígitos).
2. No app: aba **Home** → botão **+** → o console aparece na busca local (ou digite o IP) → informe o PIN e o **PSN Account ID** (configurável em Settings).
3. Toque no console pareado para **conectar**. O jogo aparece na tela com o gamepad virtual.
4. O botão **⋯** no canto abre o menu em jogo (Game/Image/Audio/Session).

## Arquitetura

```
MGPlay/
├── Protocol/            # Implementação do protocolo Remote Play (PS4)
│   ├── Crypto/          # RPCrypt, GKCrypt, secp256k1 (ECDH), AES-GCM, tabelas
│   ├── Net/             # TCP/UDP com timeout, parser HTTP
│   ├── Discovery/       # UDP broadcast (porta 987) — descoberta SRCH
│   ├── Regist/          # Pareamento (RP-Registkey + PIN)
│   ├── Stream/          # Takion UDP: handshake BIG/BANG, vídeo/áudio, feedback
│   └── Ctrl/            # Canal de controle TCP (9295): login, sessão, PIN
├── Gamepad/             # Estado do controle + feedback (eventos/estado)
├── Session/             # Orquestração da sessão + stores persistidos
└── UI/                  # SwiftUI: Home, Games, Settings, sessão em tela cheia
```

Fluxo: `sess/init` (nonce) → login RPCrypt no canal ctrl → `STREAMINFO` → handshake Takion (INIT/COOKIE → BIG/BANG com ECDH) → pacotes AV criptografados → feedback do controle.

## Limitações conhecidas (v1)

- Somente **PS4** (PS5 usa outro perfil de protocolo).
- Microfone, touchpad tátil e gravação/clipe não implementados.
- FEC de vídeo ignorado (quadro incompleto é descartado e um IDR é solicitado).

## Créditos

Protocolo estudado a partir do código do [Chiaki](https://github.com/chiaki-ng/chiaki-ng) (AGPL-3.0). Este projeto é uma implementação própria em Swift, sem copiar código do Chiaki.
