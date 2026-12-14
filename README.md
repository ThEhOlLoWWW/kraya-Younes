# Kraya — base de données de location de voitures

> Rendu prévu le 17 décembre 2026 à 17 h

## 1. Présentation

Kraya, une agence de location à Nador, souhaite remplacer son cahier papier par une base relationnelle.
La base reliera les clients aux véhicules réservés et permettra de suivre les paiements et les entretiens.
Les données du projet sont fictives.

## 2. Installation

Le projet utilise MySQL Community Server 8.0.46.
Les scripts seront exécutés dans cet ordre : `schema.sql`, `seed.sql`, puis `queries.sql`.

## 3. Modélisation

### Dictionnaire de données

#### Client (`client`)

Chaque ligne représente un client, même s’il n’a encore effectué aucune réservation.

| Attribut      | Type MySQL   | Contraintes prévues         | Description                |
| ------------- | ------------ | --------------------------- | -------------------------- |
| `id`          | INT          | PRIMARY KEY, AUTO_INCREMENT | Identifiant interne        |
| `nom`         | VARCHAR(100) | NOT NULL                    | Nom de famille             |
| `prenom`      | VARCHAR(100) | NOT NULL                    | Prénom                     |
| `telephone`   | CHAR(10)     | NOT NULL, UNIQUE, CHECK     | 06 suivi de huit chiffres  |
| `email`       | VARCHAR(150) | NULL autorisé               | Adresse électronique       |
| `ville`       | VARCHAR(100) | NULL autorisé               | Ville de résidence         |
| `date_permis` | DATE         | NULL autorisé               | Date d’obtention du permis |

Le cahier des charges (§ 3) prévoit la ville et la date du permis. Nous autorisons les valeurs manquantes pour ces deux champs car la règle RG-02 exige uniquement le nom, le prénom et le téléphone.

#### Véhicule (`vehicule`)

Chaque ligne représente un véhicule du parc. Nous conservons les huit colonnes de `vehicules_brut.csv` demandées dans le cahier des charges (§ 3) et ajoutons un identifiant interne.

| Attribut             | Type MySQL   | Contraintes prévues         | Description                                                                           |
| -------------------- | ------------ | --------------------------- | ------------------------------------------------------------------------------------- |
| `id`                 | INT          | PRIMARY KEY, AUTO_INCREMENT | Identifiant interne du véhicule                                                       |
| `immatriculation`    | CHAR(9)      | NOT NULL, UNIQUE, CHECK     | Cinq chiffres, un tiret, une lettre majuscule, un tiret et un chiffre (ex. 48213-A-6) |
| `marque`             | VARCHAR(50)  | NOT NULL                    | Constructeur, par exemple Dacia                                                       |
| `modele`             | VARCHAR(100) | NOT NULL                    | Modèle, par exemple Logan                                                             |
| `annee`              | YEAR         | NOT NULL                    | Année du véhicule                                                                     |
| `carburant`          | VARCHAR(30)  | NOT NULL                    | Valeur renseignée dans le parc, par exemple diesel                                    |
| `couleur`            | VARCHAR(30)  | NOT NULL                    | Couleur de la carrosserie                                                             |
| `prix_jour_centimes` | INT          | NOT NULL, CHECK             | Tarif journalier actuel de 20 000 à 80 000 centimes inclus                            |
| `kilometrage`        | INT          | NOT NULL, CHECK             | Distance parcourue en kilomètres, supérieure ou égale à zéro                          |

Nous exigeons une fiche complète pour chaque véhicule et refusons les kilométrages négatifs. Ces deux choix de modélisation complètent les règles du cahier des charges.

#### Réservation (`reservation`)

Chaque ligne associe un client et un véhicule pour une période donnée. Les montants sont exprimés en centimes entiers.

| Attribut             | Type MySQL  | Contraintes prévues                   | Description                                                            |
| -------------------- | ----------- | ------------------------------------- | ---------------------------------------------------------------------- |
| `id`                 | INT         | PRIMARY KEY, AUTO_INCREMENT           | Identifiant de la réservation                                          |
| `client_id`          | INT         | FK, NOT NULL                          | Client qui réserve                                                     |
| `vehicule_id`        | INT         | FK, NOT NULL, ON DELETE RESTRICT      | Véhicule réservé                                                       |
| `date_debut`         | DATE        | NOT NULL                              | Début de la location                                                   |
| `date_fin`           | DATE        | NOT NULL, CHECK                       | Date strictement postérieure au début                                  |
| `prix_jour_centimes` | INT         | NOT NULL, CHECK                       | Tarif convenu entre 20 000 et 80 000 inclus                            |
| `caution_centimes`   | INT         | NOT NULL, CHECK                       | Caution de 0 à 500 000 inclus                                          |
| `statut`             | VARCHAR(20) | NOT NULL, DEFAULT `en_attente`, CHECK | `en_attente`, `confirmee`, `en_cours`, `terminee` ou `annulee`         |
| `date_creation`      | DATE        | NULL autorisé                         | Date d’enregistrement, inconnue pour les anciennes réservations du CSV |

La paire `(client_id, date_debut)` doit être unique. Un même client peut réserver plusieurs fois à des dates de début différentes.

#### Paiement (`paiement`)

Chaque ligne représente un versement. Pour calculer le chiffre d’affaires mensuel, nous additionnons les versements selon le mois et l’année de leur encaissement.

| Attribut           | Type MySQL  | Contraintes prévues             | Description                                |
| ------------------ | ----------- | ------------------------------- | ------------------------------------------ |
| `id`               | INT         | PRIMARY KEY, AUTO_INCREMENT     | Identifiant du versement                   |
| `reservation_id`   | INT         | FK, NOT NULL, ON DELETE CASCADE | Réservation payée en partie ou en totalité |
| `date_paiement`    | DATE        | NOT NULL                        | Date de l’encaissement                     |
| `montant_centimes` | INT         | NOT NULL, CHECK                 | Montant strictement positif en centimes    |
| `mode`             | VARCHAR(20) | NOT NULL, CHECK                 | `especes`, `carte` ou `virement`           |

#### Entretien (`entretien`)

Chaque ligne décrit une intervention sur un véhicule. Une intervention prévue reste dans la même ligne une fois réalisée.

| Attribut        | Type MySQL   | Contraintes prévues         | Description                                                          |
| --------------- | ------------ | --------------------------- | -------------------------------------------------------------------- |
| `id`            | INT          | PRIMARY KEY, AUTO_INCREMENT | Identifiant de l’intervention                                        |
| `vehicule_id`   | INT          | FK, NOT NULL                | Véhicule concerné                                                    |
| `type`          | VARCHAR(100) | NOT NULL                    | Nature de l’intervention, par exemple une vidange                    |
| `date_prevue`   | DATE         | NOT NULL                    | Date planifiée                                                       |
| `date_realisee` | DATE         | NULL autorisé               | Date effective, laissée à NULL tant que l’intervention reste à faire |
| `cout_centimes` | INT          | NOT NULL, CHECK             | Coût en centimes, positif ou nul                                     |

### Relations et cardinalités

| Relation               | Cardinalité | Clé étrangère                                        |
| ---------------------- | ----------- | ---------------------------------------------------- |
| Client → réservation   | 1:N         | `reservation.client_id` référence `client.id`        |
| Véhicule → réservation | 1:N         | `reservation.vehicule_id` référence `vehicule.id`    |
| Véhicule → entretien   | 1:N         | `entretien.vehicule_id` référence `vehicule.id`      |
| Réservation → paiement | 1:N         | `paiement.reservation_id` référence `reservation.id` |

Une réservation peut avoir zéro, un ou plusieurs paiements. Chaque paiement appartient à une seule réservation.

Un client peut avoir zéro à plusieurs réservations. Chaque réservation appartient à un seul client.

Un véhicule peut avoir plusieurs réservations et plusieurs entretiens, ou aucun. Chaque réservation et chaque entretien concernent un seul véhicule.

### ERD

![Diagramme entité-association de Kraya](docs/erd.png)

Chaque réservation est liée à un seul client et à un seul véhicule. Le symbole `0..N` indique que le client ou le véhicule peut exister avant sa première réservation.

## 4. Choix de modélisation

1. **Identifiant interne.** MySQL attribue un identifiant stable à chaque client. Si son téléphone change, les références de ses réservations restent valides.
2. **Téléphone au format texte.** Le type CHAR(10) conserve le zéro initial. Un contrôle de format vérifie le préfixe et les dix chiffres.
3. **Réservation comme table associative.** Un client peut louer plusieurs véhicules et un véhicule peut être loué par plusieurs clients au fil du temps. Chaque réservation relie ces deux entités et conserve les dates et le tarif appliqué.
4. **Historique des tarifs.** La fiche véhicule indique le tarif actuel. Chaque réservation conserve le tarif convenu à sa création pour qu’une modification du prix du véhicule ne change pas les locations déjà enregistrées (RG-08).

## 5. Contraintes d’intégrité prévues

| Table       | Règle                                                                                  | Contrainte                                            | Référence                       |
| ----------- | -------------------------------------------------------------------------------------- | ----------------------------------------------------- | ------------------------------- |
| client      | Chaque téléphone est unique et l’e-mail est facultatif                                 | UNIQUE sur `telephone`, NULL autorisé pour `email`    | RG-01                           |
| client      | Le nom, le prénom et le téléphone sont obligatoires                                    | NOT NULL                                              | RG-02                           |
| client      | Le téléphone respecte le format 06XXXXXXXX                                             | CHECK                                                 | Cahier des charges § 5          |
| vehicule    | Immatriculation unique au format 12345-A-6                                             | UNIQUE et CHECK                                       | RG-03 et cahier des charges § 5 |
| vehicule    | Tarif journalier entre 20 000 et 80 000 centimes inclus                                | CHECK                                                 | RG-04                           |
| reservation | Refuser la suppression d’un véhicule lié à une réservation pour préserver l’historique | ON DELETE RESTRICT sur la clé étrangère `vehicule_id` | RG-05                           |
| reservation | Un client et un véhicule par réservation                                               | Deux FK obligatoires                                  | RG-06                           |
| reservation | Fin strictement postérieure au début                                                   | CHECK sur les dates                                   | RG-07                           |
| reservation | Conserver le prix appliqué à la création                                               | Copie du tarif et CHECK de 20 000 à 80 000            | RG-08                           |
| reservation | Caution entre 0 et 500 000 inclus                                                      | CHECK                                                 | RG-09                           |
| reservation | Cinq statuts autorisés, en attente par défaut                                          | CHECK et DEFAULT                                      | RG-10                           |
| reservation | Un seul départ par client et par jour                                                  | UNIQUE sur le couple client et date de début          | RG-11                           |
| reservation | Aucune période en conflit pour un même véhicule                                        | Requête de contrôle prévue ci-dessous                 | RG-12                           |
| paiement    | Réservation existante obligatoire                                                      | FK et NOT NULL                                        | RG-13                           |
| paiement    | Plusieurs versements possibles, chacun strictement positif                             | FK sans unicité et CHECK sur le montant               | RG-14                           |
| paiement    | Supprimer les versements avec leur réservation                                         | ON DELETE CASCADE                                     | RG-15                           |
| paiement    | Trois modes de paiement autorisés                                                      | CHECK                                                 | RG-16                           |
| entretien   | Un véhicule existant par intervention                                                  | FK et NOT NULL                                        | RG-17                           |
| entretien   | Date effective facultative et coût positif ou nul                                      | NULL autorisé et CHECK sur le coût                    | RG-18                           |

**Contrôle prévu des chevauchements (RG-12).** La requête comparera chaque paire de réservations distinctes du même véhicule, en excluant les réservations annulées. Nous considérons le jour de retour comme disponible pour un nouveau départ. Il y a conflit si chaque réservation commence avant la fin de l’autre. Le contrôle doit détecter les paires R014/R023 et R016/R024 dans les données brutes, puis ne renvoyer aucune paire après nettoyage. Ce contrôle détecte les conflits sans bloquer automatiquement une insertion.

## 6. Nettoyage des données brutes

### Colonnes écartées de `clients_brut.csv`

Les fichiers d’origine restent inchangés. Les colonnes suivantes ne seront pas reprises dans la table `client`.

| Colonne      | Justification                                                                                                                                       |
| ------------ | --------------------------------------------------------------------------------------------------------------------------------------------------- |
| `ref_carnet` | La référence sert à retrouver la ligne du cahier pendant le nettoyage. La base génère son propre identifiant.                                       |
| `source`     | Le canal d’acquisition du client ne sert à aucune des dix questions métier.                                                                         |
| `remarque`   | Les notes libres peuvent aider à repérer les doublons pendant le nettoyage. Le suivi des locations ne nécessite pas de les conserver dans la table. |

### Passage des fichiers bruts aux tables

| Source                                | Décision et justification                                                                                                                                                                                                    |
| ------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Réservations, paiements et entretiens | Remplacer les références `ref` du carnet par des identifiants internes. Conserver la correspondance pendant la préparation des données pour rattacher les paiements à la bonne réservation.                                  |
| Réservations                          | Retrouver le client par son téléphone normalisé et le véhicule par son immatriculation. Enregistrer leurs identifiants.                                                                                                      |
| Réservations                          | Utiliser `note` pour vérifier les anomalies, puis écarter ce texte libre du modèle car les questions métier ne l’utilisent pas.                                                                                              |
| Réservations                          | Ajouter `date_creation` demandée au § 3 du PDF. Le CSV ne la fournit pas. Laisser NULL pour les lignes historiques afin de ne pas inventer une date.                                                                         |
| Paiements                             | Convertir `ref_reservation` en `reservation_id` et renommer `montant` en `montant_centimes` pour préciser l’unité.                                                                                                           |
| Entretiens                            | Retrouver `vehicule_id` par l’immatriculation. Conserver `detail` dans le CSV pour vérifier les cas ambigus. Les questions métier nécessitent le type, les dates et le coût de l’intervention, sans ses commentaires libres. |

### Décisions de nettoyage

| Fichier               | Lignes       | Décision et justification                                                                                                                                                                                       |
| --------------------- | ------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| clients_brut.csv      | C03 et C03b  | Conserver C03. Après retrait des espaces, les téléphones sont identiques. L’adresse électronique et la date du permis confirment le doublon (RG-01).                                                            |
| vehicules_brut.csv    | 6 véhicules  | Conserver les six lignes. Les plaques sont distinctes et conformes, les tarifs respectent les bornes et les kilométrages sont positifs.                                                                         |
| reservations_brut.csv | R014 et R023 | Conserver R014. R023 répète la même location pour le même client aux mêmes dates (RG-11).                                                                                                                       |
| reservations_brut.csv | R016 et R024 | Conserver R016, déjà en cours et liée au paiement P015. Écarter R024 du jeu d’essai car la même Peugeot 208 est occupée du 10 au 18 décembre, y compris du 15 au 17 (RG-12).                                    |
| reservations_brut.csv | R025         | Écarter cette ligne. Le début 12/11/2026 ne respecte pas le format attendu. Lu comme le 12 novembre, il suit la fin du 9 novembre. La date correcte reste inconnue, même si la réservation est annulée (RG-07). |
| paiements_brut.csv    | P018         | Convertir 400 DH en 40 000 centimes. Conserver les deux versements liés à R012 (RG-14).                                                                                                                         |
| entretiens_brut.csv   | E10          | Écarter cette ligne du jeu d’essai. Nous classons l’assurance comme une dépense administrative. Le coût nul est autorisé par RG-18.                                                                             |

### Résultat des contrôles sur les CSV

Les cinq fichiers nettoyés conservent les références du carnet pour préparer les correspondances avec les identifiants MySQL. Après nettoyage, chaque réservation correspond à un client et à un véhicule. Chaque paiement correspond à une réservation conservée et chaque entretien à un véhicule. Aucun chevauchement entre réservations non annulées ne subsiste. Les dates de réalisation vides sont conservées pour les interventions en attente.

## 7. Jeu d'essai

| Table       | Lignes brutes | Lignes retenues | Minimum demandé |
| ----------- | ------------: | --------------: | --------------: |
| client      |            11 |              10 |               8 |
| vehicule    |             6 |               6 |               6 |
| reservation |            25 |              22 |              20 |
| paiement    |            18 |              18 |              12 |
| entretien   |            10 |               9 |               8 |
| **Total**   |        **70** |          **65** |          **54** |

Ces effectifs correspondent aux CSV nettoyés. Il restera à vérifier les effectifs dans MySQL après exécution de `seed.sql`.

**Tests d'erreur provoqués :**

- Insertion d'une immatriculation en double → _message d'erreur obtenu + capture_
- Suppression d'une ligne référencée → _comportement obtenu + capture_

## 8. Requêtes métier

| N°  | Question métier                                    | Notions SQL utilisées |
| --- | -------------------------------------------------- | --------------------- |
| 1   | Véhicules disponibles aujourd'hui                  |                       |
| 2   | Réservations d'un client (modèle, immatriculation) |                       |
| 3   | Chiffre d'affaires par mois                        |                       |
| 4   | Clients sans réservation                           | LEFT JOIN             |
| 5   | Véhicules au-dessus du prix moyen                  |                       |
| 6   | Réservations par statut                            | GROUP BY              |
| 7   | Clients avec plus de 2 réservations                | HAVING                |
| 8   | Total encaissé par véhicule                        |                       |
| 9   | Entretiens prévus dans les 30 prochains jours      |                       |
| 10  | Top 3 des véhicules les plus loués                 | LIMIT                 |

## 9. Difficultés rencontrées

_Problème → recherche effectuée → solution._

## 10. Captures

_Résultats de requêtes, messages d'erreur, ERD._
