# Générer et télécharger les chèques d'une commande

## Objectif et prérequis

Obtenir une archive ZIP des chèques (QR codes des bons) d'une commande
existante, avec les droits d'administration du réseau. La commande doit comporter des bons non
annulés et la génération doit être disponible pour son réseau. Il s'agit des
QR de commande ; les QR d'accès ou de réception d'un partenaire relèvent
d'autres parcours : voir
[Donner accès à l'application à un partenaire](donner-acces-application-partenaire.md)
et [Générer le QR code de réception d'un partenaire](generer-qr-reception-partenaire.md).

## Étapes

1. Ouvrez **Commandes** (anciennement **Liste des commandes**), puis
   retrouvez la commande avec la recherche
   **Rechercher par numéro de commande, offert par, etc.** et vérifiez son
   numéro.
2. Ouvrez l'icône de la colonne **Gestion**, puis choisissez
   **Générer les chèques** une seule fois. Si votre réseau ne propose qu'un
   format, **cette sélection lance directement la génération, sans
   confirmation** (format A4).
3. **Choisir le format** (réseaux qui proposent le format chèque seulement) :
   la fenêtre **Format des chèques — commande …** s'ouvre. Cliquez sur l'un des
   boutons, la génération part aussitôt :
   - **Format A4 (dépliant plié en deux)** : un PDF par chèque, à imprimer et
     plier en deux ;
   - **Format chèque (3 par page A4)** : 3 chèques par page A4, à découper.

   Aucun format n'est présélectionné ni mémorisé : la question est posée à
   chaque génération. **Annuler** (ou la fermeture de la fenêtre) ne lance
   rien.
4. Le message **Génération en arrière-plan, vous pouvez continuer à naviguer.**
   apparaît. Il annonce le lancement, pas un ZIP prêt. Vous pouvez naviguer
   dans le BO ; gardez la page de l'application ouverte pendant l'attente.
5. Le BO suit automatiquement la génération. Aucun pourcentage ni écran
   d'historique des générations n'est proposé dans ce parcours. Attendez
   **Génération terminée**, puis **Les QR Codes pour la commande … sont prêts.
   Le téléchargement commence.** En format chèque, le message rappelle aussi
   les consignes d'impression (voir plus bas).
6. Le navigateur reçoit un ZIP nommé
   `<nom du client>_<numéro de commande>.zip` en format A4, ou
   `<nom du client>_<numéro de commande>_cheques.zip` en format chèque, avec les
   espaces du nom remplacés par des tirets bas. Vous pouvez fermer le message
   avec **Fermer**.
7. Vérifiez dans les téléchargements du navigateur que le fichier est réellement
   enregistré et s'ouvre. Le message du BO ne confirme pas cette dernière étape.
   Contrôlez aussi le contenu et les éventuelles erreurs du manifeste avant
   d'utiliser les documents ; aucun scan n'est nécessaire pour ce contrôle.

## Contenu du ZIP et impression

| | Format A4 | Format chèque |
|---|---|---|
| Contenu | Un PDF par chèque (dépliant A4 plié en deux) | Un PDF par page A4 (planche), 3 chèques maximum par planche, dans l'ordre des bons de la commande |
| Dernière page | — | Éventuellement incomplète : les emplacements vides restent blancs |
| `manifest.json` | Liste des documents produits | Pour chaque chèque : sa planche (`sheet`) et sa position (`slot`, 1 = haut, 3 = bas) |

Exemple : une commande de 11 chèques donne 4 PDF en format chèque (3, 3, 3
puis 2 chèques).

Pour imprimer le format chèque :

1. Imprimez en **taille réelle (100 %)**, sans ajustement à la page.
2. Si le PDF a **2 pages** (rectos puis versos : UDACAC, KDO4), imprimez en
   **recto-verso, retournement sur le bord long**. Un PDF d'**une page**
   (VDPC, recto seul) s'imprime en recto simple.
3. Découpez sur les traits gris. La feuille garde une marge blanche de 6 mm
   pour passer sur toutes les imprimantes ; les chèques imprimés mesurent
   environ 195 × 92 mm.

## Attente, erreurs et récupération

| Situation | Conduite à tenir |
|---|---|
| Message de lancement uniquement | La génération peut être en attente ou en cours. Ce message ne confirme ni la réussite ni l'exhaustivité du ZIP. Ne multipliez pas les lancements. |
| **Génération terminée**, mais aucun fichier visible | Consultez les téléchargements et les éventuels blocages du navigateur avant de relancer. Le BO ne vérifie pas l'enregistrement du fichier sur votre poste. |
| **Erreur lors de la génération des QRcode.** | Message générique : vérifiez d'abord si un téléchargement a commencé. Si aucun résultat n'est récupérable, signalez le numéro de commande et le message à votre interlocuteur Tribuneo avant de recommencer. |
| Attente anormalement longue ou page fermée/rechargée | Aucun bouton de reprise d'un ancien résultat n'est proposé. Faites vérifier la génération avant un nouveau lancement ; sa poursuite côté serveur et sa récupération dans le navigateur sont deux choses différentes. |

## Limites

- Le suivi automatique attend la fin de la génération puis récupère son
  résultat. Une demande acceptée en arrière-plan ne vaut pas téléchargement.
- Le format chèque n'est proposé qu'aux réseaux équipés (aujourd'hui CCI04/KDO4,
  VDPC et UDACAC). Les autres réseaux génèrent en A4, sans fenêtre de choix.
- Des erreurs partielles peuvent figurer dans `manifest.json`, ou dans les
  manifestes par réseau d'un ZIP assemblé. Le BO ne les affiche pas. Un ZIP
  téléchargé ne garantit donc pas un document réussi pour chaque bon.
- Les bons annulés sont exclus de la génération. Ce téléchargement ne constitue
  pas une vérification de la validité ou de la bonne lecture de chaque QR.
- Pour les UUID sous forme de texte, voir
  [Générer le CSV](generer-csv-bons-commande.md). Pour les montants et coordonnées,
  voir [Générer le récapitulatif](generer-recapitulatif-commande.md).

## Avec Néo

Demandez : « Comment télécharger le ZIP des chèques d'une commande ? ».
Néo explique le parcours ; il ne lance pas de génération, ne suit pas les jobs
et ne récupère ni ne joint le ZIP avec ses outils actuels.
