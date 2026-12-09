# Controller Lab 1.1.1 — laboratório de comandos para MiSTer

O Controller Lab é um core independente de diagnóstico. Apresenta **P1 e P2 no mesmo
ecrã**, com botões, analógicos, identificação disponível, estatísticas, autofire
e rumble. Cada porta escolhe uma entrada nativa ou **USB através do Main da
MiSTer**. O modo global de USER I/O escolhe **BlisSTer/LLAPI** ou **SNAC
experimental** para as portas nativas. Não precisa de ROM nem de SDRAM.

O pacote destina-se a:

`_SNAC+LLAPI Enhanced/_Utilities/Controller_Lab_YYYYMMDD.rbf`

`YYYYMMDD` corresponde à data do pacote de distribuição qualificado.

Depois de instalado, abre **SNAC+LLAPI Enhanced → Utilities → Controller Lab**.
O catálogo distribui apenas a revisão mais recente do Controller Lab.
Legacy, Enhanced 1.2 e Enhanced 1.3 EXP são opções dentro desse único core.
Na instalação manual, coloca o conteúdo do pacote na raiz do cartão da MiSTer.
As fontes, licenças e resultados da compilação acompanham o pacote. O estado
experimental e os testes físicos pendentes estão registados por build.

![Ecrã simulado do Controller Lab com os desenhos nativos arredondados](docs/controller-lab-rounded-simulation.png)

Esta imagem é uma captura da simulação real do renderer com o atlas revisto e
dados de teste. Os desenhos arredondados passaram a validação local e aguardam
uma nova compilação FPGA. A base `43baf2c` já qualificou com margem de setup de
+0,202 ns; esse resultado pertence aos desenhos anteriores. A
[revisão dos desenhos](docs/CONTROLLER_ART_ROUNDED.md) distingue as capturas, os
testes e a compilação. As restantes alterações estão nas
[notas da revisão 1.1.1](docs/REVISION-1.1.1.md).

O cabeçalho apresenta **Controller Lab** uma única vez, num título grande e
inclinado de inspiração demoscene, com acabamento cromado estático em ciano e
magenta. Ao lado fica a assinatura pequena **ULTIMATEMISTER**. Os cartões dos
comandos e as leituras de diagnóstico conservam as suas posições abaixo do
cabeçalho.

## Desenhos por perfil na revisão 1.1.1

O ecrã usa um atlas original de ilustrações de comandos. O tipo recebido por
LLAPI e a escolha do guia determinam o desenho, independentemente do mapa de
botões do firmware. Em Auto, a troca de família de comando atualiza a imagem;
um guia manual escolhe a ilustração correspondente. Um mapa desconhecido ou
ambíguo conserva a imagem do perfil e mostra as entradas na grelha RAW.
A [galeria do atlas](docs/controller-art-gallery.png) reúne as 83 ilustrações;
existe ainda uma entrada RAW sem imagem de modelo.

A revisão visual mais recente usa carcaças arredondadas, superfícies simples e
contornos discretos. O quadro principal reúne SNES, Mega Drive de seis botões,
PSX/DualShock, Saturn, Nintendo 64 e GameCube. Mantém os **84 slots, 83
ilustrações, 160 × 64 píxeis e cinco bits por píxel**. As máscaras das zonas
ativas, a ordem e associação dos controlos, os descritores dos eixos e o RGB dos
controlos em repouso são exatamente iguais aos da base `43baf2c`. Vê o
[quadro e as capturas da simulação](docs/CONTROLLER_ART_ROUNDED.md).

Só os botões com associações documentadas acendem nos controlos correspondentes.
Os 32 indicadores RAW continuam sempre disponíveis, incluindo entradas sem nome
físico confirmado. USB conserva um desenho genérico, sem atribuir marca ou
modelo. A ilustração não certifica o comando, o cabo nem o firmware ligado.
Os drivers Legacy e Enhanced 1.2 preservados mantêm-se inalterados. Em SNAC,
a ilustração segue o protocolo escolhido e usa um mapa nativo independente
da seleção de firmware LLAPI.

## Testes SNAC

### Adaptador e disponibilidade de P2

Em LLAPI, **LLAPI adapter** distingue **BlisSTer 2P** de **GPA Advanced 1P**.
O GPA com level shifter usa apenas P1 e, nos drivers Enhanced, força o ACK
Extended. A escolha do adaptador é independente da versão do driver.

Para um adaptador SNAC clássico com uma única porta física, escolhe **Classic
1P**. Esta opção também distingue os adaptadores NES/SNES de uma porta dos
adaptadores dual: mantém a ligação P1, desativa o clock e os relatórios nativos
de P2 e sombreia esse painel. Num adaptador dual, ter apenas um comando ligado
não transforma a segunda porta numa porta inexistente.

Quando o adaptador/protocolo selecionado só disponibiliza P1, o painel P2 fica
sombreado, identificado como indisponível e sem botões, medições ou testes
ativos. Isto também se aplica aos protocolos SNAC de uma porta. O OSD desativa
as ações correspondentes. A opção **Source** continua acessível: se escolheres
**MiSTer USB** para P2, esse painel funciona de forma independente. Ao regressar
a uma configuração compatível com duas portas, P2 volta a ficar disponível.
Vê a [tabela de adaptadores e portas](docs/ADAPTERS.md).

O atualizador incluído continua a usar firmware **BlisSTer**. As ações de
atualização ficam bloqueadas para GPA/SNAC; o firmware GPA requer um pacote e
programador próprios e ainda não está integrado.

A [matriz SNAC](docs/SNAC.md) documenta os protocolos experimentais, pinouts e
limites de cada adaptador. Escolhe explicitamente o modo USER I/O, o protocolo
e a cablagem compatível. O core usa sete sinais USER: leitores clássicos, PSX
dedicado com duas portas e N64 dedicado com quatro portas, apresentadas aos pares
1/2 ou 3/4. No percurso clássico/mini, N64 usa apenas uma porta física.

Enquanto SNAC controla USER I/O, as duas portas LLAPI ficam suspensas. A troca
espera pela libertação da interface; uma porta USB pode continuar independente.
O desenho mostra a seleção, sem transformar uma leitura passiva numa deteção
de comando. A grelha **NORMALIZED** contém os controlos convertidos; o relatório
nativo é apresentado separadamente. Rumble SNAC, cartões/Paks, posição de armas
de luz e o modo SNAC8/DB9 de oito sinais não estão implementados. Os ensaios físicos continuam
pendentes para cada combinação de adaptador, cabo e comando.

Vê as capturas reais da simulação de [SNES/USB](docs/controller-lab-1.1.1-snac-snes-usb.png),
[PSX](docs/controller-lab-1.1.1-snac-psx.png),
[N64 nas portas 3/4](docs/controller-lab-1.1.1-snac-n64.png) e o
[OSD SNAC](docs/osd-snac.png). Os dados são exemplos de teste, sem comandos
físicos ligados nestas imagens.

## Planeado

Uma revisão futura deverá permitir escolher **Português de Portugal** ou
**English** para o ecrã, OSD, avisos e instruções, guardando a última escolha.
Os nomes dos modelos, protocolos e códigos técnicos conservam a grafia original.
A opção de idioma ainda não está implementada na 1.1.1 e não tem data definida.

## Começar a testar

1. Abre o OSD com **F12 num teclado USB**.
2. Em **Port 1 controls** ou **Port 2 controls**, escolhe a origem do respetivo
   comando: entrada nativa ou `MiSTer USB`. Para uma entrada nativa, seleciona
   globalmente LLAPI ou SNAC e, neste último caso, o protocolo/adaptador correto.
3. Para LLAPI, escolhe **Enhanced** ou **Legacy + Josh rumble**. Em Enhanced,
   escolhe **Enhanced version: 1.2 / 1.3 EXP**. Podes usar versões diferentes em
   P1 e P2. Enhanced permite polling Immediate/Frame e ACK Extended/Standard.
   O valor inicial continua a ser **1.2/Immediate/Extended**. As configurações
   guardadas anteriormente mantêm os mesmos significados.
4. Mantém **Guide: Auto** para interpretar o tipo recebido por LLAPI, ou escolhe
   um guia manual. Seleciona o mapa de referência **3.x** ou **4.x** apenas se
   corresponder ao adaptador e ao seu mapa ativo. `Unknown` usa apenas mapas
   documentados idênticos nas duas referências; diferenças ficam em RAW. A versão do driver e a versão do firmware são escolhas independentes.
5. Para USB, usa **Define joystick buttons** da MiSTer para atribuir South, East,
   West, North, L1/R1, Select/Start, L3/R3 e L2/R2. O desenho USB é sempre
   genérico; as escolhas de guia e mapa LLAPI ficam desativadas nessa porta.
6. Fecha o OSD e observa os dois comandos no ecrã principal. Os testes e dados
   mantêm-se no mesmo dashboard; os submenus servem para configurar as opções.

## Cabos, perfis e identificação

O catálogo representa as **17 famílias do pack de cabos**, PC-FX e breakout,
os **40 ficheiros de layout** do DeviceBuddy consultado e os perfis novos do
catálogo LLAPI partilhado. O OSD oferece **Auto e 56 guias manuais LLAPI/RAW**.
As sete antigas etiquetas USB continuam apenas no catálogo de referência;
a apresentação USB é sempre genérica. Inclui SNES NTT, Jaguar, Coleco, Intellivision, Atari 5200,
Virtual Boy, Vectrex, Pippin, GamePort, paddles e periféricos especiais.

Quarenta e uma famílias LLAPI têm algum conjunto de botões/eixos documentado;
catorze conservam os campos RAW. Um guia não certifica todas as combinações de
cabo, firmware, acessório ou comando. A [matriz completa](docs/CABLE_PROFILE_COVERAGE.md)
indica as associações conhecidas, divergências e limitações por família.

**Pela BlisSTer, o core identifica o tipo/ID enviado pelo adaptador.** O nome
recebido fica separado do guia manual. O campo de cabo descreve a família
compatível; um cabo passivo não fornece uma identidade própria.

**Por USB, o Main envia entradas já processadas e mapeadas.** A interface usada
por este core não transmite nome comercial, VID/PID, presença física ou evento
de hotplug. Por isso, utiliza um desenho genérico e mostra os controlos
recebidos, sem atribuir um modelo comercial. As antigas seleções PS4/PS5/Xbox/
Switch guardadas são ignoradas na porta USB.

Ao observar perda de comunicação LLAPI, o core invalida as entradas. Um relatório
completo de um novo tipo atualiza a identificação e o guia Auto, invalida a
calibração afetada e exige largar e voltar a premir o botão de autofire.
Um guia manual expira na troca de tipo ou numa sessão de perda/reencontro; o
OSD dessa porta regressa a Auto. Pausas intencionais preservam o guia.
Um pedido manual de rumble anterior nunca é repetido. Dois comandos com o mesmo ID só podem
ser distinguidos se for observada uma interrupção entre eles.

## Autofire, analógicos e rumble

| Teste | O que permite verificar |
| --- | --- |
| Botões | O botão no desenho acende ao premir e apaga ao largar; grelha completa de 32 bits e nomes documentados |
| Analógicos | Valores brutos, intervalos mínimo/máximo, posição ajustada, centro, deadzone, inversão e troca de sticks |
| Autofire | Entrada original separada do gerador Hold; 5/10/15/20/30 Hz; contagem de pressões e pulsos; intervalo entre pressões |
| Rumble Legacy | Pedidos finitos do rumble de Josh, comando `1A` |
| Rumble Enhanced 1.2 / 1.3 | Parâmetros `1C`, início `11` e paragem `12`/`18`, com sequência limitada pelo core |
| Rumble USB | Pedido de 250 ms através do Main; ambos os motores, motor grande ou motor pequeno; Stop Both |

A opção **LLAPI auto PSX-N64** começa ligada para LLAPI. Ao detetar de forma
estável um PSX analógico/DualShock ou N64, o core pede um teste de 250 ms uma vez
por sessão e mostra um aviso durante três segundos. No N64 é necessário Rumble Pak. Pequenas falhas
não repetem o teste. A opção pode ser desligada; os testes USB continuam manuais. Os resultados
descrevem comandos ou pedidos enviados; não confirmam o movimento de um motor.
USB requer suporte de rumble no Main e no dispositivo. A calibração só altera a
apresentação: os dados originais continuam visíveis e o adaptador não é reconfigurado.

A deteção exige relatórios válidos separados por pelo menos 250 ms. Uma troca
de família de comando ou uma perda observada de pelo menos 500 ms permite um
novo teste. Mudar apenas o modo digital/analógico do PSX não repete o rumble;
o ID do PSX digital não o inicia. O teste automático Enhanced usa os bytes
`duration=08` e `level=20`, sem alterar as opções dos testes manuais.

![Avisos simulados de deteção PSX e N64](docs/controller-lab-1.1.1-auto-rumble.png)

Em USB, a observação pausa com o OSD aberto porque o Main suspende ou neutraliza
entradas durante a navegação. **Capture Center usa o último estado observado
antes de abrir o OSD**: deixa os sticks na posição pretendida antes de premir
F12. A calibração existente é conservada. O teste de rumble pode ser iniciado
no próprio OSD.

## Ler as medições

Em LLAPI, Reports/Interval/Max Gap/Age descrevem relatórios recebidos. Em USB,
State Changes/Change Gap/Change Age descrevem alterações observadas nos registos
do Main, que podem atualizar separadamente. **Nenhum desses valores mede
latência física botão→ecrã; as mudanças USB também não medem a frequência HID.**

IDs, palavras de botões, analógicos, modos e parâmetros de rumble aparecem em
hexadecimal. Os contadores e tempos são decimais. Os índices da grelha são
decimais; o campo de botão de autofire apresenta `0X` para indicar hexadecimal.
O último byte LLAPI é **HAT**, não um nono eixo físico. Em USB esse campo é N/A.

## O que muda na 1.3 experimental

Antes de transmitir cada comando ou byte de parâmetros, o driver exige que as
duas linhas estejam continuamente livres durante 3 µs. Uma linha bloqueada
faz disparar a recuperação limitada no tempo, sem repetir automaticamente
comandos de rumble. A correção cobre os vários pontos de início de transmissão,
incluindo polling por frame, onde foi reproduzida a falha na 1.2.

A 1.2 e a Legacy são conservadas sem alterações. A 1.3 usa um módulo separado;
a versão realmente aplicada aparece no ecrã. Não é uma nova versão do firmware
BlisSTer nem uma promessa de menor latência física.

## Atualizar o firmware da BlisSTer

O submenu **Firmware update** usa o updater já preparado, através de um pequeno
serviço no Linux/ARM da MiSTer. O Main oficial é mantido. A comunicação com o
core usa o UART interno; a gravação continua a ser feita por USB.

1. Extrai o pacote completo na raiz do cartão e executa uma vez
   **Scripts → llapi_tool_firmware_install**.
2. No core, entra em **Firmware update** e ativa o modo de atualização.
3. O core para os testes e o rumble, liberta as portas LLAPI e mostra o estado
   do updater no rodapé, mantendo os dois painéis de comandos visíveis.
4. **Check firmware package** verifica o pacote sem gravar. O serviço começa
   em **CHECK-ONLY**; a gravação exige arrancá-lo explicitamente com
   `--enable-flash`, conforme o [manual do updater](firmware/README.md).
5. Escolhe **P1**, **P2** ou **Both**, prepara a operação e confirma cada passo
   de premir/manter/largar RESET seguindo as instruções no ecrã. Cada porta
   exige uma confirmação nova; manter um botão premido não repete a gravação.

O pacote alvo é **3.0.034.1**. A versão instalada permanece **UNKNOWN** porque
não é consultada. P1/P2 são as etiquetas escolhidas pelo utilizador, não uma
identificação física do botão RESET. O resultado de sucesso é o retorno do
programador USB; não é uma verificação independente por leitura da memória.
A instalação, os testes de software e a compilação não gravam uma BlisSTer.

## Validação e limites

A suite verifica perfis, mapeamentos, isolamento P1/P2, falhas, troca de driver,
rearme de autofire, rumble nos fios simulados, entradas USB, raster e integração
com a interface oficial MiSTer. O pacote só aceita um RBF após compilação e
aprovação de setup, hold, recovery, removal e minimum pulse width em todos os
corners exigidos. Cada pacote conserva o SHA da fonte e as evidências originais.

A base
[`43baf2cf76aec7044f2bab724d018a70b2ee937f`](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/commit/43baf2cf76aec7044f2bab724d018a70b2ee937f)
passou a qualificação FPGA no [run 48241414154](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/actions/runs/48241414154),
com todas as categorias de timing aprovadas e margem mínima de setup de
**+0,202 ns**. A revisão arredondada passou os testes locais de geração, seleção,
paleta, eixos, desenhos SNAC, renderer, vídeo completo, adaptadores e preparação
real do projeto, detalhados na [revisão visual](docs/CONTROLLER_ART_ROUNDED.md#validation).
A nova compilação FPGA e a qualificação da distribuição continuam pendentes
para estes desenhos.

**Os ensaios físicos continuam pendentes**, incluindo a gravação de firmware.
As ferramentas de pressão adicional, cartões de memória, EEPROM e configuração
USB do DeviceBuddy não fazem parte deste core. A leitura SNAC limita-se à
[matriz de protocolos nativos](docs/SNAC.md). Os desenhos são
guias ilustrativos; a grelha de bits e os valores brutos são a referência para
observar as entradas. O pacote de fontes conserva o catálogo, o gerador e os
dados ROM do atlas, com as licenças. A utilização real de memória, lógica e
timing tem de ser medida de novo no Quartus para esta revisão.

A regeneração do atlas exige **Pillow 13.0.0**, fixado em
`requirements-art.txt`; outras versões são recusadas porque podem rasterizar
as mesmas formas de maneira diferente. O [manual técnico](README.md#build-and-verification)
mostra como instalar essa dependência num ambiente temporário. A preparação do
projeto Quartus verifica os hashes das ROMs sem precisar de Pillow.

Os píxeis ficam em `rtl/controller_art_pixels.mem`: **860 160 palavras binárias
de cinco bits**, com cinco dígitos e uma mudança de linha LF por palavra, lidas
com `$readmemb` na simulação. O Quartus inicializa a mesma ROM M10K através de
`ram_init_file` e do ficheiro `rtl/controller_art_pixels.mif`, excluindo da
síntese o inicializador usado pela simulação. A preparação do projeto compara
todos os endereços e valores entre MIF e MEM; rejeita lacunas, sobreposições,
larguras erradas e dados incompletos, mesmo com hashes atualizados. Ambos os
ficheiros seguem no arquivo das fontes. Os metadados continuam a usar palavras
hexadecimais de 16 bits: o esquema 2 ocupa bits anteriormente reservados para
as cores dos botões em repouso. As 83 ilustrações conservam essa capacidade;
as curvas das carcaças e os contornos discretos ficam gravados na ROM, mantendo
as posições, os mapeamentos e as cores dos controlos que respondem à entrada.

Consulta também o [manual técnico](README.md), as [imagens do OSD](docs/OSD_PREVIEWS.md)
e os [créditos e licenças](NOTICE.md).
