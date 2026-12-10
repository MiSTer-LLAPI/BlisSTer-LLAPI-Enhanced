# Cabos, perfis e limites de interpretação

Este catálogo descreve o que o Controller Lab 1.2.0 consegue **identificar, apresentar e
rotular**. A existência de um nome, de um cabo ou de um guia visual não demonstra
que um periférico foi ensaiado na BlisSTer. Nenhum conjunto cabo/controlador foi
validado fisicamente neste trabalho. Os ensaios incluídos verificam a lógica de
apresentação e a separação entre fontes de dados em simulação.

Esta matriz descreve o catálogo **LLAPI/BlisSTer e USB**. Os leitores SNAC usam
seleção explícita de protocolo, mapas nativos e limites de adaptador separados,
documentados em [SNAC.md](SNAC.md); a existência de um guia LLAPI não acrescenta
automaticamente esse protocolo ao leitor SNAC.

A tabela de identidades mantém 85 entradas de enumeração, incluindo os estados
sem deteção, os valores ambíguos e variantes com apresentação apenas RAW. O menu
LLAPI tem Auto, RAW e 55 famílias LLAPI. **USB usa sempre o painel genérico**,
com direções, South/East/West/North, Select/Start, L/R, cliques e gatilhos lógicos;
não existe um seletor USB por marca ou modelo. As fontes cobrem os 40 ficheiros
de layout existentes no commit
DeviceBuddy consultado. Isto constitui cobertura de catálogo; os mapas de bits
continuam parciais nos casos descritos abaixo.

Os dados factuais estão em [controller_maps.json](../controller_maps.json) e
[profiles.json](../profiles.json). Os dois módulos de descrição são gerados por
[generate_controller_maps.py](../tools/generate_controller_maps.py). Os dados
incluem fontes por mapa, campos desconhecidos e uma marca de validação física
falsa. Não incluem código, imagens, coordenadas ou desenho de controladores do
DeviceBuddy.

## Três escolhas independentes

| Escolha | O que altera | O que não estabelece |
|---|---|---|
| Transporte Legacy / Enhanced 1.2 / Enhanced 1.3X | Driver que comunica pela porta LLAPI | Versão de firmware do adaptador ou disposição dos botões |
| Namespace de IDs Current / Legacy | Interpretação explícita das colisões históricas de IDs11/12 | Deteção automática de firmware |
| Button map — Auto, 3.x, 4.x ou Raw | Associações de botões e eixos usadas na apresentação | Firmware instalado, mapa alternativo ativo ou identidade de um dispositivo USB |

**Auto é o mapa inicial.** O core compara a posição e o nome de cada campo nas
duas referências. Das 55 famílias LLAPI, 20 têm conjuntos documentados iguais,
12 partilham apenas alguns campos e 23 não têm campos em comum. As quatro
direções descodificadas pelo driver e o byte HAT conservam os nomes do transporte.

Quando as referências trocam posições, premir todos os botões trocados em
conjunto pode dar um resultado inequívoco. O desenho reconhece A+B na NES,
X+Y na SNES, C+Z no Mega Drive de seis botões, III+IV+VI no PC Engine de seis
botões e Select+Start no Virtual Boy. Os valores brutos não mudam.

Para distinguir X de Y na SNES, prime apenas X e observa a grelha. Em **F12 →
Controller settings**, escolhe o jogador em **Edit port**. Em **Button map**,
escolhe **3.x** para B03 ou **4.x** para B02. O mapa **Raw** mantém a
ilustração sem destaques. O guia **Diagram → RAW** apresenta a grelha em vez
da ilustração. Os 32 indicadores mantêm-se disponíveis em ambos os casos.

FW3 usa a folha global do fornecedor, os perfis partilhados existentes e os
ficheiros RetroArch v3.24 ligados pela página Downloads do fornecedor. FW4 usa
as associações do DeviceBuddy onde são verificáveis e a folha global nos
perfis que não têm um layout Buddy correspondente. As divergências não são
prova de uma mudança geral entre versões: a seleção escolhe **a referência
documentada**, e os casos específicos estão registados no JSON e nesta página.

Os nomes pressupõem o mapa normal do adaptador. Um mapa global, alternativo ou
personalizado pode alterar os bits. Use o guia RAW quando o mapa ativo não for
conhecido ou não corresponder às referências documentadas. Os guias não enviam comandos de configuração e não remapeiam dados.

## Famílias oficiais de cabo

O [pack oficial de 17 cabos][cables] é a base desta lista. O cabo PC-FX artesanal
e a placa breakout são extensões documentadas separadamente. A coluna de guias
indica uma família de apresentação, nunca uma deteção elétrica do cabo.

| Cabo / família | Controladores ou variantes documentados | Guias disponíveis e limites relevantes |
|---|---|---|
| Virtual Boy | Virtual Boy | Guia32. Referências divergem em Select/Start. |
| Super Nintendo | SNES, SNES NTT, Super Scope | Guias3/4/50. SNES NTT é ID47; Super Scope mantém campos RAW sem atribuição verificada. |
| Nintendo NES | NES, VAUS/Arkanoid, Zapper, Power Pad | Guias2/40/50/51. Zapper não implica funcionamento em LCD: o fornecedor documenta restrições CRT. |
| Dreamcast | Pad, ASCII pad, Twin Stick, fishing rod, maracas, light gun | Guias29/45/46/47/50. Subconjunto do pad e template de maracas; restantes campos RAW. O fornecedor limita a compatibilidade anunciada a acessórios OEM. |
| Wii accessory port | Classic, Nunchuk, MotionPlus, guitarra, bateria, DJ Hero, uDraw | Guias30/36/52/53/54/55. Classic e Nunchuk têm associações parciais; MotionPlus mantém a identidade e os dados RAW. |
| DB9 retro / Atari | Mega Drive3/6, SMS, Atari, C64/Amiga, CD32, Coleco/SAC, Intellivision, 3DO, paddles e variantes | Guias5/6/7/18/19/20/22/23/24/25/26/27/37/38/39/41/42/43/56. A partilha de conector não garante a mesma pinagem ou protocolo. GX4000 e Atari Driving permanecem RAW. |
| PlayStation | Digital, DualShock, DualShock2, NeGcon, JogCon, flight stick e guitarra | Guias10/11/31/49/50. DS tem nomes do relatório básico; pressão adicional é outra consulta. NeGcon/JogCon e variantes sem mapa confirmado continuam RAW. |
| Saturn | Digital, 3D/analog, sticks, wheel e gun | Guias8/9/50. Nomes de botões e eixos do pad; não se presume um mapa específico de Mission Stick ou gun. |
| TurboGrafx-16 | Controladores 2/3/6 botões | Guias14/15. Variantes3 botões não ganham uma associação não documentada. |
| PC Engine | Controladores 2/3/6 botões | Guias14/15; conector distinto do TG16. A referência PCE Buddy difere do mapa global no grupoIII/IV/VI. |
| GameCube | Pad e wheel | Guias13/48. Pad com sticks/triggers e cliques conforme referência; wheel conserva dados RAW. |
| Pippin Atmark | Pad e dispositivo apontador | Guia34. Botões e bytes da trackball identificados; não há conversão em coordenadas físicas. |
| Jaguar | Pad com teclado, variantes Pro | Guia17 com mapa partilhado verificado documentalmente. Não se inventam botões extra das variantes. |
| Nintendo64 | Pad | Guia12, stick e botões C. A existência do guia não certifica rumble nem acessórios. |
| DB15 retro: NeoGeo / 5200 / Famicom | NeoGeo AES/CD, Atari5200/Trak-Ball, Famicom/NTT/Arkanoid/Family Trainer | Guias16/21/40/51. Seleção de família é explícita; Famicom NTT ID71 não recebe o mapa SNES NTT47. Campos conflituosos de5200 FW4 ficam RAW. |
| Vectrex | Pad analógico | Guia33 e identidadeID5; mapa de botões/eixos ainda RAW. |
| PC GamePort DB15 | Joysticks analógicos; famílias digitais Gravis, Sidewinder e Hammerhead | Guia35 tem o subconjunto analógico Buddy. O fornecedor restringe alguns protocolos digitais ao firmware 2.0 do Gamer-Pro original; não se infere suporte BlisSTer/GPA. |
| PC-FX artesanal, fora do pack17 | PC-FX | Guia28 e mapa da folha global. |
| HDMI breakout, acessório separado | Ligações DIY / arcade e adaptadores especiais | Dados RAW e identidade quando fornecida. Exige montagem e pinagem adequadas; não há autodeteção de um cabo especial. |

CD-I tem um guia manual44 e um template Buddy com três botões. A lista do pack
não estabelece um cabo CD-I específico. A apresentação indica `CD-I / SPECIAL
ADAPTER`, sem inventar um acessório comercial do pack.

As páginas do fornecedor são a evidência do catálogo, não um teste de todas as
combinações em LLAPI. Ver os links de cada família no campo `official_cables`
do JSON. As restrições específicas estão também nas páginas [Dreamcast][dc],
[GamePort][gameport], [NES][nes], [Wii][wii] e [acessórios][accessories].

## Referências de botão e eixo por guia

A tabela seguinte conta **associações conhecidas do corpo do relatório**:
botões0–23 e eixos0–7. Exclui os quatro bits direcionais derivados e HAT, comuns
ao transporte. `—` significa que os campos permanecem RAW. Uma contagem não
significa que o comando físico possui todos esses campos; um guia de família
pode incluir controlos opcionais. A cobertura de ensaio físico é pendente para
todas as linhas.

| Guia | Família | Auto: botões/eixos | FW3: botões/eixos | FW4: botões/eixos | Layout Buddy associado |
|---:|---|---:|---:|---:|---|
| 1 | RAW | — | — | — | — |
| 2 | NES | 2/0 | 4/0 | 4/0 | nintendo |
| 3 | SNES | 6/0 | 8/0 | 8/0 | supernintendo |
| 4 | SNES NTT KEYPAD | 23/0 | 23/0 | 23/0 | — |
| 5 | MEGA DRIVE 3BTN | 3/0 | 4/0 | 4/0 | genesis3 |
| 6 | MEGA DRIVE 6BTN | 6/0 | 8/0 | 8/0 | genesis6 |
| 7 | MASTER SYSTEM | 2/0 | 2/0 | 2/0 | — |
| 8 | SATURN DIGITAL | 9/0 | 9/0 | 9/0 | saturn |
| 9 | SATURN ANALOG | 9/4 | 9/4 | 9/4 | saturnanalog |
| 10 | PSX / DUALSHOCK | 12/4 | 12/4 | 12/4 | playstation |
| 11 | PSX DUALSHOCK 2 | 12/4 | 12/4 | 12/4 | playstation |
| 12 | NINTENDO 64 | 10/2 | 10/2 | 10/2 | nintendo64 |
| 13 | GAMECUBE | 6/6 | 6/6 | 8/6 | gamecube |
| 14 | PCE / TG16 2BTN | 4/0 | 4/0 | 4/0 | tg16, turbografix16 |
| 15 | PCE / TG16 6BTN | 5/0 | 8/0 | 8/0 | pce |
| 16 | NEO GEO | 2/0 | 6/0 | 2/0 | neogeo |
| 17 | JAGUAR | 17/0 | 17/0 | 17/0 | jaguar |
| 18 | COLECOVISION | 14/0 | 14/0 | 14/0 | — |
| 19 | COLECO SAC | 16/0 | 16/0 | 16/0 | — |
| 20 | INTELLIVISION | 15/2 | 15/2 | 15/2 | — |
| 21 | ATARI 5200 | 13/0 | 17/2 | 15/0 | atari5200 |
| 22 | ATARI 7800 | 2/0 | 2/0 | 2/0 | atari7800 |
| 23 | ATARI KEYPAD | 12/0 | 12/0 | 12/0 | — |
| 24 | ATARI 2600 | 1/0 | 1/0 | 1/0 | atari2600 |
| 25 | GX4000 | — | — | — | — |
| 26 | AMIGA CD32 | 7/0 | 7/0 | 7/0 | — |
| 27 | 3DO | 7/0 | 7/0 | 7/0 | 3do |
| 28 | PC-FX | 8/0 | 8/0 | 8/0 | — |
| 29 | DREAMCAST | 5/4 | 5/4 | 7/4 | dreamcast |
| 30 | WII CLASSIC | 10/6 | 10/6 | 11/6 | wiicontroller |
| 31 | NEGCON | — | — | — | — |
| 32 | VIRTUAL BOY | 8/0 | 10/0 | 10/0 | virtualboy |
| 33 | VECTREX | — | — | — | — |
| 34 | PIPPIN ATMARK | 9/2 | 9/2 | 9/2 | pippin |
| 35 | PC GAMEPORT | — | — | 4/4 | gameport |
| 36 | WII NUNCHUK | 2/0 | 2/2 | 2/2 | nunchuck |
| 37 | ATARI PADDLES | 2/2 | 2/2 | 2/2 | ataripaddles |
| 38 | GEMINI PADDLES | — | — | 1/1 | geminipaddle |
| 39 | SMS PADDLE | — | — | 1/1 | hpd |
| 40 | ARKANOID / VAUS | — | — | 1/1 | vaus |
| 41 | BALLY ASTROCADE | — | — | 1/1 | bally |
| 42 | XE-1 AP | — | — | 4/2 | xe1 |
| 43 | FM TOWNS | — | — | 4/0 | towns |
| 44 | PHILIPS CD-I | — | — | 3/0 | cdi |
| 45 | DC MARACAS | — | — | 5/2 | CD_MARACA |
| 46 | DC TWIN STICK | — | — | — | — |
| 47 | DC FISHING ROD | — | — | — | — |
| 48 | GAMECUBE WHEEL | — | — | — | — |
| 49 | JOGCON | — | — | — | — |
| 50 | LIGHT GUN | — | — | — | — |
| 51 | POWER PAD / FC | — | — | — | — |
| 52 | WII GUITAR | — | — | — | — |
| 53 | WII DRUMS | — | — | — | — |
| 54 | DJ HERO | — | — | — | — |
| 55 | UDRAW TABLET | — | — | — | — |
| 56 | ATARI DRIVING | — | — | — | — |

## Diferenças e lacunas que não devem ser escondidas

| Família | Referências e decisão implementada |
|---|---|
| NES | v3.24: B0/A1. Buddy: A0/B1. A folha global mantém B0/A1. O utilizador escolhe explicitamente a referência; não existe deteção automática desta diferença. |
| SNES | v3.24 e folha global: Y2/X3. Buddy: X2/Y3. O guia SNES NTT usa o seu próprio mapa partilhado e não herda essa troca. |
| Mega Drive3/6 | v3.24 usa C7 e Z6 no pad6. Buddy usa C6 e Z7. Mode é bit4 no guia6. Bits de variantes M30 não são atribuídos ao pad original. |
| NeoGeo | v3.24 liga A0/C1/D2/B3; a folha global indica A0/B1/C2/D3 e o template Buddy não nomeia as faces. FW4 conserva essas faces RAW e identifica apenas Select/Start. |
| Atari5200 | A folha global/perfil partilhado usa Start4/Pause5 e X0/Y1. Buddy troca ambos os pares. FW4 conserva esses quatro campos RAW; o teclado permanece nomeado. |
| Jaguar / Coleco | Os ficheiros v3.24 têm divergências e, em Coleco, chaves repetidas. O core usa a folha atual e o mapa partilhado documentado, sem promover o autoconfig defeituoso a verdade do protocolo. |
| GameCube | O autoconfig v3.24 liga triggers a eixos6/7; a folha global e a implementação de API referem Z/Rz, bytes2/5. O guia usa 2/5 e mantém a divergência documentada. |
| PCE6 | Global: V2/VI3/IV6/III7. Buddy PCE: V2/IV3/III6/VI7. A seleção de referência torna a diferença explícita. |
| Dreamcast | Buddy e v3.24 apresentam A0/B1/X2/Y3; a folha global troca estes nomes. A referência do pad usa os dois primeiros; não generaliza para todos os acessórios. |
| Virtual Boy | A folha global usa Select4/Start5; Buddy usa Start4/Select5. Os dois conjuntos estão explícitos. |
| Nunchuk | O eixo principal está X0/Y1 na folha e Y0/X1 no template. O core rotula a referência selecionada, mas não recombina os valores repartidos do acelerómetro. |
| Wii Classic | As entradas L3/R3 do template não representam botões físicos do Classic e foram excluídas. Home é bit18 na referência 4. |
| PS5 e USB modernos | O template PS5 repete um bit para duas faces; outros templates USB têm offsets específicos e campos incompletos. Nenhum desses offsets é aplicado ao fluxo normalizado de MiSTer Main. |

Permanecem sem mapa físico completo os guias GX4000, Vectrex, NeGcon, JogCon,
Dreamcast Twin Stick/fishing rod, GameCube wheel, light guns, Power Pad/Family
Trainer, guitarra/bateria/DJ Hero/uDraw e Atari Driving. A identificação e os
valores RAW são úteis para recolher evidência para uma atualização posterior.

No Coleco Super Action, o teclado e os quatro botões têm referências; a
associação do spinner não é inventada. No GamePort, um guia analógico não
ativa protocolos digitais especiais. No XE-1 AP e nas maracas, apenas o
subconjunto nomeado e cruzado nas fontes é apresentado.

ID0 continua `NO DETECTION` no contrato LLAPI usado pelo core. O guia manual
Atari2600 não altera esse comportamento nem transforma uma resposta inválida
em deteção válida. ID255 é procura/sem relatório. IDs12/66 são dependentes de
namespace/firmware: ficam RAW em Auto, exceto a interpretação Legacy12
explicitamente escolhida. O tipo bruto permanece visível mesmo quando o
utilizador seleciona um guia diferente.

## Teclados e os perfis partilhados existentes

O catálogo existente dos cores LLAPI já inclui Coleco1, Atari7800=4,
Atari5200=6, Jaguar11, Intellivision14, SAC34, AtariKeypad43 e SNESNTT47.
Este core mantém essas identidades e usa a [documentação técnica partilhada][shared]
como uma das fontes. Não confunde o ID47 do SNES NTT com o ID46 do GamePort.

| Posições RAW | Associação de teclado |
|---|---|
| 8–16 | Teclas1–9 |
| 17/18/19 | `*` / `0` / `#` nos guias com este teclado |
| Intellivision17/19 | Clear / Enter |
| AtariKeypad17/18/19 | K10 / K11 / K12; o guia não presume uma legenda física específica |
| SNESNTT20/21/23 | Ponto / C / End communication |
| SNESNTT22 | Sem associação documentada: permanece RAW |

As teclas Famicom NTT71 não recebem este mapa por analogia. Variantes
Flashback, trackballs, sticks e outros IDs conhecidos também não herdam um
mapa apenas porque pertencem à mesma marca.

## USB direto na MiSTer

O caminho USB recebe os valores normalizados por MiSTer Main. Não lê os bytes
HID nativos do dispositivo e não usa offsets dos templates USB Buddy.
O contrato do core é a ordem `J1` seguinte, configurada pelo utilizador em
**Define joystick buttons**:

| Bits | Papéis no core |
|---|---|
| 0/1/2/3 | Right / Left / Down / Up, definidos pela ABI Main |
| 4/5/6/7 | South / East / West / North |
| 8/9 | L1 / R1 |
| 10/11 | Select / Start |
| 12/13 | L3 / R3 |
| 14/15 | L2 / R2 |

O painel USB mantém estes nomes lógicos para todos os dispositivos. Os antigos
sete guias USB por marca não aparecem no menu e uma seleção antiga guardada não
altera a apresentação genérica. Os dados de referência desses guias permanecem
no catálogo de origem para rastreabilidade; não identificam nem selecionam um
modelo USB no Controller Lab 1.2.0. Os papéis podem não ter um botão físico
equivalente em determinado comando. Os bits 16–31 permanecem numerados e ativos.

Os oito valores USB normalizados são LX, LY, LT, RX, RY, RT, paddle e delta
bruto de spinner. A posição A8 é `N/A`, pois este caminho não entrega um HAT
físico independente. A orientação/conversão numérica é definida pelo helper
USB do core, não pelo mapa de firmware Buddy. A escolha FW3/FW4 não altera os
nomes USB.

**Auto de perfil aplica-se apenas a LLAPI.** No USB, a identidade é sempre
`USB / GENERIC INPUT` e o guia é `USB GENERIC PAD`. Estes sinais do Main não
fornecem fabricante, VID/PID, modelo, ligação ou evento de troca física. Uma
mudança de valores não permite inferir que foi ligado outro modelo de comando.
Não há auto-rumble por identificação no caminho USB; o teste USB é explícito.

## Desenho e troca de comando

No LLAPI, Auto segue o ID recebido. Uma seleção manual aplica-se ao comando
atual e é descartada quando a lógica de seguimento identifica uma nova ligação
ou outro tipo; o próximo comando volta a Auto. A identidade bruta recebida
permanece visível mesmo durante uma seleção manual.

Na revisão 1.2.0, a ilustração de família vem de um atlas original e é escolhida
pelo ID/guia, independentemente do mapa do firmware. O mapa documentado continua
a determinar que entradas podem acender as faces, Start/Select, ombros,
gatilhos, cliques dos sticks e teclas. Os pads de seis botões e as quatro teclas
C do N64 conservam os seus controlos distintos. Os analógicos seguem os nomes
dos eixos da referência, incluindo ordens de bytes diferentes.

Todos os desenhos incluem 32 indicadores RAW independentes, também para bits
sem posição física documentada. Quando o mapa é desconhecido ou ambíguo, o
desenho mantém a identidade selecionada, sem inventar associações para os seus
controlos. A grelha e os valores
brutos mantêm-se disponíveis no mesmo ecrã. Os controlos e os nomes provêm de
uma captura coerente por frame; uma troca não mistura o desenho novo com os
botões do frame anterior.

## Verificação e atualização

Os testes simulados verificam separadamente resolução de Auto, preservação da
identidade recebida, as entradas do catálogo, divergências FW3/FW4, associações
comuns por campo, posições do teclado NTT, lacunas explícitas, nomes USB
normalizados e isolamento das fontes. O teste de mapas percorre todas as 64
entradas internas por quatro fontes e quatro referências para detetar saídas
indefinidas ou retenção acidental; isto inclui entradas históricas que o menu
já não expõe.

`diagram_tb` exercita botões individualmente, incluindo PSX L3/R3/L2/R2,
Sega de seis botões, N64 C/Z e teclados. Verifica ainda que controlos distintos
não acendem a mesma posição em 56 guias RAW/LLAPI e três referências. O teste de
vídeo observa a saída RGB pública e os 32 indicadores de cada porta, além da
cadência, sincronismos, isolamento entre portas e coerência dos frames.

Para verificar que os módulos correspondem aos dados:

```sh
python3 Utilities/LLAPI-Tool/tools/generate_controller_maps.py --check
python3 Utilities/LLAPI-Tool/tools/generate_controller_art.py --check
```

Após uma alteração factual em JSON, gerar os módulos sem `--check` e executar
`profiles_tb`, `controller_maps_tb`, `art_select_tb`, `art_render_tb`, `diagram_tb`
e `video_tb` pelo runner de diagnóstico. O staging verifica os hashes e formatos
das ROMs e conserva os geradores no arquivo de fontes. Para acrescentar
uma associação é necessário registar uma fonte ou um ensaio físico identificável;
um desenho visual ou uma semelhança de família não bastam.

Continuam pendentes os ensaios físicos de cada cabo, controlador, firmware e
modo de mapeamento. Os resultados de compilação e temporização do FPGA devem ser
consultados nos artefactos da distribuição correspondentes ao commit publicado;
a cobertura documental deste catálogo não substitui esses resultados.

## Fontes e reprodução

| Fonte | Revisão / papel |
|---|---|
| [Pack oficial de cabos][cables] e páginas individuais | Catálogo de famílias e restrições específicas |
| [DeviceBuddy controllers][buddy] | Commit `ebebde02951e61784d5d69d52e54f45d07fdb6ca`; 40 nomes de ficheiro e associações factuais, sem código/art copiados |
| [Downloads Bliss-Box][downloads] | Liga explicitamente DeviceBuddy e o fork de autoconfig usado como fonte 3.x |
| [Autoconfig ligado pelo fornecedor][fw3] | Commit `9eb9abc56a3a7098d8e8f332d0983c8469982cb0`; ficheiros com cabeçalho Firmware v3.24 |
| [Folha global de mapeamento, CSV][global] | Secção Version 3&4, linhas 50–81; SHA-256 `c1e6dc6fca384ba41778ec0550f4cdb50709c3a15bf334048b74dc4532295a20` |
| [Perfis partilhados SNES][shared] | Commit `5ab70f6d6a86ef5614d9fa6147847639dc31c4d0`; mapa dos oito perfis físicos e digest da folha |
| [Catálogo distribuído LLAPI][catalog] | Commit `7767a81c2d942af7544012850068fb7643bcceab`; âmbito dos perfis partilhados existentes |
| [PadForge BlissBoxControllers][padforge] | Commit `3195095b3aa5270ce809db5c5bd98bf6cc951bee`; implementação ligada pelo fornecedor, usada para cruzamento factual |
| [MiSTer Main user_io][main] | Commit `6e943e565776eef92f198bf2d60fae41c66c1cf7`; ABI de direções e início dos botões normalizados |
| [Integração Bliss-Box][integration] | Protocolo LLAPI e distinção dos comandos/API |

O ficheiro `controller_maps.json` contém ainda o URL exato de cada layout e
autoconfig usado por um mapa. O JSON, o gerador e os módulos são trabalho
original deste projeto. Não contêm binários de firmware nem reutilização dos
desenhos ou do código DeviceBuddy.

[cables]: https://bliss-box.com/products/all-adapter-cables-aka-snac-cable
[buddy]: https://github.com/ulao/DeviceBuddy/tree/ebebde02951e61784d5d69d52e54f45d07fdb6ca/controllers
[downloads]: https://bliss-box.com/pages/downloads
[fw3]: https://github.com/SteveFox1620/retroarch-joypad-autoconfig/tree/9eb9abc56a3a7098d8e8f332d0983c8469982cb0/dinput
[global]: https://docs.google.com/spreadsheets/d/1Bk3j5kaKfV1tOfzCq3GLKFsff027RdmwOuSfBLM3Ims/export?format=csv
[shared]: https://github.com/MiSTer-LLAPI/SNES_MiSTer/blob/5ab70f6d6a86ef5614d9fa6147847639dc31c4d0/llapi/CONTROLLER_PROFILES.md
[catalog]: https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer/blob/7767a81c2d942af7544012850068fb7643bcceab/docs/LLAPI-Controller-Profiles-Catalog/README.pt.md
[padforge]: https://github.com/hifihedgehog/PadForge/blob/3195095b3aa5270ce809db5c5bd98bf6cc951bee/PadForge.Engine/Common/BlissBox/BlissBoxControllers.cs
[main]: https://github.com/MiSTer-devel/Main_MiSTer/blob/6e943e565776eef92f198bf2d60fae41c66c1cf7/user_io.cpp
[integration]: https://bliss-box.com/pages/integration
[dc]: https://bliss-box.com/pages/dreamcasttousb
[gameport]: https://bliss-box.com/pages/GameporttoUSB
[nes]: https://bliss-box.com/pages/NEStoUSB
[wii]: https://bliss-box.com/pages/wiitousb
[accessories]: https://bliss-box.com/pages/accessories
