# Controller Lab — Guia rápido

Português | 9 de dezembro de 2026

**Pacote público: 1.1.2. Guia de desenvolvimento: 1.1.3.** A transferência pública verificada em 9 de dezembro de 2026 é a versão 1.1.2. Os novos seletores no menu principal e o ecrã `INSERT CONTROLLER` pertencem à versão 1.1.3, ainda sem pacote público qualificado. Abaixo encontras as duas localizações dos menus.

## 1. Instalar e abrir o Controller Lab

1. Instala o pacote público da [distribuição oficial](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer) pelo respetivo canal Update All, ou extrai o pacote SD-root completo para a raiz do cartão SD. Não precisas de ROM de jogo nem de SDRAM.
2. Abre **SNAC+LLAPI Enhanced → Utilities → Controller Lab**.
3. Prime `F12` num teclado USB para abrir o menu e escolher a ligação. Fecha o menu para observar as entradas.

## 2. Escolher como o comando está ligado

![Esquema lógico das ligações: USB na entrada USB do MiSTer, LLAPI através de BlisSTer ou GPA Advanced e SNAC através do adaptador compatível na porta USER I/O.](../assets/connections-pt.png)

Esquema de ligações, sem pinagem elétrica. LLAPI e SNAC são alternativas na mesma porta USER I/O; a entrada USB pode ser escolhida de forma independente para cada jogador.

| Ligação | Configuração e entradas disponíveis |
| --- | --- |
| **USB** | Usa uma porta USB normal. Escolhe `USB (MiSTer)` para o jogador e usa `Define joystick buttons` se precisares de configurar o mapeamento. |
| **BlisSTer** | Usa a ligação USER I/O dedicada. Seleciona `LLAPI` e `BlisSTer 2P`. P1 e P2 nativos estão disponíveis. |
| **GamerPro Advanced** | Usa o level shifter e a cablagem USER I/O documentados. Seleciona `LLAPI` e `GPA Adv. 1P`. Usa P1 nativo; P2 pode usar USB. |
| **SNAC** | Usa uma interface compatível em USER I/O. Seleciona `SNAC` e o sistema e adaptador corretos. Escolhe `Classic 1P` para um adaptador clássico de uma porta; N64 dedicado de quatro portas usa `Ports 1-2` / `Ports 3-4`. |

**Uma ligação nativa partilhada:** LLAPI e SNAC não podem funcionar em simultâneo na porta USER I/O. O USB pode funcionar em conjunto com qualquer um deles. Um conector USER I/O com formato USB não é uma porta USB normal, e uma tomada para comandos com formato HDMI não é uma ligação de vídeo HDMI.

## 3. Encontrar os controlos na tua versão

| Definição | Versão pública 1.1.2 | Desenvolvimento 1.1.3 |
| --- | --- | --- |
| Modo nativo | `Connections → User port` | `User port mode` no menu principal |
| Origem da entrada do jogador | `Controllers → Edit port → Source: User port / MiSTer USB` | `P1 input` / `P2 input` no menu principal |
| Adaptador e sistema SNAC | Em `Connections`; o sistema SNAC é `Protocol` | Em `LLAPI / SNAC setup`; usa `SNAC system` |
| Testes | `Analog` / `Autofire` / `Rumble` | `Analog calibration` / `Autofire tests` / `Rumble tests` |

## 4. Fazer os testes

1. **Botões:** prime e larga cada direção e botão. Se RAW reage mas o nome está errado, verifica o mapeamento dos botões.
2. **Analógicos:** percorre toda a amplitude e centra-os antes de abrir o menu. Usa `Capture center` e compara com `Display: Calibrated`. Isto altera a apresentação dentro do Controller Lab.
3. **Autofire:** seleciona o `Raw bit` ativo, `Generator: Hold` e uma `Rate` suportada entre 5 e 30 Hz. Larga, volta a premir e mantém. No fim, volta a `Off`.
4. **Vibração:** usa `Test port 1` / `Test port 2` e para os pedidos com `Stop both tests`. N64 precisa de Rumble Pak. USB exige suporte do MiSTer Main e do dispositivo; a vibração SNAC nativa não está implementada.

## Interpretar os resultados

**P2 a cinzento:** verifica o número de portas nativas ou escolhe USB para P2. **USB sem atividade:** fecha o menu e verifica o mapeamento.

**INSERT CONTROLLER em 1.1.3:** está à espera de um relatório LLAPI válido; verifica o cabo e a ligação. USB mostra uma imagem genérica e SNAC passivo mostra o protocolo escolhido. As imagens não confirmam a presença física.

**Limites das medições:** os intervalos dos relatórios não são latência entre o botão e o ecrã. Um pedido de vibração enviado não confirma o movimento do motor. Os testes normais não exigem gravar firmware.

## Instruções completas e suporte

O [manual completo](Controller-Lab-Manual-pt.pdf) cobre todos os menus, limites SNAC, mapeamento e o procedimento experimental de firmware. Para pedir [suporte](https://ultimatemister.com/contact-us/), indica a versão, ligação, comando e adaptador, definições e inclui uma fotografia do ecrã completo.

Atualizado a 9 de dezembro de 2026 para a revisão de desenvolvimento 1.1.3 mais recente. O pacote público verificado continua a ser o 1.1.2. Os nomes dos menus mantêm-se em inglês para corresponder ao ecrã do MiSTer. As ilustrações estão identificadas como pré-visualizações ou simulações; a compatibilidade depende do comando, adaptador, cabo e firmware exatos.
