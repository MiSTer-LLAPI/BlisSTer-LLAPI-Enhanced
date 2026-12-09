# Controller Lab — Manuel complet

Français | 9 décembre 2026

Choisissez USB, LLAPI ou SNAC, vérifiez les boutons et les sticks, puis apprenez à interpréter les résultats. Commencez par votre type de connexion, puis effectuez les tests dont vous avez besoin.

**Mise à jour pour la révision de développement 1.1.3.** Le téléchargement public vérifié le 9 décembre 2026 est toujours la version **1.1.2**. Les sélecteurs de source du menu principal, l’écran `INSERT CONTROLLER` et le dessin N64 remanié présentés dans ce guide appartiennent à la version 1.1.3, qui n’est pas encore disponible sous forme de paquet public validé. Si vous utilisez la version 1.1.2, consultez le tableau des noms de menus ci-dessous.

## Qu’est-ce qui change dans la version 1.1.3 ?

- **Choisir les entrées dans le menu principal :** `User port mode`, `P1 input` et `P2 input` rendent visible la sélection USB, LLAPI et SNAC.
- **Lire les sources sélectionnées sur le tableau de bord :** l’en-tête indique l’entrée de chaque joueur et l’adaptateur natif, le cas échéant.
- **Attendre une manette LLAPI :** `INSERT CONTROLLER` remplace le dessin lorsqu’une entrée LLAPI activée ne reçoit aucun rapport valide.
- **Découvrir le dessin N64 remanié :** une poignée centrale plus longue, des poignées extérieures plus courtes et un guide de stick octogonal rendent la manette plus facile à reconnaître. Les tests des boutons et des axes gardent leur signification.

La dernière révision affine l’illustration N64. Les dessins Saturn et le fonctionnement des tests USB, LLAPI et SNAC restent inchangés.

## 1. Installer et ouvrir Controller Lab

Controller Lab est un core MiSTer expérimental et autonome, avec deux emplacements de manette à l’écran. Il ne nécessite ni ROM de jeu ni SDRAM.

1. Installez le dernier paquet Controller Lab ayant passé les contrôles de validation depuis la [distribution officielle](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer). Le paquet public vérifié est actuellement la version [1.1.2](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer/blob/5a8fc03785967d9b88554752eec709d12b3b12ea/.github/releases/Controller-Lab-1.1.2-20261209.md). Si vous utilisez déjà son canal Update All, mettez ce canal à jour. Pour une installation manuelle, extrayez le [paquet 1.1.2 complet pour la racine de la carte SD](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer/blob/5a8fc03785967d9b88554752eec709d12b3b12ea/.github/releases/1.1.2/Controller_Lab_MiSTer_20261209.zip) à la racine de la carte SD MiSTer, en conservant ses dossiers.
2. Ouvrez **SNAC+LLAPI Enhanced → Utilities → Controller Lab**.
3. Gardez un clavier USB standard connecté. Appuyez sur `F12` pour ouvrir le menu MiSTer.
4. Choisissez la connexion ci-dessous. Fermez le menu pour observer l’activité des boutons et des sticks.

Le fichier du core est installé dans `_SNAC+LLAPI Enhanced/_Utilities/`. L’installation ou l’ouverture de Controller Lab ne met pas à jour le firmware de l’adaptateur.

## Vous utilisez le paquet 1.1.2 disponible ?

Le paquet public 1.1.2 utilise les anciens noms de menus ci-dessous. Les sélections d’entrée se trouvent dans `Connections` et `Controllers` ; les nouveaux sélecteurs du menu principal et l’écran `INSERT CONTROLLER` nécessitent la version 1.1.3.

| Dans le menu de la version 1.1.2 installée | Dans ce guide 1.1.3 |
| --- | --- |
| `Connections` | `LLAPI / SNAC setup` |
| `Connections → User port` | `User port mode` dans le menu principal |
| `Controllers → Edit port → Source: User port / MiSTer USB` | `P1 input` / `P2 input` dans le menu principal, avec `LLAPI` ou `SNAC` et `USB (MiSTer)` |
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

## 2. Choisir la connexion de votre manette

Le premier groupe du menu est USB / LLAPI / SNAC. User port mode sélectionne la connexion native ; P1 input et P2 input sélectionnent la source de chaque emplacement à l’écran. USB reste disponible indépendamment pour chaque joueur.

**Une seule connexion native partagée :** LLAPI et SNAC ne peuvent pas fonctionner ensemble sur USER I/O. USB peut fonctionner avec l’un ou l’autre. Un connecteur USER I/O en forme de prise USB n’est pas un port USB standard, et une prise de manette en forme de prise HDMI n’est pas une connexion vidéo HDMI.

![Schéma logique des connexions : USB sur le port USB du MiSTer, LLAPI via BlisSTer ou GPA Advanced, et SNAC via un adaptateur compatible sur USER I/O.](../assets/connections-fr.png)

Schéma de connexion, sans brochage électrique. LLAPI et SNAC sont deux options sur le même port USER I/O ; USB peut être sélectionné indépendamment pour chaque joueur.

## Manette USB ou adaptateur USB

1. Branchez votre manette ou adaptateur USB sur un port USB standard ou un hub USB de MiSTer.
2. Réglez `P1 input` ou `P2 input` sur `USB (MiSTer)`.
3. Utilisez `Define joystick buttons` dans MiSTer pour configurer les commandes logiques si nécessaire.
4. Fermez le menu et appuyez sur chaque bouton.

USB affiche toujours une manette générique. Controller Lab reçoit les valeurs d’entrée mappées par MiSTer ; il ne peut donc pas identifier le modèle USB ni confirmer qu’une manette USB inactive est connectée. L’observation des entrées USB est suspendue lorsque le menu est ouvert.

## LLAPI avec BlisSTer

1. Reliez BlisSTer à la connexion USER I/O dédiée de MiSTer, conformément à son guide matériel. Branchez la manette avec le câble BlisSTer adapté.
2. Réglez `User port mode: LLAPI`, puis les entrées `P1 input` et/ou `P2 input` nécessaires sur `LLAPI`.
3. Ouvrez `LLAPI / SNAC setup` et sélectionnez `LLAPI adapter: BlisSTer 2P`.
4. Commencez avec `Diagram: Auto` et les réglages Enhanced 1.2 par défaut. Fermez le menu et vérifiez la famille détectée ainsi que l’activité des entrées.

BlisSTer fournit deux emplacements LLAPI natifs. Vous pouvez également utiliser un emplacement LLAPI et un emplacement USB.

## LLAPI avec GamerPro Advanced

1. Utilisez le [convertisseur de niveaux LLAPI](https://ultimatemister.com/product/gamerpro-level-shifter/) documenté et le câblage correspondant entre GPA et la connexion USER I/O dédiée de MiSTer.
2. Réglez `User port mode: LLAPI` et `P1 input: LLAPI`.
3. Dans `LLAPI / SNAC setup`, choisissez `LLAPI adapter: GPA Adv. 1P`.
4. Utilisez P1 pour la manette native. Si vous avez également besoin d’une manette USB, réglez `P2 input: USB (MiSTer)`.

GPA utilise ici un seul port LLAPI natif. Un P2 natif est grisé, car ce port n’est pas disponible. Le mode Enhanced utilise Extended ACK pour cette connexion. Le mode USB standard de GPA se teste en suivant les instructions USB ci-dessus.

## SNAC natif

1. Reliez l’interface SNAC appropriée et l’adaptateur de manette à USER I/O, conformément au guide de câblage de cet adaptateur.
2. Réglez `User port mode: SNAC`, puis l’entrée du joueur souhaité sur `SNAC`.
3. Ouvrez `LLAPI / SNAC setup`. Choisissez les réglages `SNAC system` et `Adapter` correspondants.
4. Pour un adaptateur classique à un seul port, choisissez `Classic 1P`. Pour le câblage N64 dédié à quatre ports, choisissez le groupe `N64 bank` souhaité : `Ports 1-2` ou `Ports 3-4`.
5. Fermez le menu et testez les commandes.

Les lecteurs proposés couvrent NES/Famicom, SNES, Mega Drive à 3/6 boutons, Master System, PC Engine à 2/6 boutons, Saturn Digital/3D, Atari 2600/7800, PlayStation et Nintendo 64. Consultez le [tableau des protocoles et adaptateurs](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/SNAC.md) pour vérifier le câblage et les limites de ports ; la présence d’un profil ne certifie pas tous les adaptateurs physiques.

Le SNAC natif est expérimental. Cette version ne propose ni vibration SNAC native, ni opérations sur cartes mémoire/Pak, ni tests de position des pistolets optiques, ni opérations multitap, ni mode SNAC8 à huit signaux. Les protocoles absents du tableau, notamment GameCube et Dreamcast, ne sont pas des options SNAC de ce core.

## 3. Trouver le réglage dont vous avez besoin

| Menu | Utilisation |
| --- | --- |
| `LLAPI / SNAC setup` | Type d’adaptateur, système SNAC, câblage et groupe de ports N64. |
| `Controller settings` | Choisir `Edit port`, activer le port, sélectionner son illustration et ajuster le pilote LLAPI ou le mappage des boutons. |
| `Autofire tests` | Choisir un bit de bouton brut, le mode du générateur et la fréquence du test. |
| `Analog calibration` | Capturer les centres des sticks et ajuster la zone morte affichée, l’inversion ou l’ordre des sticks. |
| `Rumble tests` | Demander un bref test de vibration ou arrêter les deux tests. |
| `General options` | Activation des entrées, comportement des entrées natives pendant l’ouverture du menu, synchronisation des tests LLAPI et remise à zéro des statistiques. |
| `BlisSTer firmware` | Vérifier le paquet du compagnon de firmware et accéder à sa procédure de mise à jour distincte et contrôlée. |

`Edit port` change le joueur dont vous modifiez les réglages détaillés. Sélectionnez USB, LLAPI ou SNAC avec `P1 input` et `P2 input` dans le menu principal.

![Menu Controller Lab 1.1.3 affichant les commandes de sélection des sources USB, LLAPI et SNAC](../assets/menu.png)

Aperçu généré à partir des définitions du menu 1.1.3, sur des données de manette simulées ; il ne s’agit pas d’une photographie du matériel.

## 4. Comprendre l’écran des manettes

Chaque panneau affiche la source sélectionnée, l’illustration de la manette, l’activité des boutons, les valeurs analogiques et les résultats des tests. Les commandes enfoncées s’illuminent lorsque le mappage sélectionné dispose d’une affectation documentée. La bande RAW laisse les bits d’entrée visibles lorsque le nom d’un bouton physique est inconnu.

- **LLAPI :** Auto suit la famille de manette signalée par l’adaptateur. La description du câble indique une famille compatible ; le câble passif ne s’identifie pas lui-même.
- **USB :** l’image représente les commandes logiques de manette de MiSTer.
- **SNAC :** l’image suit le protocole sélectionné. Une image seule ne confirme pas qu’une manette passive est connectée.
- **P2 grisé :** la configuration native sélectionnée ne fournit qu’un seul port utilisable. Sélectionner `P2 input: USB (MiSTer)` rend cet emplacement USB logique disponible.

**Les valeurs temporelles décrivent les rapports d’entrée.** Les intervalles LLAPI et l’âge des rapports décrivent les communications avec l’adaptateur. Les intervalles USB décrivent les changements observés dans les valeurs d’entrée logiques de MiSTer. Ce ne sont ni des mesures de latence entre le bouton et l’écran, ni des mesures de fréquence d’interrogation USB.

![Tableau de bord simulé de Controller Lab 1.1.3 avec l’illustration N64 remaniée et des rapports LLAPI valides pour les deux joueurs.](../assets/dashboard.png)

Simulation RTL synthétique de la dernière révision 1.1.3 : les deux entrées LLAPI reçoivent des rapports valides et affichent le dessin N64 remanié. Il s’agit d’un aperçu, pas d’un test sur un MiSTer physique.

## Que signifie INSERT CONTROLLER ?

Dans la version 1.1.3, un emplacement LLAPI activé qui ne reçoit aucun rapport de manette valide masque l’image précédente et affiche `INSERT CONTROLLER`. Lorsque des rapports valides arrivent à nouveau, l’illustration détectée réapparaît.

Cela signifie que le core attend un rapport LLAPI valide. Un câble mal branché, une liaison interrompue ou une manette débranchée peut provoquer cet état. La désactivation volontaire, le changement de mode, la suspension des tests et les ports indisponibles ont leurs propres états. USB et le SNAC passif n’utilisent pas ce message comme détecteur de connexion physique.

![Joueur LLAPI 1 en attente d’un rapport de manette, avec l’image précédente supprimée](../assets/unplug.png)

État d’attente simulé de la version 1.1.3 : l’ancienne illustration disparaît pendant que P1 attend un rapport LLAPI valide.

## Comprendre le dessin N64 remanié

L’illustration N64 présente désormais un corps plus étroit, une poignée centrale plus longue et des poignées extérieures plus courtes. Le stick est doté d’un guide octogonal et d’un petit capuchon gris. Le petit indicateur `Z` représente la gâchette arrière.

L’illustration conserve les quatorze fonctions canoniques des boutons et les axes `ST-X` / `ST-Y` existants. Les nouvelles proportions ne changent ni le mappage des boutons, ni l’étalonnage, ni la compatibilité. Les dessins Saturn restent inchangés.

![Aperçu graphique généré à partir du code source : la manette N64 remaniée à côté de la manette Saturn Digital inchangée.](../assets/n64.png)

Aperçu graphique généré à partir du code source 1.1.3 : N64 remaniée à gauche, Saturn Digital inchangée à droite. Il ne s’agit ni d’une photographie ni d’une capture sur un MiSTer physique.

## 5. Tester les boutons, les sticks, l’autofire et la vibration

## Boutons et directions

Appuyez séparément sur chaque direction et chaque bouton, puis essayez des combinaisons. Vérifiez que l’indicateur correspondant s’active et s’éteint au relâchement. Si un bouton modifie un bit RAW mais que son nom est incorrect, examinez le mappage avant de conclure à une panne de la manette.

Pour LLAPI, `Diagram`, `Button map` et `LLAPI driver` sont des réglages distincts. Une image correspondante ne garantit pas un mappage de firmware correct. Choisissez un mappage 3.x ou 4.x uniquement si vous savez qu’il correspond à l’adaptateur ; `Unknown` conserve les indicateurs bruts pour les affectations incertaines. Modifier le mappage ne flashe pas le firmware.

## Sticks analogiques et étalonnage

1. Déplacez lentement chaque stick sur toute sa course, puis laissez-le revenir au centre. Observez les valeurs brutes et la plage de mouvement.
2. Laissez les sticks au centre **avant d’ouvrir le menu**, en particulier pour USB.
3. Ouvrez `Analog calibration` et utilisez `Capture center` pour le bon joueur.
4. Choisissez `Display: Calibrated`. Commencez par une petite valeur de `Deadzone` ; les valeurs disponibles sont 0, 2, 4, 8 et 16.
5. Utilisez `Invert X`, `Invert Y` ou `Swap sticks` uniquement si nécessaire. Fermez le menu et comparez les résultats.

USB capture les dernières valeurs de sticks observées avant l’ouverture du menu. L’étalonnage modifie les valeurs X/Y des sticks affichées dans Controller Lab ; il n’étalonne ni l’adaptateur ni les autres cores. Les valeurs brutes restent disponibles.

## Autofire

1. Observez l’activité RAW et identifiez le bit du bouton à tester.
2. Dans `Autofire tests`, choisissez ce `Raw bit` et réglez `Generator: Hold`.
3. Sélectionnez `Rate` : 5, 10, 15, 20 ou 30 Hz.
4. Relâchez le bouton, puis appuyez de nouveau et maintenez-le enfoncé. Comparez l’entrée brute, la sortie générée et les compteurs d’impulsions.
5. Réglez le générateur sur `Off` lorsque vous avez terminé.

Un nouveau relâchement suivi d’un appui est nécessaire après l’activation du test, une modification des réglages ou une reconnexion. Il s’agit d’un signal de test visible dans le laboratoire ; il n’enregistre aucun réglage turbo dans la manette et n’active pas l’autofire dans un autre core.

## Vibration

Ouvrez `Rumble tests` et utilisez `Test port 1` ou `Test port 2`. Utilisez `Stop both tests` pour arrêter les demandes de test du core. Les essais manuels utilisent une courte fenêtre d’environ 250 ms côté hôte.

- **LLAPI :** l’option automatique `LLAPI auto PSX-N64` est activée par défaut et demande un bref test après la réception d’une identité prise en charge et stable. N64 nécessite un Rumble Pak.
- **USB :** choisissez `USB motors: Both`, `Large` ou `Small`. MiSTer Main, son option de vibration et le périphérique connecté doivent prendre en charge la demande.
- **SNAC :** la vibration native n’est pas implémentée dans cette version.

L’affichage d’une demande ou d’un état d’envoi ne confirme pas le mouvement physique du moteur. `Duration byte` et `Level byte` sont des valeurs de paramètres du firmware, pas des unités physiques étalonnées.

## 6. Options LLAPI avancées

Conservez les réglages par défaut **Enhanced 1.2 / Immediate / Extended ACK / Auto** pour une première vérification. Modifiez une seule option à la fois pour comparer les comportements.

- `Legacy + Josh` conserve le transport LLAPI d’origine et la gestion de vibration de Josh.
- `Enhanced 1.2` est le pilote amélioré conservé ; `Enhanced 1.3 EXP` est une option de transport expérimentale distincte.
- Le choix du pilote est indépendant du firmware de l’adaptateur. Legacy ne signifie pas firmware 3.x, et Enhanced ne signifie pas firmware 4.x.
- `LLAPI sync` sélectionne une source de synchronisation des tests. Il ne change pas la sortie vidéo en 50 Hz et ne crée pas de mode CRT 15 kHz.
- `User port OSD` détermine si les tests natifs continuent ou sont suspendus pendant que le menu est ouvert. L’observation USB possède sa propre pause liée au menu.

Utilisez `Clear statistics` pour commencer une nouvelle mesure après avoir vérifié la configuration. Le catalogue de profils et les illustrations décrivent les références de test disponibles ; ils ne constituent pas une liste de manettes physiquement certifiées.

## 7. Firmware BlisSTer : vérification du paquet

Les tests de manette ordinaires ne nécessitent pas l’ouverture de la section firmware. Le compagnon de firmware facultatif est **réservé à BlisSTer** ; la programmation du firmware GPA n’est pas incluse.

Une fois le paquet complet installé, l’installateur du compagnon se trouve dans **Scripts → llapi_tool_firmware_install**. L’utilitaire démarre en mode `CHECK-ONLY`. L’ouverture du core, l’activation du mode firmware ou le choix de `Check package` ne flashe pas l’adaptateur.

Le paquet documenté contient l’image de firmware `3.0.034.1` ; cela n’établit pas la version déjà installée sur votre adaptateur. La programmation effective est une procédure expérimentale distincte, avec un utilitaire explicitement activé et des confirmations RESET. La validation du flash sur matériel physique reste en attente. Consultez le [guide détaillé du compagnon de firmware](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/firmware/README.md) avant d’envisager une mise à jour.

## Dépannage

| Ce que vous observez | Points à vérifier |
| --- | --- |
| Aucune activité des boutons | Vérifiez P1/P2 input, le réglage de l’adaptateur et le câble. Pour USB, vérifiez le mappage MiSTer et fermez le menu. |
| P2 est grisé | Vérifiez le nombre de ports natifs disponibles. GPA et les configurations Classic 1P utilisent P1. Choisissez USB pour P2 si nécessaire. |
| L’image est correcte, mais les noms sont incorrects | Vérifiez le mappage des boutons LLAPI. Utilisez l’activité RAW pour identifier l’entrée reçue. |
| INSERT CONTROLLER reste affiché | Vérifiez le branchement de la manette, le câble approprié, le mode de l’adaptateur et la connexion USER I/O. Cela signifie qu’aucun rapport LLAPI valide n’a été reçu. |
| L’image SNAC reste affichée sans manette | Elle représente le protocole sélectionné. Le SNAC passif ne peut pas déduire de manière fiable la présence d’une manette. |
| Les sticks USB ne répondent pas dans le menu | Fermez le menu. Centrez les sticks avant de le rouvrir pour capturer le centre. |
| L’autofire ne démarre pas | Sélectionnez le bit brut actif, activez Hold, puis relâchez le bouton et appuyez de nouveau. |
| Une vibration est demandée, mais rien ne vibre | Vérifiez la prise en charge par le périphérique, l’accessoire, l’alimentation et les réglages de vibration USB, selon le cas. Une demande n’est pas un retour d’information du moteur ; la vibration SNAC native est indisponible. |
| Les menus sont différents | Vérifiez la version de Controller Lab affichée à l’écran. Ce guide décrit la version 1.1.3. |

## Téléchargements et guides de référence

- [Distribution officielle de Controller Lab et informations de version](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer)
- [Référence complète de Controller Lab 1.1.3](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/README.md)
- [Adaptateurs et limites du nombre de joueurs natifs](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/ADAPTERS.md)
- [Couverture des manettes, câbles et profils](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/CABLE_PROFILE_COVERAGE.md)
- [Tutoriels et assistance SNAC](https://ultimatemister.com/tutorials/snac/)
- [Guide de configuration DaemonBite USB](https://ultimatemister.com/how-to-use-daemonbite-usb-controller-adapters-on-mister-fpga/)
- [Notes de la dernière révision 1.1.3 et modifications N64](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/REVISION-1.1.3.md)
- [Notes de la version publique 1.1.2 et paquets d’installation](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer/blob/5a8fc03785967d9b88554752eec709d12b3b12ea/.github/releases/Controller-Lab-1.1.2-20261209.md)

## Besoin d’aide pour un test ?

[Contactez l’assistance Ultimate MiSTer](https://ultimatemister.com/contact-us/) en indiquant la version de Controller Lab, le type de connexion, les modèles d’adaptateur et de manette, le câble, les entrées P1/P2 sélectionnées, et en joignant une photo de l’écran complet. Pour un problème de mappage LLAPI, précisez également le pilote, la table d’identifiants et le mappage des boutons sélectionnés. Décrivez les commandes utilisées et ce qui s’est affiché.

---

Mis à jour le 9 décembre 2026 pour la dernière révision de développement 1.1.3. Le paquet public vérifié reste la version 1.1.2. Les noms des menus restent en anglais pour correspondre à l’écran MiSTer. Les illustrations sont identifiées comme des aperçus ou des simulations ; la compatibilité dépend de la manette, de l’adaptateur, du câble et du firmware exacts.
