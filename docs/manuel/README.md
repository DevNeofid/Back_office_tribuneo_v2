# Manuel utilisateur du back-office Tribuneo

Le manuel est construit progressivement à partir du code de l'interface. Les
fiches sont organisées par tâche et servent aussi de source à l'aide de Néo.

## Lot 12 — import de commerçants et commerçants acceptés, 18 novembre 2026

Deux nouvelles fiches : [Importer des commerçants depuis un fichier](importer-commercants.md)
(menu **Import**, lots, grille **Relecture du lot**, import des lignes validées) et
[Restreindre une commande à certains commerçants](restreindre-commande-commercants.md)
(**Commerçants acceptés**). Le catalogue de Néo passe à 81 sujets. Provenance
dans le dépôt Néo, `docs/livrables/M12/lot-12/`. Recette non exécutée.

## Lot 11 — interface « Arc », 18 novembre 2026

La nouvelle présentation du back-office (branche `feat/design-arc`) est décrite
dans 78 fiches sur 79 : menu latéral bleu marine groupé en **RÉSEAU**,
**FINANCE** et **ANALYSE**, titres courts, boutons d'en-tête, panneaux latéraux,
fiche client à onglets **Général** / **Adresse** / **Banque**, cartes partenaires
à déplier, pastille **Paiement** des commandes, catalogue des statistiques,
déconnexion depuis la carte du réseau et nouveau tableau de bord. Les règles
métier, refus et liens restent identiques ; les anciens libellés utiles sont
cités « (anciennement … ) ». 79 sujets et alias conservés. Provenance et
résultat dans le dépôt Néo, `docs/livrables/M12/lot-11/`. Recette visuelle
lot 11 non exécutée.

## Lot 10 — saisie des paiements et code client, 2 novembre 2026

M15E accepte la virgule ou le point décimal, refuse explicitement un montant
vide, illisible, non fini, nul ou négatif avant confirmation et envoi. La
confirmation reprend la valeur validée. Le plafond, la date, le compte et la
méthode restent contrôlés comme auparavant ; aucune règle de centimes ajoutée.
M15F affiche **Code du client** en lecture seule avec une explication ; code
absent sans nouveau blocage local, autres champs et payload inchangés.
Quatre fiches actualisées : paiement, refus, résultat incertain et modifier
client. Création client, code partenaire en lecture seule et fenêtre SIRET
**Fiche existante** du lot 09 préservés. 79 sujets et alias conservés.
Résultat et recette sous Néo `docs/livrables/M12/lot-10/` ; recette non exécutée,
aucun paiement ni changement réel. Vrai changement de code API et plafond hors lot.

## Lot 09 — code partenaire et recherche SIRET, 2 novembre 2026

Quatre fiches actualisées pour la tranche 3 M15. Dans **Modifier un
partenaire**, **Code du partenaire** est affiché en lecture seule avec la
mention « Le code du partenaire est attribué à la création et n'est pas
modifiable depuis cet écran. » ; un code absent ne bloque plus
l'enregistrement des autres champs. La fenêtre de recherche SIRET partagée par
les parcours Clients et Partenaires s'intitule **Fiche existante** (anciennement
**Partenaire existant**) et demande « Une fiche utilise déjà ce numéro de SIRET.
Souhaitez-vous l'utiliser ? » ; ce résultat ne prouve ni un statut partenaire,
ni une appartenance au réseau. Création, identifiant de connexion, recherche,
callbacks et contrat API restent inchangés ; le vrai changement de code reste
une décision API distincte. Les 79 sujets et leurs alias sont conservés ;
provenance dans le dépôt Néo, `docs/livrables/M12/lot-09/`. Recette visuelle
lot 09 non exécutée. M16/ChatGateway restent reportés.

## Lot 08 — commandes, paiements et import, 2 novembre 2026

Treize fiches actualisées pour la tranche 2 M15 : colonne **Montant total**
(ancien titre **Facturé**, même montant total de commande), refus **Choisissez
une méthode de paiement.** distinct du dépassement, et occasion exigée avant
l'enregistrement en import comme en saisie manuelle. Montants, plafond de
paiement, facturation, idempotence et contrat API restent inchangés. Les 79
sujets et leurs alias sont conservés ; provenance dans le dépôt Néo,
`docs/livrables/M12/lot-08/`. Recette visuelle lot 08 non exécutée. Code
partenaire, SIRET et les écarts relevés par M15A/M15B restent à traiter.
M16/ChatGateway restent reportés.

## Lot 07 — libellés, 2 novembre 2026

Sept fiches client, partenaire, tableau de bord et déconnexion sont actualisées
pour la tranche 1 M15 : titres **Désactiver le client**, **Indiquer l'adresse**,
**Informations bancaires** et tuile **Déconnexion**. Les parcours, champs,
validations, effets et réserves métier restent identiques. Les 79 sujets et
leurs alias sont conservés. Les copies et la provenance avant/après sont dans
le dépôt Néo, `docs/livrables/M12/lot-07/`. Recette visuelle lot 07 non exécutée.
Paiement, Facturé, import/occasion, code partenaire et SIRET restent à traiter
dans une autre tranche. M16/ChatGateway restent reportés.

## Lot 06 — FAQ, définitions et prérequis

Six fiches transversales M11 raccordées par M12. Retour exact lot 06 du
propriétaire : **« Oui, déployé et testé »**, sans détail de cas individuel.
Une question sur une tâche précise conserve sa procédure. Règle souhaitée et
refus réellement imposé restent distincts ; vérifier les données avant répétition.

- [Glossaire Tribuneo](glossaire-tribuneo.md)
- [Comprendre les prérequis entre les tâches](comprendre-prerequis-entre-taches.md)
- [Distinguer commande, paiement, facture et remboursement](distinguer-commande-paiement-facture-remboursement.md)
- [Comprendre les refus du back-office](comprendre-refus-operations-back-office.md)
- [Réagir à une liste vide ou à un document introuvable](reagir-liste-vide-document-introuvable.md)
- [Réagir à un échec ou à un résultat incertain](reagir-echec-operation-resultat-incertain.md)

Retour du propriétaire sur le lot 05 : **« J'ai tester et tout est bon de mon côté ! »**.
Retour global, sans détail de scénario ni opération métier réelle rapportée.


| Fiche | État au 30 octobre 2026 |
|---|---|
| [Rechercher une commande](rechercher-commande.md) | Libellés et fonctionnement vérifiés dans le code ; recette visuelle en préproduction à confirmer. |
| [Consulter les paiements d'une commande](consulter-paiements-commande.md) | Code vérifié, déploiement MCP et réponse du chat contrôlés ; parcours de consultation en préproduction confirmé par l'exploitant. |
| [Retélécharger une facture existante](retelecharger-facture-existante.md) | Parcours Documents → Factures → Télécharger et récupération du PDF confirmés en préproduction par l'exploitant. |
| [Créer une commande en saisie manuelle](creer-commande-manuelle.md) | Procédure du chat, refus de création par Néo et champs du formulaire confirmés par l’exploitant, sans enregistrement de commande. |
| [Enregistrer un paiement sur une commande](enregistrer-paiement-commande.md) | Guidage et champs du formulaire confirmés par l’exploitant, sans enregistrement de paiement réel. |
| [Supprimer un paiement d’une commande](supprimer-paiement-commande.md) | Parcours, confirmation et refus comptable vérifiés dans le code ; retour global positif de l’exploitant après la recette proposée avec Annuler, sans détail des scénarios transmis ni suppression réelle. |
| [Émettre un avoir sur une commande facturée](emettre-un-avoir.md) | Parcours préparé, en attente du raccordement API. |
| [Générer la facture d'une commande](generer-facture-commande.md) | Lot 01 (M01) publié ; retour global du propriétaire « C'est validé ! », sans détail des scénarios transmis ni facturation réelle revendiquée. |
| [Générer le bon de livraison](generer-bon-livraison-commande.md) | Lot 01 (M01) ; même retour global ; fonctionnement de l'URL à double barre oblique non vérifié en préproduction. |
| [Générer le récapitulatif](generer-recapitulatif-commande.md) | Lot 01 (M01) ; même retour global ; parcours et format lus dans le code. |
| [Créer une commande par import CSV/XLSX](creer-commande-import-fichier.md) | Lot 01 (M02) ; même retour global ; aucun import réel revendiqué. |
| [Format du fichier d'import](annexes/format-import-commande.md) | Lot 01 (M02) ; CSV d'exemple volontairement non importable ; conversion XLSX non exécutée. |
| [Comprendre les informations d'une commande](comprendre-commande.md) | Lot 02 (M03) intégré localement par M12 ; code lu, tests locaux réussis ; déploiement et recette chat/visuelle à faire. |
| [Vérifier le solde et le statut payé d'une commande](verifier-solde-commande.md) | Lot 02 (M03) ; l'indicateur « payée » peut différer des montants après modification du total. |
| [Créer une commande depuis la fiche d'un client](creer-commande-depuis-client.md) | Lot 02 (M03) ; icône sans libellé à confirmer visuellement ; aucun enregistrement réel. |
| [Modifier une commande](modifier-commande.md) | Lot 02 (M03) ; restrictions après facturation, import et bons attribués lues dans l'API. |
| [Changer la date de validité d'une commande](changer-validite-commande.md) | Lot 02 (M03) ; envoi dès la validation du calendrier : recette par annulation du calendrier uniquement. |
| [Supprimer une commande](supprimer-commande.md) | Lot 02 (M03) ; contrôle de facturation à l’ouverture du menu ; aucune restauration dans le BO. |
| [Ajouter un client particulier](ajouter-client-particulier.md) | Lot 02 (M04) intégré localement par M12 ; code et API lus ; déploiement et recette à faire. |
| [Ajouter un client professionnel et rechercher son SIRET](ajouter-client-professionnel.md) | Lot 02 (M04) ; recherche SIRET interne à Tribuneo, non exécutée. |
| [Rechercher et filtrer un client](rechercher-client.md) | Lot 02 (M04) ; les icônes « Filtres » choisissent l'onglet affiché, sans filtrer. |
| [Modifier les informations générales d'un client](modifier-client.md) | Lot 02 (M04) ; code client non repris par l'API et préférence de dématérialisation envoyée à faux. |
| [Renseigner ou modifier l'adresse d'un client](renseigner-adresse-client.md) | Lot 02 (M04) ; adresse nécessaire à la facturation. |
| [Renseigner les informations bancaires accessibles pour un client](renseigner-coordonnees-bancaires-client.md) | Lot 02 (M04) ; numéro comptable et intracommunautaire seulement, aucun IBAN client. |
| [Dupliquer un client en partenaire](dupliquer-client-en-partenaire.md) | Lot 02 (M04) ; message de succès possiblement anticipé, à vérifier. |
| [Désactiver un client et comprendre les refus](desactiver-client.md) | Lot 02 (M04) ; suppression possible de l'entité commune, non testée ; message d'impayés trop général. |
| [Ajouter un partenaire ou reprendre une entité existante](ajouter-partenaire.md) | Lot 03 (M05) intégré localement par M12 ; code et API lus ; déploiement et recette à faire ; ajout partiel possible avant une erreur. |
| [Rechercher et consulter un partenaire](rechercher-consulter-partenaire.md) | Lot 03 (M05) ; recherche sur le nom seulement ; IBAN affiché en clair. |
| [Modifier les informations générales d'un partenaire](modifier-partenaire.md) | Lot 03 (M05) ; code partenaire en lecture seule depuis le lot 09 (M15C), non repris par l'API ; message d'erreur unique. |
| [Attribuer des secteurs d'activité à un partenaire](attribuer-secteurs-partenaire.md) | Lot 03 (M05) ; sélection remplaçant la précédente ; **Créer** immédiat dans le catalogue commun ; renvoi vers la gestion du catalogue des secteurs ajouté au lot 05. |
| [Renseigner l'adresse d'un partenaire](renseigner-adresse-partenaire.md) | Lot 03 (M05) ; rue, code postal et ville requis pour le remboursement ; renvoi vers les demandes écartées ajouté au lot 04. |
| [Renseigner les coordonnées bancaires d'un partenaire](renseigner-coordonnees-bancaires-partenaire.md) | Lot 03 (M05) ; IBAN français seulement ; contrôle de clé non bloquant ; renvoi vers les demandes écartées ajouté au lot 04. |
| [Donner accès à l'application à un partenaire](donner-acces-application-partenaire.md) | Lot 03 (M05) ; QR et lien de première connexion générés au clic ; aucune génération ni envoi réel. |
| [Générer le QR code de réception d'un partenaire](generer-qr-reception-partenaire.md) | Lot 03 (M05) ; distinct du QR de première connexion et des QR de commande ; échec sans message. |
| [Dupliquer un partenaire en client](dupliquer-partenaire-en-client.md) | Lot 03 (M05) ; même entité, refus sans message. |
| [Désactiver un partenaire et comprendre les refus](desactiver-partenaire.md) | Lot 03 (M05) ; refus si solde non nul ; aucune réactivation dans le BO, réversibilité non établie. |
| [Consulter les bons d'une commande](consulter-bons-commande.md) | Lot 03 (M06) intégré localement par M12 ; code et API lus ; déploiement et recette à faire ; liste vide possible après un échec de lecture. |
| [Désactiver un bon d'une commande](desactiver-bon.md) | Lot 03 (M06) ; refus serveur possible malgré un bouton actif ; aucune réactivation. |
| [Changer la date d'expiration d'un bon individuel](changer-expiration-bon.md) | Lot 03 (M06) ; un seul bon ; envoi dès la validation du calendrier : recette par annulation uniquement. |
| [Générer et télécharger les chèques d'une commande](generer-qr-codes-commande.md) | Lot 03 (M06) ; génération en arrière-plan ; format A4 ou chèque selon le réseau ; erreurs partielles possibles dans le manifeste ; aucune génération réelle. |
| [Utiliser « Générer le CSV » pour les bons d'une commande](generer-csv-bons-commande.md) | Lot 03 (M06) ; UUID seulement, distinct du récapitulatif. |
| [Consulter les bénéficiaires d'une commande importée](consulter-beneficiaires-commande-importee.md) | Lot 03 (M06) ; fenêtre éditable : consulter sans enregistrer. |
| [Renvoyer l'e-mail cadeau à un bénéficiaire](renvoyer-cadeau-beneficiaire.md) | Lot 03 (M06) ; envoi immédiat sans confirmation ; aucun envoi réel. |
| [Consulter les demandes de remboursement des partenaires](consulter-demandes-remboursement.md) | Lot 04 (M07) intégré localement par M12 ; code et API lus ; déploiement et recette à faire ; aucune demande créée par le BO, notification « remboursement effectué » non probante. |
| [Consulter le justificatif d'une demande de remboursement](consulter-justificatif-remboursement.md) | Lot 04 (M07) ; justificatifs créés à la génération de l'ordre ; entrées `.pdf` du ZIP des documents contenant une archive d'après le code, non observé. |
| [Choisir le compte payeur d'un ordre de virement](choisir-compte-payeur-virement.md) | Lot 04 (M07) ; choix dans **Prochain virement** seulement ; comptes du réseau configurés hors BO ; renvoi vers la configuration du réseau ajouté au lot 05. |
| [Générer l'ordre de virement des remboursements](generer-ordre-virement.md) | Lot 04 (M07) ; ZIP `BTO_<plus ancienne>_<plus récente>_<HHMMSS>.zip` lu dans le code ; ordre enregistré avant les fichiers : vérifier avant toute relance ; aucune génération réelle. |
| [Traiter les demandes de remboursement écartées](traiter-demandes-remboursement-bloquees.md) | Lot 04 (M07) ; cinq motifs ; une demande écartée ne bloque plus les autres. |
| [Mettre en attente ou libérer une demande de remboursement](mettre-en-attente-liberer-demande-remboursement.md) | Lot 04 (M07) ; parcours actif ; la libération ne lève pas les autres motifs malgré le texte de la fenêtre. |
| [Consulter et retélécharger un ordre de virement](consulter-retelecharger-ordre-virement.md) | Lot 04 (M07) ; ZIP conservé, sans régénération ; message d'échec parlant à tort de génération. |
| [Faire configurer les écritures comptables](configurer-ecritures-comptables.md) | Lot 04 (M08) ; paramétrage par Neofid, aucun formulaire BO ; aucune valeur comptable recommandée. |
| [Générer les écritures comptables](generer-ecritures-comptables.md) | Lot 04 (M08) ; bouton immédiat sans confirmation ; période calculée, seconde de recouvrement et fuseau SQL non établi ; lot vide enregistré ; aucune génération réelle. |
| [Retélécharger un fichier d'écritures comptables](retelecharger-ecritures-comptables.md) | Lot 04 (M08) ; ZIP existant sans recalcul ni avancement du seuil de suppression. |
| [Consulter et télécharger les factures de frais de gestion](consulter-telecharger-factures-frais-gestion.md) | Lot 04 (M08), format harmonisé par M12 avec M07 ; téléchargement pouvant émettre facture et justificatif ; distinctes des factures de commande. |
| [Consulter et exporter les statistiques](consulter-exporter-statistiques.md) | Lot 05 (M09) intégré localement par M12 ; code et API lus ; déploiement et recette à faire ; même date en début et en fin refusée ; export complet, non masqué ; message **Aucune donnée CSV reçue** ambigu. |
| [Statistiques : Comptes utilisateurs](statistiques-comptes-utilisateurs.md) | Lot 05 (M09) ; porte-monnaie consommateur à date, sans période. |
| [Statistiques : Montant total des partenaires](statistiques-montant-total-partenaires.md) | Lot 05 (M09) ; annulations non déduites de la ligne du commerçant ; bornes à 23:59:59. |
| [Statistiques : Montant total du réseau](statistiques-montant-total-reseau.md) | Lot 05 (M09) ; trois colonnes, trois bases de date ; frais de gestion distincts des factures de frais. |
| [Statistiques : Montant total des bons par clients](statistiques-montant-total-bons-clients.md) | Lot 05 (M09) ; client acheteur ; expiration de commande, pas de bon. |
| [Statistiques : Partenaires jamais connectés](statistiques-partenaires-jamais-connectes.md) | Lot 05 (M09) ; accès de première connexion non utilisé, sans historique de connexion. |
| [Statistiques : Somme des coupons expirés par client](statistiques-coupons-expires-clients.md) | Lot 05 (M09) ; période sur la création de commande, jour de fin exclu ; donations exclues. |
| [Statistiques : Partenaires sans transactions](statistiques-partenaires-sans-transactions.md) | Lot 05 (M09) ; un compte rattaché sans transaction suffit ; ID absent du CSV. |
| [Statistiques : Toutes les infos partenaires](statistiques-informations-partenaires.md) | Lot 05 (M09) ; IBAN et BIC en clair ; fiches incomplètes absentes. |
| [Statistiques : Toutes les infos clients](statistiques-informations-clients.md) | Lot 05 (M09) ; conditions d'apparition ; aucun IBAN client. |
| [Statistiques : Support technique - commandes](statistiques-support-technique-commandes.md) | Lot 05 (M09) ; compte support technique ; montant = reste des bons. |
| [Statistiques : Statut des QR codes par client](statistiques-statut-qr-codes-client.md) | Lot 05 (M09) ; bons d'un bénéficiaire, lecture seule ; ne génère aucun QR ; export selon les filtres appliqués. |
| [Se connecter au back-office](se-connecter-back-office.md) | Lot 05 (M10) intégré localement par M12 ; code et API lus ; déploiement et recette à faire ; aucun identifiant essayé. |
| [Résoudre un problème de connexion au back-office](resoudre-probleme-connexion.md) | Lot 05 (M10) ; aucun parcours « mot de passe oublié » dans le BO ; aucun contact inventé. |
| [Se déconnecter du back-office](se-deconnecter-back-office.md) | Lot 05 (M10) ; action immédiate ; révocation serveur non garantie par le seul retour à l'écran de connexion. |
| [Naviguer dans le back-office](naviguer-back-office.md) | Lot 05 (M10) ; dix menus actifs ; aucun menu **Configuration** ; renvoi statistiques ajouté par M12. |
| [Comprendre le tableau de bord](comprendre-tableau-bord.md) | Lot 05 (M10), libellé actualisé au lot 07 ; trois raccourcis et **Déconnexion** ; pastille sans valeur de preuve ; aucun indicateur chiffré. |
| [Créer un secteur d'activité](creer-secteur-activite.md) | Lot 05 (M10) ; catalogue commun, ajout immédiat ; unicité imposée par le schéma ; aucun ajout réel. |
| [Supprimer un secteur d'activité](supprimer-secteur-activite.md) | Lot 05 (M10) ; refus API si le secteur est lié ; aucune restauration ; aucune suppression réelle. |
| [Comprendre la configuration du réseau](comprendre-configuration-reseau.md) | Lot 05 (M10) ; aucun écran de gestion des comptes bancaires du réseau prouvé (fiche conditionnelle non produite) ; renvoi statistiques ajouté par M12. |

Le [plan du manuel](../PLAN_MANUEL_UTILISATEUR.md) conserve la liste des chapitres
à rédiger. Il ne remplace pas les procédures détaillées.

Lorsqu'une vue évolue, mettre à jour sa fiche dans le même changement. Pour Néo,
publier aussi sa copie dans le catalogue du dépôt `Tribuneo_Neo` et actualiser
l'empreinte attendue : le serveur refuse de servir une copie modifiée sans mise
à jour de son catalogue. La provenance technique des fiches est consignée dans
ce dépôt Néo, sous `docs/MANUEL_*_PROVENANCE.json`.

Les provenances M01/M02 et le raccordement M12 sont dans le dépôt Néo sous
`docs/livrables/M01/`, `M02/` et `M12/`. Le [CSV d'exemple](exemples/commande-import-exemple.csv)
est une ressource inerte : conserver `NE_PAS_IMPORTER_M02`, sélectionner puis
fermer sans enregistrer pour la recette. Les résultats M00 des six fiches
existantes restent inchangés.

Après publication, déploiement et recette du lot 01, le propriétaire a déclaré
« C'est validé ! ». Ce retour global ne détaille pas les scénarios vérifiés et
ne vaut pas opération métier réelle. Les livrables du lot 02 (M03 commandes,
M04 clients) et leur raccordement sont sous `docs/livrables/M03/`, `M04/` et
`M12/lot-02/` du dépôt Néo. Après publication et déploiement du lot 02, le
propriétaire a confirmé « Oui, déployé et vérifié », sans détail des scénarios
transmis.

Les livrables du lot 03 (M05 partenaires, M06 bons, QR, exports et
bénéficiaires) et leur raccordement sont sous `docs/livrables/M05/`, `M06/` et
`M12/lot-03/` du dépôt Néo. Après publication et déploiement du lot 03, le
propriétaire a confirmé « Oui, déployé et vérifié », sans détail des scénarios
transmis.
Les QR d'un partenaire (accès, réception) sont distincts du ZIP des QR des bons
d'une commande ; **Générer le CSV** (UUID) est distinct du récapitulatif ;
l'expiration d'un bon est distincte de la validité de toute la commande.

Les livrables du lot 04 (M07 remboursements et virements, M08 comptabilité et
factures de frais) et leur raccordement sont sous `docs/livrables/M07/`, `M08/`
et `M12/lot-04/` du dépôt Néo. Après publication du lot 04, le propriétaire a
indiqué « Ok C'est validé et tester sur le front back-office ! », sans détail
des scénarios transmis ni opération métier réelle revendiquée.
Une demande de remboursement, son justificatif, l'ordre de virement généré, la
transmission du fichier à la banque et l'exécution du virement sont des étapes
distinctes : aucune ne prouve seule que le partenaire a été payé. Les factures
de frais de gestion sont distinctes des factures de commande et des écritures
comptables ; certains téléchargements peuvent produire ou enregistrer des
documents.

Les livrables du lot 05 (M09 statistiques et exports, M10 navigation,
connexion et secteurs) et leur raccordement sont sous `docs/livrables/M09/`,
`M10/` et `M12/lot-05/` du dépôt Néo. Aucun déploiement n'est revendiqué pour le
lot 05. Les rapports et exports CSV de **Statistiques** sont distincts du
récapitulatif, du CSV des UUID et de l'import d'une commande ; **Statut des QR
codes par client** ne génère aucun QR. Le catalogue des secteurs est distinct
des secteurs attribués à un partenaire. Les fiches de connexion ne concernent
que les demandes d'accès. La fiche conditionnelle de gestion des comptes
bancaires du réseau n'a pas été produite, faute d'écran prouvé.
