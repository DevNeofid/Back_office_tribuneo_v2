# Enregistrer un paiement sur une commande

## Objectif

Renseigner dans le back-office un règlement associé à une commande existante,
puis vérifier son apparition dans le tableau des paiements.

## Étapes

1. Ouvrez **Commandes**, retrouvez la commande concernée, puis choisissez
   **Gestion → Paiements** sur sa ligne.
2. Attendez le chargement et contrôlez les paiements déjà affichés ainsi que
   **Déjà payé** et **Reste à encaisser**. Si les
   données paraissent incomplètes ou incohérentes, vérifiez-les avant de saisir
   un nouveau règlement.
3. Dans la zone d'ajout, vérifiez la date affichée sur le bouton bleu marine,
   initialement celle du jour. Pour la changer, cliquez sur ce bouton : la
   fenêtre **Date du paiement** s'ouvre sur une saisie au format **JJ/MM/AAAA**
   (l'icône calendrier permet aussi de choisir dans un calendrier). Cliquez
   ensuite sur **Valider**.
4. Sélectionnez la **Méthode** : **Espèces**, **Chèque**, **Virement**,
   **Paiement en ligne**, **Carte bancaire** ou **Mandat administratif**.
5. Si le sélecteur **Compte encaisseur** est présent, vérifiez le compte
   présélectionné ou choisissez celui sur lequel le règlement a été encaissé.
6. Dans le champ **Ajouter un paiement**, saisissez le montant du règlement,
   strictement positif, sans dépasser le reste à payer. Utilisez un nombre
   simple, avec une virgule ou un point pour les centimes (`12,50` ou `12.50`),
   sans symbole monétaire ni séparateur de milliers. Les espaces avant et après
   le montant sont ignorés.
7. Cliquez sur **Valider**. La fenêtre **Confirmation** récapitule le montant,
   la date et, lorsque le choix est proposé, le compte encaisseur. Le montant y
   est écrit tel qu'il sera envoyé, avec un point : `12,50` s'affiche `12.5`
   et `30` s'affiche `30.0`. Relisez ces informations, puis cliquez sur
   **Valider** dans cette confirmation pour enregistrer. **Annuler** permet de
   revenir sans envoyer cet enregistrement.
8. Attendez la mise à jour du tableau, puis contrôlez la nouvelle ligne et
   **Reste à encaisser**. Cliquez sur **Fermer** pour revenir aux commandes.

## Compte encaisseur et commande soldée

- Le sélecteur de compte apparaît lorsque plusieurs comptes sont chargés et
  que le réseau autorise ce choix. Le compte par défaut peut être présélectionné.
- Quand un seul compte est disponible ou que le réseau impose son compte, ce
  sélecteur n'apparaît pas ; le compte est déterminé par la configuration.
- Un échec de chargement des comptes peut également masquer le sélecteur. Son
  absence ne permet donc pas, à elle seule, de conclure à un compte unique ou
  imposé. Si le message indique une erreur de chargement, contrôlez la situation
  avant d'enregistrer.
- La zone d’ajout est masquée lorsque le reste à encaisser atteint zéro. Un tableau vide ne prouve pas une absence de paiements :
  une erreur de lecture peut aussi donner ce résultat.

## Messages et difficultés

| Message ou situation | Action |
|---|---|
| « Saisissez un montant valide, par exemple 12,50 ou 12.50. » | Corrigez le montant : champ vide, texte non numérique ou non fini, espace à l'intérieur du nombre, ou virgule et point mêlés (par exemple `1.234,50`). Ce refus a lieu avant la confirmation : aucune demande n'est envoyée. |
| « Le montant doit être supérieur à zéro. » | Saisissez un montant strictement positif ; zéro et les montants négatifs sont refusés. Ce refus a lieu avant la confirmation : aucune demande n'est envoyée. |
| « Choisissez une méthode de paiement. » | Sélectionnez la Méthode, puis validez à nouveau. Ce refus a lieu avant la confirmation : aucune demande n'est envoyée. |
| « Le montant saisi dépasse le reste à encaisser. » | Vérifiez le reste à encaisser actualisé. |
| « La date de paiement ne peut pas être antérieure à la date du dernier paiement. » | Vérifiez la date du règlement et les paiements affichés ; le sélecteur a refusé la date choisie. |
| « Choisissez le compte sur lequel le paiement a été encaissé. » | Sélectionnez le Compte encaisseur demandé. |
| « Le compte bancaire choisi n'existe plus. » | La liste est rechargée : vérifiez le nouveau choix avant toute nouvelle validation. |
| « Impossible de charger les comptes bancaires du réseau. » | Fermez puis rouvrez Paiements ; si l'erreur persiste, signalez-la à votre interlocuteur Tribuneo. |
| « Aucun compte bancaire n'est configuré pour ce réseau. Contactez Neofid. » | Faites vérifier la configuration du réseau. |
| « L'enregistrement précédent est encore en cours. Patientez quelques secondes. » | Attendez la relecture du tableau et vérifiez les lignes avant de recommencer. |
| « Erreur lors de l'enregistrement du paiement. » ou réponse incertaine | Vérifiez d'abord si le paiement apparaît déjà avant toute nouvelle tentative. |

Un indicateur d'attente remplace le bouton pendant le chargement des comptes ou
l'envoi. Le champ de montant peut rester rempli après un succès : ne revalidez
pas simplement parce qu'il contient encore le montant. Une nouvelle validation
après succès peut enregistrer un autre paiement si le reste à payer le permet.

La fermeture de la confirmation ou un tableau momentanément vide ne prouve pas
le résultat de l'enregistrement. En cas de doute, contrôlez les lignes dans la
fenêtre **Paiements**, en la rouvrant si nécessaire, avant de recommencer.

Pour une facture ayant fait l’objet d’un avoir, consultez le bloc **Facturation** et le **Reste à encaisser** dans **Paiements**. Voir [Émettre un avoir sur une commande facturée](emettre-un-avoir.md).

## Avec Néo

Demandez : « Comment enregistrer un paiement sur une commande dans le
back-office ? » Néo explique la saisie et la confirmation ; l'utilisateur
effectue l'enregistrement dans l'interface. Néo n'ajoute aucun paiement et ne
réalise aucune opération bancaire.

Pour lire les paiements réels d'une commande dans le chat, identifiez la commande
et demandez leur consultation. La suppression d'un paiement et la facturation
sont des procédures distinctes, non décrites dans cette fiche.

Le 2 novembre 2026 (lot 10) : saisie du montant relue ; tests du helper
hors réseau avec callback simulé. Confirmation relue dans le code ; rendu
navigateur, HTTP et persistance non testés.
