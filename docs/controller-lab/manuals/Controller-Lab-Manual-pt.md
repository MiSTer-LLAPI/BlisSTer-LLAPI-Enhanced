# Controller Lab — Manual completo

Português | 9 de dezembro de 2026

Escolhe USB, LLAPI ou SNAC, verifica os botões e os analógicos e aprende a interpretar os resultados. Começa pelo teu tipo de ligação e avança para os testes de que precisas.

**Atualizado para a revisão de desenvolvimento 1.1.3.** A versão pública para transferência verificada a 9 de dezembro de 2026 continua a ser a **1.1.2**. Os seletores de entrada no menu principal, o ecrã `INSERT CONTROLLER` e o desenho N64 revisto apresentados neste guia pertencem à versão 1.1.3, que ainda não está disponível como pacote público validado para distribuição. Se tens a versão 1.1.2, usa a tabela de nomes dos menus abaixo.

## O que muda na versão 1.1.3?

- **Escolhe as entradas no menu principal:** `User port mode`, `P1 input` e `P2 input` tornam visível a seleção de USB, LLAPI e SNAC.
- **Consulta as fontes selecionadas no ecrã:** o cabeçalho identifica a entrada de cada jogador e o adaptador nativo, quando aplicável.
- **Aguarda um comando LLAPI:** `INSERT CONTROLLER` substitui o desenho enquanto uma entrada LLAPI ativa não tiver um relatório válido.
- **Vê o desenho N64 revisto:** uma pega central mais comprida, pegas laterais mais curtas e uma guia octogonal do analógico tornam o comando mais fácil de reconhecer. Os testes dos botões e dos eixos mantêm o mesmo significado.

A revisão mais recente aperfeiçoa a ilustração N64. Os desenhos Saturn e o comportamento dos testes USB, LLAPI e SNAC mantêm-se.

## 1. Instalar e abrir o Controller Lab

O Controller Lab é um core experimental e autónomo para MiSTer, com dois espaços para comandos no ecrã. Não precisa de uma ROM de jogo nem de SDRAM.

1. Instala o pacote mais recente do Controller Lab que tenha passado as verificações de publicação a partir da [distribuição oficial](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer). O pacote público verificado é atualmente o [1.1.2](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer/blob/5a8fc03785967d9b88554752eec709d12b3b12ea/.github/releases/Controller-Lab-1.1.2-20261209.md). Se já usas o respetivo canal no Update All, atualiza esse canal. Para uma instalação manual, extrai o [pacote completo 1.1.2](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer/blob/5a8fc03785967d9b88554752eec709d12b3b12ea/.github/releases/1.1.2/Controller_Lab_MiSTer_20261209.zip) para a raiz do cartão SD do MiSTer, preservando as pastas.
2. Abre **SNAC+LLAPI Enhanced → Utilities → Controller Lab**.
3. Mantém um teclado USB normal ligado. Prime `F12` para abrir o menu do MiSTer.
4. Escolhe a ligação abaixo. Fecha o menu para observar a atividade dos botões e dos analógicos.

O ficheiro do core é instalado em `_SNAC+LLAPI Enhanced/_Utilities/`. Instalar ou abrir o Controller Lab não atualiza o firmware do adaptador.

## Estás a usar o pacote 1.1.2 disponível?

O pacote público 1.1.2 usa os nomes anteriores dos menus apresentados abaixo. As seleções de entrada estão dentro de `Connections` e `Controllers`; os novos seletores no menu principal e o ecrã `INSERT CONTROLLER` exigem a versão 1.1.3.

| No menu da versão 1.1.2 instalada | Neste guia da versão 1.1.3 |
| --- | --- |
| `Connections` | `LLAPI / SNAC setup` |
| `Connections → User port` | `User port mode` no menu principal |
| `Controllers → Edit port → Source: User port / MiSTer USB` | `P1 input` / `P2 input` no menu principal, com `LLAPI` ou `SNAC` e `USB (MiSTer)` |
| `Connections → Protocol` | `SNAC system` |
| `Controllers` | `Controller settings` |
| `Guide` | `Diagram` |
| `Driver` | `LLAPI driver` |
| `Version` | `Driver version` |
| `Polling` | `Polling mode` |
| `ACK` | `ACK mode` |
| `Autofire` | `Autofire tests` |
| `Analog` | `Analog calibration` |
| `Rumble` | `Rumble tests` |
| `Options` | `General options` |
| `Firmware` | `BlisSTer firmware` |

## 2. Escolher como o comando está ligado

O primeiro grupo do menu é USB / LLAPI / SNAC. User port mode escolhe a ligação nativa; P1 input e P2 input escolhem a origem dos dados para cada espaço no ecrã. O USB continua disponível de forma independente para qualquer um dos jogadores.

**Uma ligação nativa partilhada:** LLAPI e SNAC não podem funcionar em simultâneo na porta USER I/O. O USB pode funcionar em conjunto com qualquer um deles. Um conector USER I/O com formato USB não é uma porta USB normal, e uma tomada para comandos com formato HDMI não é uma ligação de vídeo HDMI.

![Esquema lógico das ligações: USB na entrada USB do MiSTer, LLAPI através de BlisSTer ou GPA Advanced e SNAC através do adaptador compatível na porta USER I/O.](../assets/connections-pt.png)

Esquema de ligações, sem pinagem elétrica. LLAPI e SNAC são alternativas na mesma porta USER I/O; a entrada USB pode ser escolhida de forma independente para cada jogador.

## Comando USB ou adaptador USB

1. Liga o comando ou adaptador USB a uma porta ou hub USB normal do MiSTer.
2. Define `P1 input` ou `P2 input` como `USB (MiSTer)`.
3. Se necessário, usa `Define joystick buttons` no MiSTer para configurar os controlos lógicos.
4. Fecha o menu e prime cada botão.

O USB mostra sempre um comando genérico. O Controller Lab recebe os valores de entrada já mapeados pelo MiSTer, pelo que não consegue identificar o modelo USB nem confirmar se um comando USB sem atividade está ligado. A observação das entradas USB fica em pausa enquanto o menu está aberto.

## LLAPI com BlisSTer

1. Liga a BlisSTer à ligação USER I/O dedicada do MiSTer, seguindo o guia do hardware. Liga o comando com o cabo BlisSTer correto.
2. Define `User port mode: LLAPI` e coloca `P1 input` e/ou `P2 input`, conforme necessário, em `LLAPI`.
3. Abre `LLAPI / SNAC setup` e seleciona `LLAPI adapter: BlisSTer 2P`.
4. Começa com `Diagram: Auto` e as predefinições de Enhanced 1.2. Fecha o menu e verifica a família detetada e a atividade das entradas.

A BlisSTer disponibiliza duas portas LLAPI nativas. Também podes usar uma porta LLAPI e uma entrada USB.

## LLAPI com GamerPro Advanced

1. Usa o [conversor de níveis LLAPI](https://ultimatemister.com/product/gamerpro-level-shifter/) documentado e a cablagem correspondente entre o GPA e a ligação USER I/O dedicada do MiSTer.
2. Define `User port mode: LLAPI` e `P1 input: LLAPI`.
3. Em `LLAPI / SNAC setup`, escolhe `LLAPI adapter: GPA Adv. 1P`.
4. Usa P1 para o comando nativo. Se também precisares de um comando USB, define `P2 input: USB (MiSTer)`.

O GPA usa aqui uma porta LLAPI nativa. Um P2 nativo fica sombreado porque essa porta não está disponível. O modo Enhanced usa Extended ACK nesta ligação. Para testar o modo USB normal do GPA, segue as instruções de USB acima.

## SNAC nativo

1. Liga a interface SNAC e o adaptador de comando corretos à porta USER I/O, seguindo o guia de ligações desse adaptador.
2. Define `User port mode: SNAC` e coloca a entrada do jogador pretendido em `SNAC`.
3. Abre `LLAPI / SNAC setup`. Escolhe as opções `SNAC system` e `Adapter` correspondentes.
4. Para um adaptador clássico de uma porta, escolhe `Classic 1P`. Para uma ligação N64 dedicada com quatro portas, escolhe o `N64 bank` pretendido: `Ports 1-2` ou `Ports 3-4`.
5. Fecha o menu e testa os controlos.

As opções de leitura abrangem NES/Famicom, SNES, Mega Drive de 3/6 botões, Master System, PC Engine de 2/6 botões, Saturn Digital/3D, Atari 2600/7800, PlayStation e Nintendo 64. Consulta a [tabela de protocolos e adaptadores](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/SNAC.md) para confirmar as ligações e os limites das portas; a disponibilidade de um perfil não certifica todos os adaptadores físicos.

O SNAC nativo é experimental. Esta versão não inclui vibração por SNAC nativo, operações com cartões de memória/Pak, testes de posição de pistolas de luz, operações com multitap nem o modo SNAC8 de oito sinais. Os protocolos fora da tabela, incluindo GameCube e Dreamcast, não são opções SNAC deste core.

## 3. Encontrar a definição de que precisas

| Menu | Para que serve |
| --- | --- |
| `LLAPI / SNAC setup` | Tipo de adaptador, sistema SNAC, ligações e grupo de portas N64. |
| `Controller settings` | Escolher `Edit port`, ativar a porta, selecionar a ilustração e ajustar o controlador LLAPI ou o mapa de botões. |
| `Autofire tests` | Escolher um bit de botão em bruto, o modo do gerador e a frequência do teste. |
| `Analog calibration` | Registar o centro dos analógicos e ajustar a zona morta apresentada, a inversão ou a ordem dos analógicos. |
| `Rumble tests` | Pedir um teste de vibração breve ou parar ambos os testes. |
| `General options` | Ativar as entradas, definir o comportamento nativo com o menu aberto, a sincronização dos testes LLAPI e a reposição das estatísticas. |
| `BlisSTer firmware` | Verificar o pacote auxiliar de firmware e aceder ao respetivo procedimento de atualização controlado, que é separado. |

`Edit port` muda o jogador cujas definições detalhadas estás a editar. Seleciona USB, LLAPI ou SNAC através de `P1 input` e `P2 input` no menu principal.

![Menu do Controller Lab 1.1.3 com os controlos de seleção de entradas USB, LLAPI e SNAC](../assets/menu.png)

Pré-visualização do menu gerada a partir das definições de menu da versão 1.1.3, sobre dados simulados de comandos; não é uma fotografia de hardware.

## 4. Interpretar o ecrã dos comandos

Cada painel mostra a origem selecionada, a ilustração do comando, a atividade dos botões, os valores analógicos e os resultados dos testes. Os controlos premidos acendem onde o mapeamento selecionado tem uma atribuição documentada. A faixa RAW mantém os bits de entrada visíveis quando o nome do botão físico é desconhecido.

- **LLAPI:** Auto segue a família de comandos comunicada pelo adaptador. A descrição do cabo indica uma família compatível; o cabo passivo não se identifica.
- **USB:** a imagem representa os controlos lógicos de comando do MiSTer.
- **SNAC:** a imagem segue o protocolo selecionado. Só a imagem não confirma que um comando passivo esteja ligado.
- **P2 sombreado:** a configuração nativa selecionada disponibiliza apenas uma porta utilizável. Selecionar `P2 input: USB (MiSTer)` disponibiliza essa entrada USB lógica.

**Os valores de tempo descrevem os relatórios de entrada.** Os intervalos LLAPI e a idade dos dados descrevem a comunicação com o adaptador. Os intervalos USB descrevem as alterações observadas nos valores de entrada lógicos do MiSTer. Não são medições da latência entre o botão e o ecrã nem da frequência de consulta USB.

![Ecrã simulado do Controller Lab 1.1.3 com a ilustração N64 revista e relatórios LLAPI válidos para ambos os jogadores.](../assets/dashboard.png)

Simulação RTL com dados sintéticos da revisão 1.1.3 mais recente: ambos os espaços LLAPI têm relatórios válidos e mostram o desenho N64 revisto. É uma pré-visualização, não um teste num MiSTer físico.

## O que significa INSERT CONTROLLER?

Na versão 1.1.3, uma entrada LLAPI ativa sem um relatório de comando válido oculta a imagem do comando anterior e apresenta `INSERT CONTROLLER`. Quando voltam a chegar relatórios válidos, a ilustração detetada reaparece.

Isto significa que o core aguarda um relatório LLAPI válido. Um cabo mal encaixado, uma ligação interrompida ou um comando desligado podem provocar este estado. A desativação intencional, a mudança de modo, os testes suspensos e as portas indisponíveis têm estados próprios. O USB e o SNAC passivo não usam este mecanismo para detetar uma ligação física.

![Jogador 1 em LLAPI a aguardar um relatório de comando, com a imagem anterior removida](../assets/unplug.png)

Estado de espera simulado da versão 1.1.3: a ilustração anterior desaparece enquanto P1 aguarda um relatório LLAPI válido.

## Compreender o desenho N64 revisto

A ilustração N64 tem agora um corpo mais estreito, uma pega central mais comprida e pegas laterais mais curtas. O analógico tem uma guia octogonal e um pequeno topo cinzento. O pequeno indicador `Z` representa o gatilho traseiro.

A ilustração mantém as catorze funções canónicas dos botões e os eixos `ST-X` / `ST-Y` existentes. As proporções revistas não alteram o mapeamento dos botões, a calibração nem a compatibilidade. Os desenhos Saturn mantêm-se.

![Pré-visualização gerada a partir do código-fonte, com o comando N64 revisto ao lado do comando Saturn Digital inalterado.](../assets/n64.png)

Pré-visualização das ilustrações gerada a partir do código da versão 1.1.3: N64 revisto à esquerda e Saturn Digital inalterado à direita. Não é uma fotografia nem uma captura de um MiSTer físico.

## 5. Testar botões, analógicos, autofire e vibração

## Botões e direções

Prime cada direção e botão separadamente e depois experimenta combinações. Confirma que o indicador correspondente acende e se apaga quando soltas o botão. Se um botão alterar um bit RAW mas o nome estiver errado, revê o mapeamento antes de concluir que o comando está avariado.

Em LLAPI, `Diagram`, `Button map` e `LLAPI driver` são definições separadas. Uma imagem correspondente não confirma que o mapa de firmware esteja correto. Escolhe um mapa 3.x ou 4.x apenas quando souberes que corresponde ao adaptador; `Unknown` mantém indicadores em bruto para atribuições incertas. Alterar o mapa não grava firmware.

## Analógicos e calibração

1. Move cada analógico lentamente por toda a sua amplitude e deixa-o regressar ao centro. Observa os valores em bruto e a amplitude.
2. Deixa os analógicos centrados **antes de abrir o menu**, sobretudo com USB.
3. Abre `Analog calibration` e usa `Capture center` para o jogador correto.
4. Escolhe `Display: Calibrated`. Começa com um valor baixo de `Deadzone`; os valores disponíveis são 0, 2, 4, 8 e 16.
5. Usa `Invert X`, `Invert Y` ou `Swap sticks` apenas se necessário. Fecha o menu e compara os resultados.

O USB regista os últimos valores dos analógicos observados antes de abrir o menu. A calibração altera os valores X/Y dos analógicos apresentados no Controller Lab; não calibra o adaptador nem outros cores. Os valores em bruto continuam disponíveis.

## Autofire

1. Observa a atividade RAW e identifica o bit do botão que queres testar.
2. Em `Autofire tests`, escolhe esse `Raw bit` e define `Generator: Hold`.
3. Seleciona `Rate`: 5, 10, 15, 20 ou 30 Hz.
4. Solta o botão e volta a premi-lo e a mantê-lo premido. Compara a entrada em bruto, a saída gerada e os contadores de impulsos.
5. Quando terminares, coloca o gerador em `Off`.

Depois de ativar o teste, alterar as definições ou voltar a ligar o comando, é necessário soltar o botão e premi-lo de novo. Este é um sinal de teste de laboratório visível; não grava uma definição de turbo no comando nem ativa autofire noutro core.

## Vibração

Abre `Rumble tests` e usa `Test port 1` ou `Test port 2`. Usa `Stop both tests` para parar os pedidos de teste do core. Os testes manuais usam uma janela breve no anfitrião, de cerca de 250 ms.

- **LLAPI:** a opção automática `LLAPI auto PSX-N64` está ativa por predefinição e pede um teste breve depois de receber uma identificação suportada e estável. O N64 precisa de um Rumble Pak.
- **USB:** escolhe `USB motors: Both`, `Large` ou `Small`. O MiSTer Main, a respetiva opção de vibração e o dispositivo ligado têm de suportar o pedido.
- **SNAC:** a vibração nativa não está implementada nesta versão.

A indicação de um pedido ou de um estado enviado não confirma que o motor se tenha movido. `Duration byte` e `Level byte` são valores de parâmetros do firmware, não unidades físicas calibradas.

## 6. Opções avançadas de LLAPI

Para a primeira verificação, mantém as predefinições **Enhanced 1.2 / Immediate / Extended ACK / Auto**. Ao comparar comportamentos, altera uma opção de cada vez.

- `Legacy + Josh` preserva o transporte LLAPI original e o mecanismo de vibração do Josh.
- `Enhanced 1.2` é o controlador melhorado preservado; `Enhanced 1.3 EXP` é uma opção de transporte experimental separada.
- A seleção do controlador é independente do firmware do adaptador. Legacy não significa firmware 3.x, e Enhanced não significa firmware 4.x.
- `LLAPI sync` seleciona uma origem de sincronização para o teste. Não muda a saída de vídeo para 50 Hz nem cria um modo CRT de 15 kHz.
- `User port OSD` controla se os testes nativos continuam ou ficam suspensos com o menu aberto. A observação USB tem a sua própria pausa no menu.

Usa `Clear statistics` para começar uma nova medição depois de verificar a configuração. O catálogo de perfis e as ilustrações descrevem referências disponíveis para os testes; não são uma lista de comandos fisicamente certificados.

## 7. Firmware BlisSTer: verificar o pacote

Os testes normais de comandos não exigem abrir a secção de firmware. O componente auxiliar de firmware opcional destina-se **apenas à BlisSTer**; não inclui a programação do firmware do GPA.

Com o pacote completo instalado, o instalador auxiliar encontra-se em **Scripts → llapi_tool_firmware_install**. O auxiliar inicia em modo `CHECK-ONLY`. Abrir o core, entrar no modo de firmware ou escolher `Check package` não grava firmware no adaptador.

O pacote documentado contém a imagem de firmware `3.0.034.1`; isto não identifica a versão já instalada no teu adaptador. A programação efetiva é um procedimento experimental separado, com um auxiliar explicitamente ativado e confirmações de RESET. A validação da gravação em hardware físico continua pendente. Consulta o [guia detalhado do componente auxiliar de firmware](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/firmware/README.md) antes de considerar uma atualização.

## Resolver problemas

| O que vês | O que verificar |
| --- | --- |
| Nenhuma atividade nos botões | Verifica a entrada P1/P2, a definição do adaptador e o cabo. Com USB, verifica o mapeamento do MiSTer e fecha o menu. |
| P2 está sombreado | Verifica a capacidade das portas nativas. O GPA e as configurações clássicas 1P usam P1. Escolhe USB para P2, se necessário. |
| A imagem está correta, mas os nomes dos botões estão errados | Verifica o mapa de botões LLAPI. Usa a atividade RAW para identificar a entrada que está a chegar. |
| INSERT CONTROLLER continua visível | Verifica o encaixe do comando, o cabo correto, o modo do adaptador e a ligação USER I/O. Esta mensagem significa que não chegou um relatório LLAPI válido. |
| A imagem SNAC mantém-se sem um comando ligado | Representa o protocolo selecionado. O SNAC passivo não consegue determinar de forma fiável a presença de um comando. |
| Os analógicos USB não respondem no menu | Fecha o menu. Centra os analógicos antes de o reabrir para registar o centro. |
| O autofire não começa | Seleciona o bit em bruto ativo, ativa Hold e depois solta o botão e volta a premi-lo. |
| A vibração é pedida, mas não ocorre | Verifica o suporte do dispositivo, o acessório, a alimentação e as definições de vibração USB, conforme aplicável. Um pedido não é uma confirmação do motor; a vibração por SNAC nativo não está disponível. |
| Os menus são diferentes | Verifica a versão do Controller Lab indicada no ecrã. Este guia descreve a versão 1.1.3. |

## Transferências e guias de referência

- [Distribuição oficial do Controller Lab e informações das versões](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer)
- [Referência completa do Controller Lab 1.1.3](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/README.md)
- [Adaptadores e limites de jogadores nativos](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/ADAPTERS.md)
- [Cobertura de comandos, cabos e perfis](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/CABLE_PROFILE_COVERAGE.md)
- [SNAC — Tutoriais e suporte](https://ultimatemister.com/tutorials/snac/)
- [Guia de configuração DaemonBite USB](https://ultimatemister.com/how-to-use-daemonbite-usb-controller-adapters-on-mister-fpga/)
- [Notas da revisão 1.1.3 mais recente e alterações do N64](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/REVISION-1.1.3.md)
- [Notas da versão pública 1.1.2 e pacotes de instalação](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer/blob/5a8fc03785967d9b88554752eec709d12b3b12ea/.github/releases/Controller-Lab-1.1.2-20261209.md)

## Precisas de ajuda com um teste?

[Contacta o suporte da Ultimate MiSTer](https://ultimatemister.com/contact-us/) e indica a versão do Controller Lab, o tipo de ligação, os modelos do adaptador e do comando, o cabo e a entrada P1/P2 selecionada, juntamente com uma fotografia do ecrã completo. Para problemas de mapeamento LLAPI, inclui também as opções LLAPI driver, ID table e Button map selecionadas. Descreve o que premiste e o que apareceu.

---

Atualizado a 9 de dezembro de 2026 para a revisão de desenvolvimento 1.1.3 mais recente. O pacote público verificado continua a ser o 1.1.2. Os nomes dos menus mantêm-se em inglês para corresponder ao ecrã do MiSTer. As ilustrações estão identificadas como pré-visualizações ou simulações; a compatibilidade depende do comando, adaptador, cabo e firmware exatos.
