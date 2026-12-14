# Pixel 7a, essais du 12 décembre 2026

Essais locaux sous 7.3.0-rc6-omamobile-lynx-aoc1 sur le slot B.
Les changements ne sont pas dans les paquets officiels. Ils complètent
le démarrage décrit dans ../wifi-baseline/native. Les images du téléphone,
fichiers du fabricant et journaux privés restent hors du dépôt.

| Élément | Vérification sur ce Pixel |
|---|---|
| GPU | test-gpu-render.c a écrit puis relu un pixel rouge via GLES sur le Mali-G710 MC7 avec Panfrost. |
| Boutons | Trois paires appui et relâchement en entrée evdev, codes 114, 115 et 116. |
| Torche | LM3644 identifié, 36 niveaux. Commande 0 → 1 → 0 en 300 ms. Luminosité physique non mesurée. |
| Batterie | MAX77759 visible dans UPower, 93 %, 4,305 V et 32,8 °C au premier relevé. Modèle existant conservé. |
| USB | Interrupteur de données ouvert après débranchement. Récupération automatique et nouvelle session SSH par câble après rebranchement. |
| Charge | MAX77759 reconnu après redémarrage. Courant positif pendant une courte période, arrêt à 93 % selon la jauge. |
| Vibreur | CS40L26, firmware 7.2.81. Deux effets de 150 et 250 ms confirmés. Avertissement de coefficients 3.6.0 au lieu de 3.8.2. |
| Capteurs | 39 entrées USF, physiques et virtuelles. Six flux échantillonnés pendant une seconde chacun. Accélération moyenne en norme de 9,92 m/s². |

## Sources et modules

Le câblage a été comparé aux travaux de pgattic dans les PR noyau
[404](https://github.com/derekross/linux-omamobile/pull/404),
[405](https://github.com/derekross/linux-omamobile/pull/405),
[406](https://github.com/derekross/linux-omamobile/pull/406) et
[407](https://github.com/derekross/linux-omamobile/pull/407).
La configuration des périphériques I2C vient aussi du DTBO Google de ce
téléphone, entrée 9. Les modules sont construits dans le volume Linux
du noyau avec pixel7a monté en lecture seule sous /local.

See the [source index](../README.md) for dependencies and limitations.
