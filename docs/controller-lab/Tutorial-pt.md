# Controller Lab — Tutoriais e suporte

Idioma do tutorial: [English](Tutorial-en.md) · **Português** · [Español](Tutorial-es.md) · [Français](Tutorial-fr.md) · [Deutsch](Tutorial-de.md) · [Italiano](Tutorial-it.md) · [日本語](Tutorial-ja.md)

**MISTER FPGA · CONTROLLER LAB**

## Liga o teu comando. Vê cada entrada.

Escolhe USB, LLAPI ou SNAC, verifica os botões e os analógicos e aprende a interpretar os resultados. Começa pelo teu tipo de ligação e avança para os testes de que precisas.

[Primeiros passos](#1-instalar-e-abrir-o-controller-lab) · [Escolher a ligação](#2-escolher-como-o-comando-está-ligado) · [Fazer os testes](#5-testar-botões-analógicos-autofire-e-vibração) · [Resolver problemas](#resolver-problemas)

<strong>Atualizado para a revisão de desenvolvimento 1.1.3.</strong> A versão pública para transferência verificada a 9 de dezembro de 2026 continua a ser a <strong>1.1.2</strong>. Os seletores de entrada no menu principal, o ecrã <code>INSERT CONTROLLER</code> e o desenho N64 revisto apresentados neste guia pertencem à versão 1.1.3, que ainda não está disponível como pacote público validado para distribuição. Se tens a versão 1.1.2, usa a tabela de nomes dos menus abaixo.

## O que muda na versão 1.1.3?

<ul><li><strong>Escolhe as entradas no menu principal:</strong> <code>User port mode</code>, <code>P1 input</code> e <code>P2 input</code> tornam visível a seleção de USB, LLAPI e SNAC.</li><li><strong>Consulta as fontes selecionadas no ecrã:</strong> o cabeçalho identifica a entrada de cada jogador e o adaptador nativo, quando aplicável.</li><li><strong>Aguarda um comando LLAPI:</strong> <code>INSERT CONTROLLER</code> substitui o desenho enquanto uma entrada LLAPI ativa não tiver um relatório válido.</li><li><strong>Vê o desenho N64 revisto:</strong> uma pega central mais comprida, pegas laterais mais curtas e uma guia octogonal do analógico tornam o comando mais fácil de reconhecer. Os testes dos botões e dos eixos mantêm o mesmo significado.</li></ul><p>A revisão mais recente aperfeiçoa a ilustração N64. Os desenhos Saturn e o comportamento dos testes USB, LLAPI e SNAC mantêm-se.</p>

### Estás a usar o pacote 1.1.2 disponível?

<p>O pacote público 1.1.2 usa os nomes anteriores dos menus apresentados abaixo. As seleções de entrada estão dentro de <code>Connections</code> e <code>Controllers</code>; os novos seletores no menu principal e o ecrã <code>INSERT CONTROLLER</code> exigem a versão 1.1.3.</p><div class="cl-table-wrap"><table><thead><tr><th>No menu da versão 1.1.2 instalada</th><th>Neste guia da versão 1.1.3</th></tr></thead><tbody><tr><td><code>Connections</code></td><td><code>LLAPI / SNAC setup</code></td></tr><tr><td><code>Connections → User port</code></td><td><code>User port mode</code> no menu principal</td></tr><tr><td><code>Controllers → Edit port → Source: User port / MiSTer USB</code></td><td><code>P1 input</code> / <code>P2 input</code> no menu principal, com <code>LLAPI</code> ou <code>SNAC</code> e <code>USB (MiSTer)</code></td></tr><tr><td><code>Connections → Protocol</code></td><td><code>SNAC system</code></td></tr><tr><td><code>Controllers</code></td><td><code>Controller settings</code></td></tr><tr><td><code>Guide</code></td><td><code>Diagram</code></td></tr><tr><td><code>Driver</code></td><td><code>LLAPI driver</code></td></tr><tr><td><code>Version</code></td><td><code>Driver version</code></td></tr><tr><td><code>Polling</code></td><td><code>Polling mode</code></td></tr><tr><td><code>ACK</code></td><td><code>ACK mode</code></td></tr><tr><td><code>Autofire</code></td><td><code>Autofire tests</code></td></tr><tr><td><code>Analog</code></td><td><code>Analog calibration</code></td></tr><tr><td><code>Rumble</code></td><td><code>Rumble tests</code></td></tr><tr><td><code>Options</code></td><td><code>General options</code></td></tr><tr><td><code>Firmware</code></td><td><code>BlisSTer firmware</code></td></tr></tbody></table></div>

## 1. Instalar e abrir o Controller Lab

<p>O Controller Lab é um core experimental e autónomo para MiSTer, com dois espaços para comandos no ecrã. Não precisa de uma ROM de jogo nem de SDRAM.</p><ol><li>Instala o pacote mais recente do Controller Lab que tenha passado as verificações de publicação a partir da <a href="https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer">distribuição oficial</a>. O pacote público verificado é atualmente o <a href="https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer/blob/5a8fc03785967d9b88554752eec709d12b3b12ea/.github/releases/Controller-Lab-1.1.2-20261209.md">1.1.2</a>. Se já usas o respetivo canal no Update All, atualiza esse canal. Para uma instalação manual, extrai o <a href="https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer/blob/5a8fc03785967d9b88554752eec709d12b3b12ea/.github/releases/1.1.2/Controller_Lab_MiSTer_20261209.zip">pacote completo 1.1.2</a> para a raiz do cartão SD do MiSTer, preservando as pastas.</li><li>Abre <strong>SNAC+LLAPI Enhanced → Utilities → Controller Lab</strong>.</li><li>Mantém um teclado USB normal ligado. Prime <kbd>F12</kbd> para abrir o menu do MiSTer.</li><li>Escolhe a ligação abaixo. Fecha o menu para observar a atividade dos botões e dos analógicos.</li></ol><p>O ficheiro do core é instalado em <code>_SNAC+LLAPI Enhanced/_Utilities/</code>. Instalar ou abrir o Controller Lab não atualiza o firmware do adaptador.</p>

## 2. Escolher como o comando está ligado

O primeiro grupo do menu é USB / LLAPI / SNAC. User port mode escolhe a ligação nativa; P1 input e P2 input escolhem a origem dos dados para cada espaço no ecrã. O USB continua disponível de forma independente para qualquer um dos jogadores.

![Esquema lógico das ligações: USB na entrada USB do MiSTer, LLAPI através de BlisSTer ou GPA Advanced e SNAC através do adaptador compatível na porta USER I/O.](assets/connections-pt.png)

*Esquema de ligações, sem pinagem elétrica. LLAPI e SNAC são alternativas na mesma porta USER I/O; a entrada USB pode ser escolhida de forma independente para cada jogador.*

### Comando USB ou adaptador USB

<ol><li>Liga o comando ou adaptador USB a uma porta ou hub USB normal do MiSTer.</li><li>Define <code>P1 input</code> ou <code>P2 input</code> como <code>USB (MiSTer)</code>.</li><li>Se necessário, usa <code>Define joystick buttons</code> no MiSTer para configurar os controlos lógicos.</li><li>Fecha o menu e prime cada botão.</li></ol><p>O USB mostra sempre um comando genérico. O Controller Lab recebe os valores de entrada já mapeados pelo MiSTer, pelo que não consegue identificar o modelo USB nem confirmar se um comando USB sem atividade está ligado. A observação das entradas USB fica em pausa enquanto o menu está aberto.</p>

### LLAPI com BlisSTer

<ol><li>Liga a BlisSTer à ligação USER I/O dedicada do MiSTer, seguindo o guia do hardware. Liga o comando com o cabo BlisSTer correto.</li><li>Define <code>User port mode: LLAPI</code> e coloca <code>P1 input</code> e/ou <code>P2 input</code>, conforme necessário, em <code>LLAPI</code>.</li><li>Abre <code>LLAPI / SNAC setup</code> e seleciona <code>LLAPI adapter: BlisSTer 2P</code>.</li><li>Começa com <code>Diagram: Auto</code> e as predefinições de Enhanced 1.2. Fecha o menu e verifica a família detetada e a atividade das entradas.</li></ol><p>A BlisSTer disponibiliza duas portas LLAPI nativas. Também podes usar uma porta LLAPI e uma entrada USB.</p>

### LLAPI com GamerPro Advanced

<ol><li>Usa o <a href="https://ultimatemister.com/product/gamerpro-level-shifter/">conversor de níveis LLAPI</a> documentado e a cablagem correspondente entre o GPA e a ligação USER I/O dedicada do MiSTer.</li><li>Define <code>User port mode: LLAPI</code> e <code>P1 input: LLAPI</code>.</li><li>Em <code>LLAPI / SNAC setup</code>, escolhe <code>LLAPI adapter: GPA Adv. 1P</code>.</li><li>Usa P1 para o comando nativo. Se também precisares de um comando USB, define <code>P2 input: USB (MiSTer)</code>.</li></ol><p>O GPA usa aqui uma porta LLAPI nativa. Um P2 nativo fica sombreado porque essa porta não está disponível. O modo Enhanced usa Extended ACK nesta ligação. Para testar o modo USB normal do GPA, segue as instruções de USB acima.</p>

### SNAC nativo

<ol><li>Liga a interface SNAC e o adaptador de comando corretos à porta USER I/O, seguindo o guia de ligações desse adaptador.</li><li>Define <code>User port mode: SNAC</code> e coloca a entrada do jogador pretendido em <code>SNAC</code>.</li><li>Abre <code>LLAPI / SNAC setup</code>. Escolhe as opções <code>SNAC system</code> e <code>Adapter</code> correspondentes.</li><li>Para um adaptador clássico de uma porta, escolhe <code>Classic 1P</code>. Para uma ligação N64 dedicada com quatro portas, escolhe o <code>N64 bank</code> pretendido: <code>Ports 1-2</code> ou <code>Ports 3-4</code>.</li><li>Fecha o menu e testa os controlos.</li></ol><p>As opções de leitura abrangem NES/Famicom, SNES, Mega Drive de 3/6 botões, Master System, PC Engine de 2/6 botões, Saturn Digital/3D, Atari 2600/7800, PlayStation e Nintendo 64. Consulta a <a href="https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/SNAC.md">tabela de protocolos e adaptadores</a> para confirmar as ligações e os limites das portas; a disponibilidade de um perfil não certifica todos os adaptadores físicos.</p><p>O SNAC nativo é experimental. Esta versão não inclui vibração por SNAC nativo, operações com cartões de memória/Pak, testes de posição de pistolas de luz, operações com multitap nem o modo SNAC8 de oito sinais. Os protocolos fora da tabela, incluindo GameCube e Dreamcast, não são opções SNAC deste core.</p>

<strong>Uma ligação nativa partilhada:</strong> LLAPI e SNAC não podem funcionar em simultâneo na porta USER I/O. O USB pode funcionar em conjunto com qualquer um deles. Um conector USER I/O com formato USB não é uma porta USB normal, e uma tomada para comandos com formato HDMI não é uma ligação de vídeo HDMI.

## 3. Encontrar a definição de que precisas

![Menu do Controller Lab 1.1.3 com os controlos de seleção de entradas USB, LLAPI e SNAC](assets/menu.png)

*Pré-visualização do menu gerada a partir das definições de menu da versão 1.1.3, sobre dados simulados de comandos; não é uma fotografia de hardware.*

<div class="cl-table-wrap"><table><thead><tr><th>Menu</th><th>Para que serve</th></tr></thead><tbody><tr><td><code>LLAPI / SNAC setup</code></td><td>Tipo de adaptador, sistema SNAC, ligações e grupo de portas N64.</td></tr><tr><td><code>Controller settings</code></td><td>Escolher <code>Edit port</code>, ativar a porta, selecionar a ilustração e ajustar o controlador LLAPI ou o mapa de botões.</td></tr><tr><td><code>Autofire tests</code></td><td>Escolher um bit de botão em bruto, o modo do gerador e a frequência do teste.</td></tr><tr><td><code>Analog calibration</code></td><td>Registar o centro dos analógicos e ajustar a zona morta apresentada, a inversão ou a ordem dos analógicos.</td></tr><tr><td><code>Rumble tests</code></td><td>Pedir um teste de vibração breve ou parar ambos os testes.</td></tr><tr><td><code>General options</code></td><td>Ativar as entradas, definir o comportamento nativo com o menu aberto, a sincronização dos testes LLAPI e a reposição das estatísticas.</td></tr><tr><td><code>BlisSTer firmware</code></td><td>Verificar o pacote auxiliar de firmware e aceder ao respetivo procedimento de atualização controlado, que é separado.</td></tr></tbody></table></div><p><code>Edit port</code> muda o jogador cujas definições detalhadas estás a editar. Seleciona USB, LLAPI ou SNAC através de <code>P1 input</code> e <code>P2 input</code> no menu principal.</p>

## 4. Interpretar o ecrã dos comandos

<p>Cada painel mostra a origem selecionada, a ilustração do comando, a atividade dos botões, os valores analógicos e os resultados dos testes. Os controlos premidos acendem onde o mapeamento selecionado tem uma atribuição documentada. A faixa RAW mantém os bits de entrada visíveis quando o nome do botão físico é desconhecido.</p><ul><li><strong>LLAPI:</strong> Auto segue a família de comandos comunicada pelo adaptador. A descrição do cabo indica uma família compatível; o cabo passivo não se identifica.</li><li><strong>USB:</strong> a imagem representa os controlos lógicos de comando do MiSTer.</li><li><strong>SNAC:</strong> a imagem segue o protocolo selecionado. Só a imagem não confirma que um comando passivo esteja ligado.</li><li><strong>P2 sombreado:</strong> a configuração nativa selecionada disponibiliza apenas uma porta utilizável. Selecionar <code>P2 input: USB (MiSTer)</code> disponibiliza essa entrada USB lógica.</li></ul><p><strong>Os valores de tempo descrevem os relatórios de entrada.</strong> Os intervalos LLAPI e a idade dos dados descrevem a comunicação com o adaptador. Os intervalos USB descrevem as alterações observadas nos valores de entrada lógicos do MiSTer. Não são medições da latência entre o botão e o ecrã nem da frequência de consulta USB.</p>

![Ecrã simulado do Controller Lab 1.1.3 com a ilustração N64 revista e relatórios LLAPI válidos para ambos os jogadores.](assets/dashboard.png)

*Simulação RTL com dados sintéticos da revisão 1.1.3 mais recente: ambos os espaços LLAPI têm relatórios válidos e mostram o desenho N64 revisto. É uma pré-visualização, não um teste num MiSTer físico.*

### O que significa INSERT CONTROLLER?

<p>Na versão 1.1.3, uma entrada LLAPI ativa sem um relatório de comando válido oculta a imagem do comando anterior e apresenta <code>INSERT CONTROLLER</code>. Quando voltam a chegar relatórios válidos, a ilustração detetada reaparece.</p><p>Isto significa que o core aguarda um relatório LLAPI válido. Um cabo mal encaixado, uma ligação interrompida ou um comando desligado podem provocar este estado. A desativação intencional, a mudança de modo, os testes suspensos e as portas indisponíveis têm estados próprios. O USB e o SNAC passivo não usam este mecanismo para detetar uma ligação física.</p>

![Jogador 1 em LLAPI a aguardar um relatório de comando, com a imagem anterior removida](assets/unplug.png)

*Estado de espera simulado da versão 1.1.3: a ilustração anterior desaparece enquanto P1 aguarda um relatório LLAPI válido.*

### Compreender o desenho N64 revisto

<p>A ilustração N64 tem agora um corpo mais estreito, uma pega central mais comprida e pegas laterais mais curtas. O analógico tem uma guia octogonal e um pequeno topo cinzento. O pequeno indicador <code>Z</code> representa o gatilho traseiro.</p><p>A ilustração mantém as catorze funções canónicas dos botões e os eixos <code>ST-X</code> / <code>ST-Y</code> existentes. As proporções revistas não alteram o mapeamento dos botões, a calibração nem a compatibilidade. Os desenhos Saturn mantêm-se.</p>

![Pré-visualização gerada a partir do código-fonte, com o comando N64 revisto ao lado do comando Saturn Digital inalterado.](assets/n64.png)

*Pré-visualização das ilustrações gerada a partir do código da versão 1.1.3: N64 revisto à esquerda e Saturn Digital inalterado à direita. Não é uma fotografia nem uma captura de um MiSTer físico.*

## 5. Testar botões, analógicos, autofire e vibração

### Botões e direções

<p>Prime cada direção e botão separadamente e depois experimenta combinações. Confirma que o indicador correspondente acende e se apaga quando soltas o botão. Se um botão alterar um bit RAW mas o nome estiver errado, revê o mapeamento antes de concluir que o comando está avariado.</p><p>Em LLAPI, <code>Diagram</code>, <code>Button map</code> e <code>LLAPI driver</code> são definições separadas. Uma imagem correspondente não confirma que o mapa de firmware esteja correto. Escolhe um mapa 3.x ou 4.x apenas quando souberes que corresponde ao adaptador; <code>Unknown</code> mantém indicadores em bruto para atribuições incertas. Alterar o mapa não grava firmware.</p>

### Analógicos e calibração

<ol><li>Move cada analógico lentamente por toda a sua amplitude e deixa-o regressar ao centro. Observa os valores em bruto e a amplitude.</li><li>Deixa os analógicos centrados <strong>antes de abrir o menu</strong>, sobretudo com USB.</li><li>Abre <code>Analog calibration</code> e usa <code>Capture center</code> para o jogador correto.</li><li>Escolhe <code>Display: Calibrated</code>. Começa com um valor baixo de <code>Deadzone</code>; os valores disponíveis são 0, 2, 4, 8 e 16.</li><li>Usa <code>Invert X</code>, <code>Invert Y</code> ou <code>Swap sticks</code> apenas se necessário. Fecha o menu e compara os resultados.</li></ol><p>O USB regista os últimos valores dos analógicos observados antes de abrir o menu. A calibração altera os valores X/Y dos analógicos apresentados no Controller Lab; não calibra o adaptador nem outros cores. Os valores em bruto continuam disponíveis.</p>

### Autofire

<ol><li>Observa a atividade RAW e identifica o bit do botão que queres testar.</li><li>Em <code>Autofire tests</code>, escolhe esse <code>Raw bit</code> e define <code>Generator: Hold</code>.</li><li>Seleciona <code>Rate</code>: 5, 10, 15, 20 ou 30 Hz.</li><li>Solta o botão e volta a premi-lo e a mantê-lo premido. Compara a entrada em bruto, a saída gerada e os contadores de impulsos.</li><li>Quando terminares, coloca o gerador em <code>Off</code>.</li></ol><p>Depois de ativar o teste, alterar as definições ou voltar a ligar o comando, é necessário soltar o botão e premi-lo de novo. Este é um sinal de teste de laboratório visível; não grava uma definição de turbo no comando nem ativa autofire noutro core.</p>

### Vibração

<p>Abre <code>Rumble tests</code> e usa <code>Test port 1</code> ou <code>Test port 2</code>. Usa <code>Stop both tests</code> para parar os pedidos de teste do core. Os testes manuais usam uma janela breve no anfitrião, de cerca de 250 ms.</p><ul><li><strong>LLAPI:</strong> a opção automática <code>LLAPI auto PSX-N64</code> está ativa por predefinição e pede um teste breve depois de receber uma identificação suportada e estável. O N64 precisa de um Rumble Pak.</li><li><strong>USB:</strong> escolhe <code>USB motors: Both</code>, <code>Large</code> ou <code>Small</code>. O MiSTer Main, a respetiva opção de vibração e o dispositivo ligado têm de suportar o pedido.</li><li><strong>SNAC:</strong> a vibração nativa não está implementada nesta versão.</li></ul><p>A indicação de um pedido ou de um estado enviado não confirma que o motor se tenha movido. <code>Duration byte</code> e <code>Level byte</code> são valores de parâmetros do firmware, não unidades físicas calibradas.</p>

## 6. Opções avançadas de LLAPI

<p>Para a primeira verificação, mantém as predefinições <strong>Enhanced 1.2 / Immediate / Extended ACK / Auto</strong>. Ao comparar comportamentos, altera uma opção de cada vez.</p><ul><li><code>Legacy + Josh</code> preserva o transporte LLAPI original e o mecanismo de vibração do Josh.</li><li><code>Enhanced 1.2</code> é o controlador melhorado preservado; <code>Enhanced 1.3 EXP</code> é uma opção de transporte experimental separada.</li><li>A seleção do controlador é independente do firmware do adaptador. Legacy não significa firmware 3.x, e Enhanced não significa firmware 4.x.</li><li><code>LLAPI sync</code> seleciona uma origem de sincronização para o teste. Não muda a saída de vídeo para 50 Hz nem cria um modo CRT de 15 kHz.</li><li><code>User port OSD</code> controla se os testes nativos continuam ou ficam suspensos com o menu aberto. A observação USB tem a sua própria pausa no menu.</li></ul><p>Usa <code>Clear statistics</code> para começar uma nova medição depois de verificar a configuração. O catálogo de perfis e as ilustrações descrevem referências disponíveis para os testes; não são uma lista de comandos fisicamente certificados.</p>

## 7. Firmware BlisSTer: verificar o pacote

<p>Os testes normais de comandos não exigem abrir a secção de firmware. O componente auxiliar de firmware opcional destina-se <strong>apenas à BlisSTer</strong>; não inclui a programação do firmware do GPA.</p><p>Com o pacote completo instalado, o instalador auxiliar encontra-se em <strong>Scripts → llapi_tool_firmware_install</strong>. O auxiliar inicia em modo <code>CHECK-ONLY</code>. Abrir o core, entrar no modo de firmware ou escolher <code>Check package</code> não grava firmware no adaptador.</p><p>O pacote documentado contém a imagem de firmware <code>3.0.034.1</code>; isto não identifica a versão já instalada no teu adaptador. A programação efetiva é um procedimento experimental separado, com um auxiliar explicitamente ativado e confirmações de RESET. A validação da gravação em hardware físico continua pendente. Consulta o <a href="https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/firmware/README.md">guia detalhado do componente auxiliar de firmware</a> antes de considerar uma atualização.</p>

## Resolver problemas

<div class="cl-table-wrap"><table><thead><tr><th>O que vês</th><th>O que verificar</th></tr></thead><tbody><tr><td>Nenhuma atividade nos botões</td><td>Verifica a entrada P1/P2, a definição do adaptador e o cabo. Com USB, verifica o mapeamento do MiSTer e fecha o menu.</td></tr><tr><td>P2 está sombreado</td><td>Verifica a capacidade das portas nativas. O GPA e as configurações clássicas 1P usam P1. Escolhe USB para P2, se necessário.</td></tr><tr><td>A imagem está correta, mas os nomes dos botões estão errados</td><td>Verifica o mapa de botões LLAPI. Usa a atividade RAW para identificar a entrada que está a chegar.</td></tr><tr><td>INSERT CONTROLLER continua visível</td><td>Verifica o encaixe do comando, o cabo correto, o modo do adaptador e a ligação USER I/O. Esta mensagem significa que não chegou um relatório LLAPI válido.</td></tr><tr><td>A imagem SNAC mantém-se sem um comando ligado</td><td>Representa o protocolo selecionado. O SNAC passivo não consegue determinar de forma fiável a presença de um comando.</td></tr><tr><td>Os analógicos USB não respondem no menu</td><td>Fecha o menu. Centra os analógicos antes de o reabrir para registar o centro.</td></tr><tr><td>O autofire não começa</td><td>Seleciona o bit em bruto ativo, ativa Hold e depois solta o botão e volta a premi-lo.</td></tr><tr><td>A vibração é pedida, mas não ocorre</td><td>Verifica o suporte do dispositivo, o acessório, a alimentação e as definições de vibração USB, conforme aplicável. Um pedido não é uma confirmação do motor; a vibração por SNAC nativo não está disponível.</td></tr><tr><td>Os menus são diferentes</td><td>Verifica a versão do Controller Lab indicada no ecrã. Este guia descreve a versão 1.1.3.</td></tr></tbody></table></div>

## Descarregar os manuais

Descarrega o manual completo e o guia rápido em português. Usa o seletor de língua para escolher outra língua. Os mesmos manuais nas sete línguas também estão disponíveis no GitHub.

- [Manual completo — Português (PDF)](manuals/Controller-Lab-Manual-pt.pdf) · [Markdown](manuals/Controller-Lab-Manual-pt.md)
- [Guia rápido — Português (PDF)](manuals/Controller-Lab-Quick-Start-pt.pdf) · [Markdown](manuals/Controller-Lab-Quick-Start-pt.md)
- [Todos os manuais no GitHub](README.md)

## Transferências e guias de referência

<ul><li><a href="https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer">Distribuição oficial do Controller Lab e informações das versões</a></li><li><a href="https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/README.md">Referência completa do Controller Lab 1.1.3</a></li><li><a href="https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/ADAPTERS.md">Adaptadores e limites de jogadores nativos</a></li><li><a href="https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/CABLE_PROFILE_COVERAGE.md">Cobertura de comandos, cabos e perfis</a></li><li><a href="https://ultimatemister.com/tutorials/snac/">SNAC — Tutoriais e suporte</a></li><li><a href="https://ultimatemister.com/how-to-use-daemonbite-usb-controller-adapters-on-mister-fpga/">Guia de configuração DaemonBite USB</a></li><li><a href="https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/REVISION-1.1.3.md">Notas da revisão 1.1.3 mais recente e alterações do N64</a></li><li><a href="https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer/blob/5a8fc03785967d9b88554752eec709d12b3b12ea/.github/releases/Controller-Lab-1.1.2-20261209.md">Notas da versão pública 1.1.2 e pacotes de instalação</a></li></ul>

## Precisas de ajuda com um teste?

<p><a href="https://ultimatemister.com/contact-us/">Contacta o suporte da Ultimate MiSTer</a> e indica a versão do Controller Lab, o tipo de ligação, os modelos do adaptador e do comando, o cabo e a entrada P1/P2 selecionada, juntamente com uma fotografia do ecrã completo. Para problemas de mapeamento LLAPI, inclui também as opções LLAPI driver, ID table e Button map selecionadas. Descreve o que premiste e o que apareceu.</p>

Atualizado a 9 de dezembro de 2026 para a revisão de desenvolvimento 1.1.3 mais recente. O pacote público verificado continua a ser o 1.1.2. Os nomes dos menus mantêm-se em inglês para corresponder ao ecrã do MiSTer. As ilustrações estão identificadas como pré-visualizações ou simulações; a compatibilidade depende do comando, adaptador, cabo e firmware exatos.

[Voltar ao início](#controller-lab--tutoriais-e-suporte)
