# Controller Lab — Guide de démarrage

Français | 9 décembre 2026

**Paquet public : 1.1.2. Guide de développement : 1.1.3.** Le téléchargement public vérifié le 9 décembre 2026 est la version 1.1.2. Les nouveaux sélecteurs du menu principal et l’écran `INSERT CONTROLLER` appartiennent à la version 1.1.3, qui n’est pas encore proposée comme paquet public validé. Les deux emplacements des menus sont indiqués ci-dessous.

## 1. Installer et ouvrir Controller Lab

1. Installez le paquet public de la [distribution officielle](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer) via son canal Update All, ou extrayez le paquet SD-root complet à la racine de la carte SD. Aucune ROM de jeu ni SDRAM n’est nécessaire.
2. Ouvrez **SNAC+LLAPI Enhanced → Utilities → Controller Lab**.
3. Appuyez sur `F12` avec un clavier USB pour ouvrir le menu et choisir la connexion. Fermez le menu pour observer les entrées.

## 2. Choisir la connexion de votre manette

![Schéma logique des connexions : USB sur le port USB du MiSTer, LLAPI via BlisSTer ou GPA Advanced, et SNAC via un adaptateur compatible sur USER I/O.](../assets/connections-fr.png)

Schéma de connexion, sans brochage électrique. LLAPI et SNAC sont deux options sur le même port USER I/O ; USB peut être sélectionné indépendamment pour chaque joueur.

| Connexion | Configuration et entrées disponibles |
| --- | --- |
| **USB** | Utilisez un port USB standard. Choisissez `USB (MiSTer)` pour le joueur et utilisez `Define joystick buttons` si un mappage est nécessaire. |
| **BlisSTer** | Utilisez la connexion USER I/O dédiée. Sélectionnez `LLAPI` et `BlisSTer 2P`. P1 et P2 natifs sont disponibles. |
| **GamerPro Advanced** | Utilisez le convertisseur de niveaux et le câblage USER I/O documentés. Sélectionnez `LLAPI` et `GPA Adv. 1P`. Utilisez P1 natif ; P2 peut utiliser USB. |
| **SNAC** | Utilisez une interface compatible sur USER I/O. Sélectionnez `SNAC`, le système et l’adaptateur correspondants. Choisissez `Classic 1P` pour un adaptateur classique à un port ; le câblage N64 dédié à quatre ports utilise `Ports 1-2` / `Ports 3-4`. |

**Une seule connexion native partagée :** LLAPI et SNAC ne peuvent pas fonctionner ensemble sur USER I/O. USB peut fonctionner avec l’un ou l’autre. Un connecteur USER I/O en forme de prise USB n’est pas un port USB standard, et une prise de manette en forme de prise HDMI n’est pas une connexion vidéo HDMI.

## 3. Trouver les commandes dans votre version

| Réglage | Version publique 1.1.2 | Développement 1.1.3 |
| --- | --- | --- |
| Mode natif | `Connections → User port` | `User port mode` dans le menu principal |
| Source d’entrée du joueur | `Controllers → Edit port → Source: User port / MiSTer USB` | `P1 input` / `P2 input` dans le menu principal |
| Adaptateur et système SNAC | Dans `Connections` ; le réglage SNAC s’appelle `Protocol` | Dans `LLAPI / SNAC setup` ; utilisez `SNAC system` |
| Tests | `Analog` / `Autofire` / `Rumble` | `Analog calibration` / `Autofire tests` / `Rumble tests` |

## 4. Effectuer les tests

1. **Boutons :** appuyez sur chaque direction et bouton, puis relâchez. Si RAW réagit mais que le nom est incorrect, vérifiez le mappage des boutons.
2. **Sticks :** parcourez toute leur course, puis centrez-les avant d’ouvrir le menu. Utilisez `Capture center` et comparez avec `Display: Calibrated`. Cela modifie l’affichage dans Controller Lab.
3. **Autofire :** sélectionnez le `Raw bit` actif, `Generator: Hold` et une `Rate` prise en charge entre 5 et 30 Hz. Relâchez, appuyez à nouveau et maintenez. Revenez à `Off` ensuite.
4. **Vibration :** utilisez `Test port 1` / `Test port 2` et arrêtez les demandes avec `Stop both tests`. N64 nécessite un Rumble Pak. USB exige la prise en charge par MiSTer Main et le périphérique ; la vibration SNAC native n’est pas implémentée.

## Interpréter les résultats

**P2 grisé :** vérifiez le nombre de ports natifs ou sélectionnez USB pour P2. **Aucune activité USB :** fermez le menu et vérifiez le mappage.

**INSERT CONTROLLER en 1.1.3 :** attente d’un rapport LLAPI valide ; vérifiez le câble et la connexion. USB affiche une image générique et SNAC passif le protocole sélectionné. Ces images ne confirment pas la présence physique.

**Limites des mesures :** les intervalles entre rapports ne mesurent pas la latence entre le bouton et l’écran. Une demande de vibration envoyée n’est pas un retour du moteur. Les tests ordinaires ne nécessitent pas de flasher le firmware.

## Instructions complètes et assistance

Le [manuel complet](Controller-Lab-Manual-fr.pdf) couvre tous les menus, les limites SNAC, le mappage et la procédure expérimentale de mise à jour du firmware. Pour obtenir de l’[assistance](https://ultimatemister.com/contact-us/), indiquez la version, la connexion, la manette et l’adaptateur, les réglages et joignez une photo de l’écran complet.

Mis à jour le 9 décembre 2026 pour la dernière révision de développement 1.1.3. Le paquet public vérifié reste la version 1.1.2. Les noms des menus restent en anglais pour correspondre à l’écran MiSTer. Les illustrations sont identifiées comme des aperçus ou des simulations ; la compatibilité dépend de la manette, de l’adaptateur, du câble et du firmware exacts.
