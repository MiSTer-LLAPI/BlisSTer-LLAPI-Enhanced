# Controller Lab — Tutoriels et assistance

Langue du tutoriel: [English](Tutorial-en.md) · [Português](Tutorial-pt.md) · [Español](Tutorial-es.md) · **Français** · [Deutsch](Tutorial-de.md) · [Italiano](Tutorial-it.md) · [日本語](Tutorial-ja.md)

**MISTER FPGA · CONTROLLER LAB**

## Branchez votre manette. Visualisez chaque entrée.

Choisissez USB, LLAPI ou SNAC, vérifiez les boutons et les sticks, puis apprenez à interpréter les résultats. Commencez par votre type de connexion, puis effectuez les tests dont vous avez besoin.

[Démarrage rapide](#1-installer-et-ouvrir-controller-lab) · [Choisir une connexion](#2-choisir-la-connexion-de-votre-manette) · [Effectuer les tests](#5-tester-les-boutons-les-sticks-lautofire-et-la-vibration) · [Dépannage](#dépannage)

<strong>Mise à jour pour la révision de développement 1.1.3.</strong> Le téléchargement public vérifié le 9 décembre 2026 est toujours la version <strong>1.1.2</strong>. Les sélecteurs de source du menu principal, l’écran <code>INSERT CONTROLLER</code> et le dessin N64 remanié présentés dans ce guide appartiennent à la version 1.1.3, qui n’est pas encore disponible sous forme de paquet public validé. Si vous utilisez la version 1.1.2, consultez le tableau des noms de menus ci-dessous.

## Qu’est-ce qui change dans la version 1.1.3 ?

<ul><li><strong>Choisir les entrées dans le menu principal :</strong> <code>User port mode</code>, <code>P1 input</code> et <code>P2 input</code> rendent visible la sélection USB, LLAPI et SNAC.</li><li><strong>Lire les sources sélectionnées sur le tableau de bord :</strong> l’en-tête indique l’entrée de chaque joueur et l’adaptateur natif, le cas échéant.</li><li><strong>Attendre une manette LLAPI :</strong> <code>INSERT CONTROLLER</code> remplace le dessin lorsqu’une entrée LLAPI activée ne reçoit aucun rapport valide.</li><li><strong>Découvrir le dessin N64 remanié :</strong> une poignée centrale plus longue, des poignées extérieures plus courtes et un guide de stick octogonal rendent la manette plus facile à reconnaître. Les tests des boutons et des axes gardent leur signification.</li></ul><p>La dernière révision affine l’illustration N64. Les dessins Saturn et le fonctionnement des tests USB, LLAPI et SNAC restent inchangés.</p>

### Vous utilisez le paquet 1.1.2 disponible ?

<p>Le paquet public 1.1.2 utilise les anciens noms de menus ci-dessous. Les sélections d’entrée se trouvent dans <code>Connections</code> et <code>Controllers</code> ; les nouveaux sélecteurs du menu principal et l’écran <code>INSERT CONTROLLER</code> nécessitent la version 1.1.3.</p><div class="cl-table-wrap"><table><thead><tr><th>Dans le menu de la version 1.1.2 installée</th><th>Dans ce guide 1.1.3</th></tr></thead><tbody><tr><td><code>Connections</code></td><td><code>LLAPI / SNAC setup</code></td></tr><tr><td><code>Connections → User port</code></td><td><code>User port mode</code> dans le menu principal</td></tr><tr><td><code>Controllers → Edit port → Source: User port / MiSTer USB</code></td><td><code>P1 input</code> / <code>P2 input</code> dans le menu principal, avec <code>LLAPI</code> ou <code>SNAC</code> et <code>USB (MiSTer)</code></td></tr><tr><td><code>Connections → Protocol</code></td><td><code>SNAC system</code></td></tr><tr><td><code>Controllers</code></td><td><code>Controller settings</code></td></tr><tr><td><code>Guide</code></td><td><code>Diagram</code></td></tr><tr><td><code>Driver</code></td><td><code>LLAPI driver</code></td></tr><tr><td><code>Version</code></td><td><code>Driver version</code></td></tr><tr><td><code>Polling</code></td><td><code>Polling mode</code></td></tr><tr><td><code>ACK</code></td><td><code>ACK mode</code></td></tr><tr><td><code>Autofire</code></td><td><code>Autofire tests</code></td></tr><tr><td><code>Analog</code></td><td><code>Analog calibration</code></td></tr><tr><td><code>Rumble</code></td><td><code>Rumble tests</code></td></tr><tr><td><code>Options</code></td><td><code>General options</code></td></tr><tr><td><code>Firmware</code></td><td><code>BlisSTer firmware</code></td></tr></tbody></table></div>

## 1. Installer et ouvrir Controller Lab

<p>Controller Lab est un core MiSTer expérimental et autonome, avec deux emplacements de manette à l’écran. Il ne nécessite ni ROM de jeu ni SDRAM.</p><ol><li>Installez le dernier paquet Controller Lab ayant passé les contrôles de validation depuis la <a href="https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer">distribution officielle</a>. Le paquet public vérifié est actuellement la version <a href="https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer/blob/5a8fc03785967d9b88554752eec709d12b3b12ea/.github/releases/Controller-Lab-1.1.2-20261209.md">1.1.2</a>. Si vous utilisez déjà son canal Update All, mettez ce canal à jour. Pour une installation manuelle, extrayez le <a href="https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer/blob/5a8fc03785967d9b88554752eec709d12b3b12ea/.github/releases/1.1.2/Controller_Lab_MiSTer_20261209.zip">paquet 1.1.2 complet pour la racine de la carte SD</a> à la racine de la carte SD MiSTer, en conservant ses dossiers.</li><li>Ouvrez <strong>SNAC+LLAPI Enhanced → Utilities → Controller Lab</strong>.</li><li>Gardez un clavier USB standard connecté. Appuyez sur <kbd>F12</kbd> pour ouvrir le menu MiSTer.</li><li>Choisissez la connexion ci-dessous. Fermez le menu pour observer l’activité des boutons et des sticks.</li></ol><p>Le fichier du core est installé dans <code>_SNAC+LLAPI Enhanced/_Utilities/</code>. L’installation ou l’ouverture de Controller Lab ne met pas à jour le firmware de l’adaptateur.</p>

## 2. Choisir la connexion de votre manette

Le premier groupe du menu est USB / LLAPI / SNAC. User port mode sélectionne la connexion native ; P1 input et P2 input sélectionnent la source de chaque emplacement à l’écran. USB reste disponible indépendamment pour chaque joueur.

![Schéma logique des connexions : USB sur le port USB du MiSTer, LLAPI via BlisSTer ou GPA Advanced, et SNAC via un adaptateur compatible sur USER I/O.](assets/connections-fr.png)

*Schéma de connexion, sans brochage électrique. LLAPI et SNAC sont deux options sur le même port USER I/O ; USB peut être sélectionné indépendamment pour chaque joueur.*

### Manette USB ou adaptateur USB

<ol><li>Branchez votre manette ou adaptateur USB sur un port USB standard ou un hub USB de MiSTer.</li><li>Réglez <code>P1 input</code> ou <code>P2 input</code> sur <code>USB (MiSTer)</code>.</li><li>Utilisez <code>Define joystick buttons</code> dans MiSTer pour configurer les commandes logiques si nécessaire.</li><li>Fermez le menu et appuyez sur chaque bouton.</li></ol><p>USB affiche toujours une manette générique. Controller Lab reçoit les valeurs d’entrée mappées par MiSTer ; il ne peut donc pas identifier le modèle USB ni confirmer qu’une manette USB inactive est connectée. L’observation des entrées USB est suspendue lorsque le menu est ouvert.</p>

### LLAPI avec BlisSTer

<ol><li>Reliez BlisSTer à la connexion USER I/O dédiée de MiSTer, conformément à son guide matériel. Branchez la manette avec le câble BlisSTer adapté.</li><li>Réglez <code>User port mode: LLAPI</code>, puis les entrées <code>P1 input</code> et/ou <code>P2 input</code> nécessaires sur <code>LLAPI</code>.</li><li>Ouvrez <code>LLAPI / SNAC setup</code> et sélectionnez <code>LLAPI adapter: BlisSTer 2P</code>.</li><li>Commencez avec <code>Diagram: Auto</code> et les réglages Enhanced 1.2 par défaut. Fermez le menu et vérifiez la famille détectée ainsi que l’activité des entrées.</li></ol><p>BlisSTer fournit deux emplacements LLAPI natifs. Vous pouvez également utiliser un emplacement LLAPI et un emplacement USB.</p>

### LLAPI avec GamerPro Advanced

<ol><li>Utilisez le <a href="https://ultimatemister.com/product/gamerpro-level-shifter/">convertisseur de niveaux LLAPI</a> documenté et le câblage correspondant entre GPA et la connexion USER I/O dédiée de MiSTer.</li><li>Réglez <code>User port mode: LLAPI</code> et <code>P1 input: LLAPI</code>.</li><li>Dans <code>LLAPI / SNAC setup</code>, choisissez <code>LLAPI adapter: GPA Adv. 1P</code>.</li><li>Utilisez P1 pour la manette native. Si vous avez également besoin d’une manette USB, réglez <code>P2 input: USB (MiSTer)</code>.</li></ol><p>GPA utilise ici un seul port LLAPI natif. Un P2 natif est grisé, car ce port n’est pas disponible. Le mode Enhanced utilise Extended ACK pour cette connexion. Le mode USB standard de GPA se teste en suivant les instructions USB ci-dessus.</p>

### SNAC natif

<ol><li>Reliez l’interface SNAC appropriée et l’adaptateur de manette à USER I/O, conformément au guide de câblage de cet adaptateur.</li><li>Réglez <code>User port mode: SNAC</code>, puis l’entrée du joueur souhaité sur <code>SNAC</code>.</li><li>Ouvrez <code>LLAPI / SNAC setup</code>. Choisissez les réglages <code>SNAC system</code> et <code>Adapter</code> correspondants.</li><li>Pour un adaptateur classique à un seul port, choisissez <code>Classic 1P</code>. Pour le câblage N64 dédié à quatre ports, choisissez le groupe <code>N64 bank</code> souhaité : <code>Ports 1-2</code> ou <code>Ports 3-4</code>.</li><li>Fermez le menu et testez les commandes.</li></ol><p>Les lecteurs proposés couvrent NES/Famicom, SNES, Mega Drive à 3/6 boutons, Master System, PC Engine à 2/6 boutons, Saturn Digital/3D, Atari 2600/7800, PlayStation et Nintendo 64. Consultez le <a href="https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/SNAC.md">tableau des protocoles et adaptateurs</a> pour vérifier le câblage et les limites de ports ; la présence d’un profil ne certifie pas tous les adaptateurs physiques.</p><p>Le SNAC natif est expérimental. Cette version ne propose ni vibration SNAC native, ni opérations sur cartes mémoire/Pak, ni tests de position des pistolets optiques, ni opérations multitap, ni mode SNAC8 à huit signaux. Les protocoles absents du tableau, notamment GameCube et Dreamcast, ne sont pas des options SNAC de ce core.</p>

<strong>Une seule connexion native partagée :</strong> LLAPI et SNAC ne peuvent pas fonctionner ensemble sur USER I/O. USB peut fonctionner avec l’un ou l’autre. Un connecteur USER I/O en forme de prise USB n’est pas un port USB standard, et une prise de manette en forme de prise HDMI n’est pas une connexion vidéo HDMI.

## 3. Trouver le réglage dont vous avez besoin

![Menu Controller Lab 1.1.3 affichant les commandes de sélection des sources USB, LLAPI et SNAC](assets/menu.png)

*Aperçu généré à partir des définitions du menu 1.1.3, sur des données de manette simulées ; il ne s’agit pas d’une photographie du matériel.*

<div class="cl-table-wrap"><table><thead><tr><th>Menu</th><th>Utilisation</th></tr></thead><tbody><tr><td><code>LLAPI / SNAC setup</code></td><td>Type d’adaptateur, système SNAC, câblage et groupe de ports N64.</td></tr><tr><td><code>Controller settings</code></td><td>Choisir <code>Edit port</code>, activer le port, sélectionner son illustration et ajuster le pilote LLAPI ou le mappage des boutons.</td></tr><tr><td><code>Autofire tests</code></td><td>Choisir un bit de bouton brut, le mode du générateur et la fréquence du test.</td></tr><tr><td><code>Analog calibration</code></td><td>Capturer les centres des sticks et ajuster la zone morte affichée, l’inversion ou l’ordre des sticks.</td></tr><tr><td><code>Rumble tests</code></td><td>Demander un bref test de vibration ou arrêter les deux tests.</td></tr><tr><td><code>General options</code></td><td>Activation des entrées, comportement des entrées natives pendant l’ouverture du menu, synchronisation des tests LLAPI et remise à zéro des statistiques.</td></tr><tr><td><code>BlisSTer firmware</code></td><td>Vérifier le paquet du compagnon de firmware et accéder à sa procédure de mise à jour distincte et contrôlée.</td></tr></tbody></table></div><p><code>Edit port</code> change le joueur dont vous modifiez les réglages détaillés. Sélectionnez USB, LLAPI ou SNAC avec <code>P1 input</code> et <code>P2 input</code> dans le menu principal.</p>

## 4. Comprendre l’écran des manettes

<p>Chaque panneau affiche la source sélectionnée, l’illustration de la manette, l’activité des boutons, les valeurs analogiques et les résultats des tests. Les commandes enfoncées s’illuminent lorsque le mappage sélectionné dispose d’une affectation documentée. La bande RAW laisse les bits d’entrée visibles lorsque le nom d’un bouton physique est inconnu.</p><ul><li><strong>LLAPI :</strong> Auto suit la famille de manette signalée par l’adaptateur. La description du câble indique une famille compatible ; le câble passif ne s’identifie pas lui-même.</li><li><strong>USB :</strong> l’image représente les commandes logiques de manette de MiSTer.</li><li><strong>SNAC :</strong> l’image suit le protocole sélectionné. Une image seule ne confirme pas qu’une manette passive est connectée.</li><li><strong>P2 grisé :</strong> la configuration native sélectionnée ne fournit qu’un seul port utilisable. Sélectionner <code>P2 input: USB (MiSTer)</code> rend cet emplacement USB logique disponible.</li></ul><p><strong>Les valeurs temporelles décrivent les rapports d’entrée.</strong> Les intervalles LLAPI et l’âge des rapports décrivent les communications avec l’adaptateur. Les intervalles USB décrivent les changements observés dans les valeurs d’entrée logiques de MiSTer. Ce ne sont ni des mesures de latence entre le bouton et l’écran, ni des mesures de fréquence d’interrogation USB.</p>

![Tableau de bord simulé de Controller Lab 1.1.3 avec l’illustration N64 remaniée et des rapports LLAPI valides pour les deux joueurs.](assets/dashboard.png)

*Simulation RTL synthétique de la dernière révision 1.1.3 : les deux entrées LLAPI reçoivent des rapports valides et affichent le dessin N64 remanié. Il s’agit d’un aperçu, pas d’un test sur un MiSTer physique.*

### Que signifie INSERT CONTROLLER ?

<p>Dans la version 1.1.3, un emplacement LLAPI activé qui ne reçoit aucun rapport de manette valide masque l’image précédente et affiche <code>INSERT CONTROLLER</code>. Lorsque des rapports valides arrivent à nouveau, l’illustration détectée réapparaît.</p><p>Cela signifie que le core attend un rapport LLAPI valide. Un câble mal branché, une liaison interrompue ou une manette débranchée peut provoquer cet état. La désactivation volontaire, le changement de mode, la suspension des tests et les ports indisponibles ont leurs propres états. USB et le SNAC passif n’utilisent pas ce message comme détecteur de connexion physique.</p>

![Joueur LLAPI 1 en attente d’un rapport de manette, avec l’image précédente supprimée](assets/unplug.png)

*État d’attente simulé de la version 1.1.3 : l’ancienne illustration disparaît pendant que P1 attend un rapport LLAPI valide.*

### Comprendre le dessin N64 remanié

<p>L’illustration N64 présente désormais un corps plus étroit, une poignée centrale plus longue et des poignées extérieures plus courtes. Le stick est doté d’un guide octogonal et d’un petit capuchon gris. Le petit indicateur <code>Z</code> représente la gâchette arrière.</p><p>L’illustration conserve les quatorze fonctions canoniques des boutons et les axes <code>ST-X</code> / <code>ST-Y</code> existants. Les nouvelles proportions ne changent ni le mappage des boutons, ni l’étalonnage, ni la compatibilité. Les dessins Saturn restent inchangés.</p>

![Aperçu graphique généré à partir du code source : la manette N64 remaniée à côté de la manette Saturn Digital inchangée.](assets/n64.png)

*Aperçu graphique généré à partir du code source 1.1.3 : N64 remaniée à gauche, Saturn Digital inchangée à droite. Il ne s’agit ni d’une photographie ni d’une capture sur un MiSTer physique.*

## 5. Tester les boutons, les sticks, l’autofire et la vibration

### Boutons et directions

<p>Appuyez séparément sur chaque direction et chaque bouton, puis essayez des combinaisons. Vérifiez que l’indicateur correspondant s’active et s’éteint au relâchement. Si un bouton modifie un bit RAW mais que son nom est incorrect, examinez le mappage avant de conclure à une panne de la manette.</p><p>Pour LLAPI, <code>Diagram</code>, <code>Button map</code> et <code>LLAPI driver</code> sont des réglages distincts. Une image correspondante ne garantit pas un mappage de firmware correct. Choisissez un mappage 3.x ou 4.x uniquement si vous savez qu’il correspond à l’adaptateur ; <code>Unknown</code> conserve les indicateurs bruts pour les affectations incertaines. Modifier le mappage ne flashe pas le firmware.</p>

### Sticks analogiques et étalonnage

<ol><li>Déplacez lentement chaque stick sur toute sa course, puis laissez-le revenir au centre. Observez les valeurs brutes et la plage de mouvement.</li><li>Laissez les sticks au centre <strong>avant d’ouvrir le menu</strong>, en particulier pour USB.</li><li>Ouvrez <code>Analog calibration</code> et utilisez <code>Capture center</code> pour le bon joueur.</li><li>Choisissez <code>Display: Calibrated</code>. Commencez par une petite valeur de <code>Deadzone</code> ; les valeurs disponibles sont 0, 2, 4, 8 et 16.</li><li>Utilisez <code>Invert X</code>, <code>Invert Y</code> ou <code>Swap sticks</code> uniquement si nécessaire. Fermez le menu et comparez les résultats.</li></ol><p>USB capture les dernières valeurs de sticks observées avant l’ouverture du menu. L’étalonnage modifie les valeurs X/Y des sticks affichées dans Controller Lab ; il n’étalonne ni l’adaptateur ni les autres cores. Les valeurs brutes restent disponibles.</p>

### Autofire

<ol><li>Observez l’activité RAW et identifiez le bit du bouton à tester.</li><li>Dans <code>Autofire tests</code>, choisissez ce <code>Raw bit</code> et réglez <code>Generator: Hold</code>.</li><li>Sélectionnez <code>Rate</code> : 5, 10, 15, 20 ou 30 Hz.</li><li>Relâchez le bouton, puis appuyez de nouveau et maintenez-le enfoncé. Comparez l’entrée brute, la sortie générée et les compteurs d’impulsions.</li><li>Réglez le générateur sur <code>Off</code> lorsque vous avez terminé.</li></ol><p>Un nouveau relâchement suivi d’un appui est nécessaire après l’activation du test, une modification des réglages ou une reconnexion. Il s’agit d’un signal de test visible dans le laboratoire ; il n’enregistre aucun réglage turbo dans la manette et n’active pas l’autofire dans un autre core.</p>

### Vibration

<p>Ouvrez <code>Rumble tests</code> et utilisez <code>Test port 1</code> ou <code>Test port 2</code>. Utilisez <code>Stop both tests</code> pour arrêter les demandes de test du core. Les essais manuels utilisent une courte fenêtre d’environ 250 ms côté hôte.</p><ul><li><strong>LLAPI :</strong> l’option automatique <code>LLAPI auto PSX-N64</code> est activée par défaut et demande un bref test après la réception d’une identité prise en charge et stable. N64 nécessite un Rumble Pak.</li><li><strong>USB :</strong> choisissez <code>USB motors: Both</code>, <code>Large</code> ou <code>Small</code>. MiSTer Main, son option de vibration et le périphérique connecté doivent prendre en charge la demande.</li><li><strong>SNAC :</strong> la vibration native n’est pas implémentée dans cette version.</li></ul><p>L’affichage d’une demande ou d’un état d’envoi ne confirme pas le mouvement physique du moteur. <code>Duration byte</code> et <code>Level byte</code> sont des valeurs de paramètres du firmware, pas des unités physiques étalonnées.</p>

## 6. Options LLAPI avancées

<p>Conservez les réglages par défaut <strong>Enhanced 1.2 / Immediate / Extended ACK / Auto</strong> pour une première vérification. Modifiez une seule option à la fois pour comparer les comportements.</p><ul><li><code>Legacy + Josh</code> conserve le transport LLAPI d’origine et la gestion de vibration de Josh.</li><li><code>Enhanced 1.2</code> est le pilote amélioré conservé ; <code>Enhanced 1.3 EXP</code> est une option de transport expérimentale distincte.</li><li>Le choix du pilote est indépendant du firmware de l’adaptateur. Legacy ne signifie pas firmware 3.x, et Enhanced ne signifie pas firmware 4.x.</li><li><code>LLAPI sync</code> sélectionne une source de synchronisation des tests. Il ne change pas la sortie vidéo en 50 Hz et ne crée pas de mode CRT 15 kHz.</li><li><code>User port OSD</code> détermine si les tests natifs continuent ou sont suspendus pendant que le menu est ouvert. L’observation USB possède sa propre pause liée au menu.</li></ul><p>Utilisez <code>Clear statistics</code> pour commencer une nouvelle mesure après avoir vérifié la configuration. Le catalogue de profils et les illustrations décrivent les références de test disponibles ; ils ne constituent pas une liste de manettes physiquement certifiées.</p>

## 7. Firmware BlisSTer : vérification du paquet

<p>Les tests de manette ordinaires ne nécessitent pas l’ouverture de la section firmware. Le compagnon de firmware facultatif est <strong>réservé à BlisSTer</strong> ; la programmation du firmware GPA n’est pas incluse.</p><p>Une fois le paquet complet installé, l’installateur du compagnon se trouve dans <strong>Scripts → llapi_tool_firmware_install</strong>. L’utilitaire démarre en mode <code>CHECK-ONLY</code>. L’ouverture du core, l’activation du mode firmware ou le choix de <code>Check package</code> ne flashe pas l’adaptateur.</p><p>Le paquet documenté contient l’image de firmware <code>3.0.034.1</code> ; cela n’établit pas la version déjà installée sur votre adaptateur. La programmation effective est une procédure expérimentale distincte, avec un utilitaire explicitement activé et des confirmations RESET. La validation du flash sur matériel physique reste en attente. Consultez le <a href="https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/firmware/README.md">guide détaillé du compagnon de firmware</a> avant d’envisager une mise à jour.</p>

## Dépannage

<div class="cl-table-wrap"><table><thead><tr><th>Ce que vous observez</th><th>Points à vérifier</th></tr></thead><tbody><tr><td>Aucune activité des boutons</td><td>Vérifiez P1/P2 input, le réglage de l’adaptateur et le câble. Pour USB, vérifiez le mappage MiSTer et fermez le menu.</td></tr><tr><td>P2 est grisé</td><td>Vérifiez le nombre de ports natifs disponibles. GPA et les configurations Classic 1P utilisent P1. Choisissez USB pour P2 si nécessaire.</td></tr><tr><td>L’image est correcte, mais les noms sont incorrects</td><td>Vérifiez le mappage des boutons LLAPI. Utilisez l’activité RAW pour identifier l’entrée reçue.</td></tr><tr><td>INSERT CONTROLLER reste affiché</td><td>Vérifiez le branchement de la manette, le câble approprié, le mode de l’adaptateur et la connexion USER I/O. Cela signifie qu’aucun rapport LLAPI valide n’a été reçu.</td></tr><tr><td>L’image SNAC reste affichée sans manette</td><td>Elle représente le protocole sélectionné. Le SNAC passif ne peut pas déduire de manière fiable la présence d’une manette.</td></tr><tr><td>Les sticks USB ne répondent pas dans le menu</td><td>Fermez le menu. Centrez les sticks avant de le rouvrir pour capturer le centre.</td></tr><tr><td>L’autofire ne démarre pas</td><td>Sélectionnez le bit brut actif, activez Hold, puis relâchez le bouton et appuyez de nouveau.</td></tr><tr><td>Une vibration est demandée, mais rien ne vibre</td><td>Vérifiez la prise en charge par le périphérique, l’accessoire, l’alimentation et les réglages de vibration USB, selon le cas. Une demande n’est pas un retour d’information du moteur ; la vibration SNAC native est indisponible.</td></tr><tr><td>Les menus sont différents</td><td>Vérifiez la version de Controller Lab affichée à l’écran. Ce guide décrit la version 1.1.3.</td></tr></tbody></table></div>

## Télécharger les manuels

Le manuel complet et le guide de démarrage ci-dessous sont en japonais. Ces mêmes manuels et le tutoriel en sept langues sont disponibles sur GitHub.

- [Manuel complet - 日本語 (PDF)](manuals/Controller-Lab-Manual-ja.pdf) · [Markdown](manuals/Controller-Lab-Manual-ja.md)
- [Guide de démarrage - 日本語 (PDF)](manuals/Controller-Lab-Quick-Start-ja.pdf) · [Markdown](manuals/Controller-Lab-Quick-Start-ja.md)
- [Tous les manuels sur GitHub](README.md)

## Téléchargements et guides de référence

<ul><li><a href="https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer">Distribution officielle de Controller Lab et informations de version</a></li><li><a href="https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/README.md">Référence complète de Controller Lab 1.1.3</a></li><li><a href="https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/ADAPTERS.md">Adaptateurs et limites du nombre de joueurs natifs</a></li><li><a href="https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/CABLE_PROFILE_COVERAGE.md">Couverture des manettes, câbles et profils</a></li><li><a href="https://ultimatemister.com/tutorials/snac/">Tutoriels et assistance SNAC</a></li><li><a href="https://ultimatemister.com/how-to-use-daemonbite-usb-controller-adapters-on-mister-fpga/">Guide de configuration DaemonBite USB</a></li><li><a href="https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/REVISION-1.1.3.md">Notes de la dernière révision 1.1.3 et modifications N64</a></li><li><a href="https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer/blob/5a8fc03785967d9b88554752eec709d12b3b12ea/.github/releases/Controller-Lab-1.1.2-20261209.md">Notes de la version publique 1.1.2 et paquets d’installation</a></li></ul>

## Besoin d’aide pour un test ?

<p><a href="https://ultimatemister.com/contact-us/">Contactez l’assistance Ultimate MiSTer</a> en indiquant la version de Controller Lab, le type de connexion, les modèles d’adaptateur et de manette, le câble, les entrées P1/P2 sélectionnées, et en joignant une photo de l’écran complet. Pour un problème de mappage LLAPI, précisez également le pilote, la table d’identifiants et le mappage des boutons sélectionnés. Décrivez les commandes utilisées et ce qui s’est affiché.</p>

Mis à jour le 9 décembre 2026 pour la dernière révision de développement 1.1.3. Le paquet public vérifié reste la version 1.1.2. Les noms des menus restent en anglais pour correspondre à l’écran MiSTer. Les illustrations sont identifiées comme des aperçus ou des simulations ; la compatibilité dépend de la manette, de l’adaptateur, du câble et du firmware exacts.

[Retour en haut](#controller-lab--tutoriels-et-assistance)
