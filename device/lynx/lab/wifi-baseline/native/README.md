# Essai Omamobile natif, lynx uniquement

Source expérimentale de latentoperator, commit
3fd82de7aefe7eed42453271ef60ef6d29e4bbf0. La configuration de départ
est celle de wifi1. Le fichier build.sh prend cette configuration sur son
entrée standard, depuis la racine des sources dans le volume Linux dédié.
modules.sh sélectionne ensuite les modules et leurs dépendances.

Sur le Mac, pack.sh utilise le noyau Image.gz, le DTB renommé native.dtb et
le dossier vendor_kernel_boot extrait de la version bt-pmu-images vérifiée.
Il produit cinq images B sans les installer. Vérifier les sauvegardes, les
signatures et la compatibilité des images avec le téléphone avant tout essai.
Ce noyau expérimental ne limite pas les accès DMA du contrôleur Wi-Fi à une
zone dédiée. Ne pas le distribuer. La première image démarrait en console. La version actuelle active
pinctrl@11840000 et le nœud Bluetooth. Les modules restent privés, hors
de /usr/lib/modules, pour empêcher un démarrage dans le désordre.

Le profil de connexion automatique est géré par NetworkManager sur le Pixel,
en mode 0600. Il ne fait partie ni des images ni des archives de pilotes.

Le dossier privé reprend les fichiers de l’essai, sans join ni profil,
avec boot, SHA256SUMS et le répertoire display. desktop/build.sh produit
gpu-probe.ko et kernel-notes.sha256 pour ce répertoire. Les fichiers vides
enable-bt et enable-desktop activent ces deux étapes. En mode surveillé,
le fichier attended impose un signal du Mac dans /run/lynx-host-ready
après ouverture du journal. Sans ce fichier, le service laisse quinze
secondes à SSH puis démarre seul. Un blocage laisse le répertoire
/var/lib/lynx-wifi/in-progress en place pour empêcher une boucle au
redémarrage. Vérifier le journal avant de déplacer ce témoin.

L’ordre testé est AoC, PCIe, ath11k, Bluetooth, puis bureau. Le noyau
décrit déjà le Goodix GT9895. Le module sec_acpm fournit ses régulateurs.
Le premier essai avec l’ancien pilote tactile en double a échoué.
Le démarrage actuel utilise le pilote natif et ne charge que la description
supplémentaire du GPU. Le service matériel d’origine reste intact sur
disque. Son remplacement temporaire sous /run vérifie tactile et GPU.
La première apparition de rtc0 a remis l’horloge en 2000, puis NTP l’a
corrigée. Ne jamais contourner la vérification des certificats.

Pour valider Internet, attendre l’état 100 de NetworkManager sur wlp1s0,
vérifier la route IPv4, puis lier ping et curl à cette interface. Les
requêtes envoyées pendant la configuration DHCP peuvent échouer.

Deux redémarrages normaux consécutifs ont réussi le 12 décembre 2026,
sans signal de démarrage du Mac. Le câble USB est resté branché. Après
connexion, 3/3 puis 10/10 pings réussis, résolution de noms et HTTPS 200,
route IPv4 par wlp1s0, aucun redémarrage AoC. Hyprland, renderD128,
le périphérique Goodix et le contrôleur Bluetooth allumé étaient présents.
Le toucher physique, un casque, la veille et le démarrage sans câble
restent à vérifier. Le noyau signale encore l’absence du régulateur Mali,
un avertissement en cas de retrait de la description GPU et un échec
d’enregistrement du rappel de réinitialisation AoC auprès d’ACPM.
