# LLAPI Tool 0.3 — laboratório de comandos para MiSTer

O LLAPI Tool é um core independente de diagnóstico. Apresenta **P1 e P2 no mesmo
ecrã**, com botões, analógicos, identificação disponível, estatísticas, autofire
e rumble. Cada porta escolhe **BlisSTer/LLAPI** ou **USB através do Main da
MiSTer**. Não precisa de ROM nem de SDRAM.

O pacote destina-se a:

`_SNAC+LLAPI Enhanced/_Utilities/LLAPI_Tool_13_Experimental_20261205.rbf`

Depois de instalado, abre **SNAC+LLAPI Enhanced → Utilities → LLAPI Tool 13 Experimental**.
O LLAPI Tool anterior, com Legacy e 1.2, continua disponível na mesma pasta.
Na instalação manual, coloca o conteúdo do pacote na raiz do cartão da MiSTer.
As fontes, licenças e resultados da compilação acompanham o pacote. O estado
experimental e os testes físicos pendentes estão registados por build.

![Ecrã de simulação com BlisSTer e USB](docs/dashboard-usb-simulation-2x.png)

Esta imagem é uma captura da simulação do renderer, com dados de exemplo.
O perfil PS5 foi escolhido manualmente. Não é uma fotografia de comandos ligados
a hardware nem uma medição de latência.

## Começar a testar

1. Abre o OSD com **F12 num teclado USB**.
2. Em **Port 1 controls** ou **Port 2 controls**, escolhe a origem do respetivo
   comando: `BlisSTer LLAPI` ou `MiSTer USB`.
3. Para LLAPI, escolhe **Enhanced** ou **Legacy + Josh rumble**. Em Enhanced,
   escolhe **Enhanced version: 1.2 / 1.3 EXP**. Podes usar versões diferentes em
   P1 e P2. Enhanced permite polling Immediate/Frame e ACK Extended/Standard.
   O valor inicial continua a ser **1.2/Immediate/Extended**. As configurações
   guardadas anteriormente mantêm os mesmos significados.
4. Mantém **Guide: Auto** para interpretar o tipo recebido por LLAPI, ou escolhe
   um guia manual. Seleciona o mapa de referência **3.x** ou **4.x** apenas se
   corresponder ao adaptador e ao seu mapa ativo. `Unknown` conserva os índices
   brutos. A versão do driver e a versão do firmware são escolhas independentes.
5. Para USB, usa **Define joystick buttons** da MiSTer para atribuir South, East,
   West, North, L1/R1, Select/Start, L3/R3 e L2/R2. Depois escolhe o guia manual
   pretendido, por exemplo PS5, Xbox One ou Switch.
6. Fecha o OSD e observa os dois comandos no ecrã principal. Os testes e dados
   mantêm-se no mesmo dashboard; os submenus servem para configurar as opções.

## Cabos, perfis e identificação

O catálogo representa as **17 famílias do pack de cabos**, PC-FX e breakout,
os **40 ficheiros de layout** do DeviceBuddy consultado e os perfis novos do
catálogo LLAPI partilhado. Há **Auto e 63 guias manuais**: RAW, 55 famílias LLAPI
e sete famílias USB. Inclui SNES NTT, Jaguar, Coleco, Intellivision, Atari 5200,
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
de hotplug. Por isso, PS4/PS5/Xbox/Switch são guias manuais e o ecrã diz
explicitamente que a identidade e a presença não estão disponíveis.

Ao observar perda de comunicação LLAPI, o core invalida as entradas. Um relatório
completo de um novo tipo atualiza a identificação e o guia Auto, invalida a
calibração afetada e exige largar e voltar a premir o botão de autofire.
Rumble nunca recomeça automaticamente. Dois comandos com o mesmo ID só podem
ser distinguidos se for observada uma interrupção entre eles.

## Autofire, analógicos e rumble

| Teste | O que permite verificar |
| --- | --- |
| Botões | Palavra de 32 bits, grelha individual e nomes documentados para o mapa escolhido |
| Analógicos | Valores brutos, intervalos mínimo/máximo, posição ajustada, centro, deadzone, inversão e troca de sticks |
| Autofire | Entrada original separada do gerador Hold; 5/10/15/20/30 Hz; contagem de pressões e pulsos; intervalo entre pressões |
| Rumble Legacy | Pedidos finitos do rumble de Josh, comando `1A` |
| Rumble Enhanced 1.2 / 1.3 | Parâmetros `1C`, início `11` e paragem `12`/`18`, com sequência limitada pelo core |
| Rumble USB | Pedido de 250 ms através do Main; ambos os motores, motor grande ou motor pequeno; Stop Both |

Os testes de rumble começam apenas por uma ação explícita. Os resultados
descrevem comandos ou pedidos enviados; não confirmam o movimento de um motor.
USB requer suporte de rumble no Main e no dispositivo. A calibração só altera a
apresentação: os dados originais continuam visíveis e o adaptador não é reconfigurado.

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

**Os ensaios físicos continuam pendentes**, incluindo a gravação de firmware.
As ferramentas de pressão adicional, cartões de memória, EEPROM e configuração
USB do DeviceBuddy não fazem parte deste core. Os desenhos são guias ilustrativos; a grelha de bits e os
valores brutos são a referência para observar as entradas.

Consulta também o [manual técnico](README.md), as [imagens do OSD](docs/OSD_PREVIEWS.md)
e os [créditos e licenças](NOTICE.md).
