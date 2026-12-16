# Kraya — base de données de location de voitures

**MySQL 8.0.46** · 5 tables · 65 lignes de données fictives · 10 requêtes métier

## 1. Présentation

Kraya, une agence de location à Nador, souhaite remplacer son cahier papier par une base relationnelle.

La base relie les clients aux véhicules réservés et permet de suivre les paiements et les entretiens.

Le jeu d’essai contient six véhicules. Les 18 paiements représentent **28 890 DH**. Les requêtes Q3 et Q8 permettent de retrouver ce total par mois et par véhicule.

[Schéma SQL](schema.sql) · [Jeu d’essai](seed.sql) · [Requêtes métier](queries.sql) · [Diagramme](docs/erd.png)

## 2. Installation et exécution

**Environnement testé** — MySQL Community Server 8.0.46 sous Windows.

Depuis la racine du dépôt, ouvrir le moniteur MySQL dans PowerShell.

```powershell
mysql -u root -p
```

Pour une première installation, vérifier que la base `kraya` n’existe pas encore. Exécuter les commandes suivantes dans le moniteur MySQL, dans cet ordre.

```sql
SOURCE schema.sql;
SOURCE seed.sql;
SOURCE queries.sql;
```

Le premier script crée la base et les cinq tables. Le second insère les données dans les tables vides. Les identifiants utilisés dans les clés étrangères supposent que la numérotation commence à 1 et suit l’ordre des insertions. Exécuter le chargement une seule fois sur une base neuve.

Si les données sont déjà chargées, exécuter uniquement `SOURCE queries.sql;` à l’invite `mysql>`. Les requêtes consultent les données sans les modifier.

**Exécution du 15 décembre 2026.** Les scripts de création et de chargement ont abouti sans erreur. La commande `SHOW CREATE TABLE reservations` a confirmé les deux clés étrangères avec suppression restreinte, les quatre contrôles `CHECK`, le statut par défaut et l’unicité du couple `(client_id, date_debut)`.

**Exécution du 16 décembre 2026.** Les dix requêtes de `queries.sql` ont abouti sans erreur sur cette base. La réinstallation complète des trois scripts sur une seconde base vierge reste à vérifier.

## 3. Modélisation

### Dictionnaire de données

#### Client (`clients`)

Chaque ligne représente un client, même s’il n’a encore effectué aucune réservation.

| Attribut      | Type MySQL   | Contraintes                 | Description                |
| ------------- | ------------ | --------------------------- | -------------------------- |
| `id`          | INT          | PRIMARY KEY, AUTO_INCREMENT | Identifiant interne        |
| `nom`         | VARCHAR(100) | NOT NULL                    | Nom de famille             |
| `prenom`      | VARCHAR(100) | NOT NULL                    | Prénom                     |
| `telephone`   | CHAR(10)     | NOT NULL, UNIQUE, CHECK     | 06 suivi de huit chiffres  |
| `email`       | VARCHAR(150) | NULL autorisé               | Adresse électronique       |
| `ville`       | VARCHAR(100) | NULL autorisé               | Ville de résidence         |
| `date_permis` | DATE         | NULL autorisé               | Date d’obtention du permis |

Le cahier des charges (§ 3) prévoit la ville et la date du permis. Nous autorisons les valeurs manquantes pour ces deux champs car la règle RG-02 exige uniquement le nom, le prénom et le téléphone.

#### Véhicule (`vehicules`)

Chaque ligne représente un véhicule du parc. Nous conservons les huit colonnes de `vehicules_brut.csv` demandées dans le cahier des charges (§ 3) et ajoutons un identifiant interne.

| Attribut             | Type MySQL   | Contraintes                 | Description                                                                           |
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

#### Réservation (`reservations`)

Chaque ligne associe un client et un véhicule pour une période donnée. Les montants sont exprimés en centimes entiers.

| Attribut             | Type MySQL  | Contraintes                           | Description                                                            |
| -------------------- | ----------- | ------------------------------------- | ---------------------------------------------------------------------- |
| `id`                 | INT         | PRIMARY KEY, AUTO_INCREMENT           | Identifiant de la réservation                                          |
| `client_id`          | INT         | FK, NOT NULL, ON DELETE RESTRICT      | Client qui réserve                                                     |
| `vehicule_id`        | INT         | FK, NOT NULL, ON DELETE RESTRICT      | Véhicule réservé                                                       |
| `date_debut`         | DATE        | NOT NULL                              | Début de la location                                                   |
| `date_fin`           | DATE        | NOT NULL, CHECK                       | Date strictement postérieure au début                                  |
| `prix_jour_centimes` | INT         | NOT NULL, CHECK                       | Tarif convenu entre 20 000 et 80 000 inclus                            |
| `caution_centimes`   | INT         | NOT NULL, CHECK                       | Caution de 0 à 500 000 inclus                                          |
| `statut`             | VARCHAR(20) | NOT NULL, DEFAULT `en_attente`, CHECK | `en_attente`, `confirmee`, `en_cours`, `terminee` ou `annulee`         |
| `date_creation`      | DATE        | NULL autorisé                         | Date d’enregistrement, inconnue pour les anciennes réservations du CSV |

La paire `(client_id, date_debut)` doit être unique. Un même client peut réserver plusieurs fois à des dates de début différentes.

#### Paiement (`paiements`)

Chaque ligne représente un versement. Pour calculer le chiffre d’affaires mensuel, nous additionnons les versements selon le mois et l’année de leur encaissement.

| Attribut           | Type MySQL  | Contraintes                     | Description                                |
| ------------------ | ----------- | ------------------------------- | ------------------------------------------ |
| `id`               | INT         | PRIMARY KEY, AUTO_INCREMENT     | Identifiant du versement                   |
| `reservation_id`   | INT         | FK, NOT NULL, ON DELETE CASCADE | Réservation payée en partie ou en totalité |
| `date_paiement`    | DATE        | NOT NULL                        | Date de l’encaissement                     |
| `montant_centimes` | INT         | NOT NULL, CHECK                 | Montant strictement positif en centimes    |
| `mode`             | VARCHAR(20) | NOT NULL, CHECK                 | `especes`, `carte` ou `virement`           |

#### Entretien (`entretiens`)

Chaque ligne décrit une intervention sur un véhicule. Une intervention prévue reste dans la même ligne une fois réalisée.

| Attribut        | Type MySQL   | Contraintes                      | Description                                                          |
| --------------- | ------------ | -------------------------------- | -------------------------------------------------------------------- |
| `id`            | INT          | PRIMARY KEY, AUTO_INCREMENT      | Identifiant de l’intervention                                        |
| `vehicule_id`   | INT          | FK, NOT NULL, ON DELETE RESTRICT | Véhicule concerné                                                    |
| `type`          | VARCHAR(100) | NOT NULL                         | Nature de l’intervention, par exemple une vidange                    |
| `date_prevue`   | DATE         | NOT NULL                         | Date planifiée                                                       |
| `date_realisee` | DATE         | NULL autorisé                    | Date effective, laissée à NULL tant que l’intervention reste à faire |
| `cout_centimes` | INT          | NOT NULL, CHECK                  | Coût en centimes, positif ou nul                                     |

### Relations et cardinalités

| Relation               | Cardinalité | Clé étrangère                                          |
| ---------------------- | ----------- | ------------------------------------------------------ |
| Client → réservation   | 1:N         | `reservations.client_id` référence `clients.id`        |
| Véhicule → réservation | 1:N         | `reservations.vehicule_id` référence `vehicules.id`    |
| Véhicule → entretien   | 1:N         | `entretiens.vehicule_id` référence `vehicules.id`      |
| Réservation → paiement | 1:N         | `paiements.reservation_id` référence `reservations.id` |

Une réservation peut avoir zéro, un ou plusieurs paiements. Chaque paiement appartient à une seule réservation.

Un client peut avoir zéro, une ou plusieurs réservations. Chaque réservation appartient à un seul client.

Un véhicule peut avoir plusieurs réservations et plusieurs entretiens, ou aucun. Chaque réservation et chaque entretien concernent un seul véhicule.

### ERD

![Diagramme entité-association de Kraya](docs/erd.png)

Chaque réservation est liée à un seul client et à un seul véhicule. Le symbole `0..N` indique que le client ou le véhicule peut exister avant sa première réservation.

## 4. Choix de modélisation

1. **Identifiant interne.** MySQL attribue un identifiant stable à chaque client. Si son téléphone change, les références de ses réservations restent valides.

2. **Téléphone au format texte.** Le type CHAR(10) conserve le zéro initial. Un contrôle de format vérifie le préfixe et les dix chiffres.

3. **Réservation comme table associative.** Un client peut louer plusieurs véhicules et un véhicule peut être loué par plusieurs clients au fil du temps. Chaque réservation relie ces deux entités et conserve les dates et le tarif appliqué.

4. **Historique des tarifs.** La fiche véhicule indique le tarif actuel. Chaque réservation conserve le tarif convenu à sa création pour qu’une modification du prix du véhicule ne change pas les locations déjà enregistrées (RG-08).

## 5. Contraintes d’intégrité

| Table        | Règle                                                                                  | Contrainte                                            | Référence                       |
| ------------ | -------------------------------------------------------------------------------------- | ----------------------------------------------------- | ------------------------------- |
| clients      | Chaque téléphone est unique et l’e-mail est facultatif                                 | UNIQUE sur `telephone`, NULL autorisé pour `email`    | RG-01                           |
| clients      | Le nom, le prénom et le téléphone sont obligatoires                                    | NOT NULL                                              | RG-02                           |
| clients      | Le téléphone respecte le format 06XXXXXXXX                                             | CHECK                                                 | Cahier des charges § 5          |
| vehicules    | Immatriculation unique au format 12345-A-6                                             | UNIQUE et CHECK                                       | RG-03 et cahier des charges § 5 |
| vehicules    | Tarif journalier entre 20 000 et 80 000 centimes inclus                                | CHECK                                                 | RG-04                           |
| reservations | Refuser la suppression d’un véhicule lié à une réservation pour préserver l’historique | ON DELETE RESTRICT sur la clé étrangère `vehicule_id` | RG-05                           |
| reservations | Un client et un véhicule par réservation                                               | Deux FK obligatoires                                  | RG-06                           |
| reservations | Fin strictement postérieure au début                                                   | CHECK sur les dates                                   | RG-07                           |
| reservations | Conserver le prix appliqué à la création                                               | Copie du tarif et CHECK de 20 000 à 80 000            | RG-08                           |
| reservations | Caution entre 0 et 500 000 inclus                                                      | CHECK                                                 | RG-09                           |
| reservations | Cinq statuts autorisés, en attente par défaut                                          | CHECK et DEFAULT                                      | RG-10                           |
| reservations | Un seul départ par client et par jour                                                  | UNIQUE sur le couple client et date de début          | RG-11                           |
| reservations | Aucune période en conflit pour un même véhicule                                        | Auto-jointure en section 7                            | RG-12                           |
| paiements    | Réservation existante obligatoire                                                      | FK et NOT NULL                                        | RG-13                           |
| paiements    | Plusieurs versements possibles, chacun strictement positif                             | FK sans unicité et CHECK sur le montant               | RG-14                           |
| paiements    | Supprimer les versements avec leur réservation                                         | ON DELETE CASCADE                                     | RG-15                           |
| paiements    | Trois modes de paiement autorisés                                                      | CHECK                                                 | RG-16                           |
| entretiens   | Un véhicule existant par intervention                                                  | FK et NOT NULL                                        | RG-17                           |
| entretiens   | Date effective facultative et coût positif ou nul                                      | NULL autorisé et CHECK sur le coût                    | RG-18                           |

**RG-12.** Le jour du retour est disponible pour un nouveau départ. Deux locations du même véhicule peuvent donc se suivre le même jour. La requête de la section 7 repère les conflits dans les données enregistrées. Elle ne bloque pas automatiquement une insertion.

## 6. Nettoyage des données brutes

### Colonnes écartées de `clients_brut.csv`

Les fichiers d’origine restent inchangés dans [data/](data/). Les [CSV nettoyés](data/cleaned/) servent de référence pour préparer `seed.sql`. Les colonnes suivantes ne sont pas reprises dans la table `clients`.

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

## 7. Jeu d’essai et tests d’intégrité

Le 15 décembre 2026, MySQL a inséré **65 lignes** en cinq opérations. Chaque opération a signalé zéro doublon et zéro avertissement.

| Table        | Lignes brutes | Lignes insérées | Minimum demandé |
| ------------ | ------------: | --------------: | --------------: |
| clients      |            11 |              10 |               8 |
| vehicules    |             6 |               6 |               6 |
| reservations |            25 |              22 |              20 |
| paiements    |            18 |              18 |              12 |
| entretiens   |            10 |               9 |               8 |
| **Total**    |        **70** |          **65** |          **54** |

### Tests de rejet

Les deux tests ont été exécutés séparément dans le moniteur MySQL pour que `seed.sql` puisse se terminer sans erreur.

| Test                                                       | Résultat observé                                                     | Interprétation                                         |
| ---------------------------------------------------------- | -------------------------------------------------------------------- | ------------------------------------------------------ |
| Insérer une seconde Dacia Logan avec la plaque `48213-A-6` | `ERROR 1062 (23000)` sur `vehicules.immatriculation`                 | La contrainte `UNIQUE` a rejeté le doublon (RG-03).    |
| Supprimer le véhicule d’identifiant 1 dans une transaction | `ERROR 1451 (23000)` sur `entretiens_ibfk_1`, puis `ROLLBACK` réussi | Un entretien lié au véhicule a empêché sa suppression. |

MySQL a signalé la clé étrangère de la table `entretiens` lors du test de suppression. Pour la protection de l’historique des locations (RG-05), la définition de `reservations.vehicule_id` confirme également la présence de `ON DELETE RESTRICT`.

### Contrôle des chevauchements (RG-12)

L’auto-jointure compare les réservations d’un même véhicule. La condition `r1.id < r2.id` évite de comparer une ligne avec elle-même et de compter deux fois une paire. Les deux réservations doivent être non annulées et chacune doit commencer avant la fin de l’autre.

```sql
SELECT
    r1.id AS reservation_1,
    r2.id AS reservation_2,
    r1.vehicule_id
FROM reservations AS r1
JOIN reservations AS r2
    ON r1.vehicule_id = r2.vehicule_id
    AND r1.id < r2.id
WHERE r1.date_debut < r2.date_fin
    AND r1.date_fin > r2.date_debut
    AND r1.statut != 'annulee'
    AND r2.statut != 'annulee';
```

**Résultat obtenu** — `Empty set (0.01 sec)`. Aucune des 22 réservations chargées ne forme de paire en conflit selon cette règle. Cette requête de contrôle est indépendante des dix requêtes métier.

## 8. Requêtes métier

Les résultats ci-dessous correspondent à l’exécution du [script complet](queries.sql) le **16 décembre 2026**. Q1 et Q9 utilisent la date du serveur MySQL et varient donc selon le jour d’exécution.

| N°  | Question métier                                                             | Notions SQL                                | Résultat observé                                                                                  |
| --- | --------------------------------------------------------------------------- | ------------------------------------------ | ------------------------------------------------------------------------------------------------- |
| Q1  | Quels véhicules sont disponibles aujourd’hui ?                              | `NOT EXISTS`, `CURDATE()`                  | Clio 5, Accent, Duster et Corolla Hybride                                                         |
| Q2  | Quelles sont les réservations d’un client, avec modèle et immatriculation ? | Deux `INNER JOIN`, `WHERE`                 | Karim El Amrani (ID 1) a réservé une Logan, une Clio 5 et une Corolla Hybride.                    |
| Q3  | Quel est le chiffre d’affaires par mois ?                                   | `SUM`, `YEAR`, `MONTH`, `GROUP BY`         | Septembre 10 500 DH, octobre 6 740 DH, novembre 7 250 DH et décembre 4 400 DH                     |
| Q4  | Quels clients n’ont jamais réservé ?                                        | `LEFT JOIN`, `IS NULL`                     | Bouzid                                                                                            |
| Q5  | Quels véhicules ont un prix par jour supérieur à la moyenne ?               | Sous-requête avec `AVG`                    | Duster (45 000 centimes) et Corolla Hybride (60 000 centimes)                                     |
| Q6  | Combien de réservations par statut ?                                        | `COUNT`, `GROUP BY`                        | 13 terminées, 2 annulées, 2 en cours, 3 confirmées et 2 en attente                                |
| Q7  | Quels clients ont plus de deux réservations ?                               | `INNER JOIN`, `GROUP BY`, `HAVING`         | Karim El Amrani (3), Sara Benali (3) et Omar Tahiri (4)                                           |
| Q8  | Combien a été encaissé par véhicule ?                                       | Deux `INNER JOIN`, `SUM`, `GROUP BY`       | 6 véhicules, pour un total de 28 890 DH                                                           |
| Q9  | Quels entretiens sont prévus dans les 30 prochains jours ?                  | `BETWEEN`, `DATE_ADD`, `IS NULL`           | Contrôle technique le 28/12/2026, vidange le 02/01/2027 et courroie de distribution le 08/01/2027 |
| Q10 | Quels sont les trois véhicules les plus loués ?                             | `COUNT`, `GROUP BY`, `ORDER BY`, `LIMIT 3` | Logan, Peugeot 208 et Corolla Hybride, avec 3 locations chacune                                   |

### Interprétation des résultats

- **Disponibilité (Q1).** Une réservation en attente, confirmée ou en cours bloque le véhicule dès le jour du départ. Le jour du retour, il redevient disponible.
- **Encaissements (Q3 et Q8).** Les paiements sont stockés en centimes et divisés par 100 pour l’affichage en dirhams. Q3 regroupe les versements par année et mois de paiement. Q8 rattache chaque versement au véhicule par sa réservation. Seuls les véhicules ayant reçu au moins un paiement apparaissent dans Q8.
- **Réservations et locations (Q7 et Q10).** Q7 compte toutes les réservations d’un client, quel que soit leur statut. Q10 compte les locations commencées (`en_cours` et `terminee`). En cas d’égalité, l’identifiant du véhicule le plus petit passe en premier.
- **Entretiens (Q9).** La période inclut aujourd’hui et la date à J+30. Seules les interventions dont `date_realisee` est encore à `NULL` sont retenues.

### Vérification des encaissements

| Véhicule               | Immatriculation | Encaissé (DH) |
| ---------------------- | --------------- | ------------: |
| Dacia Logan            | 48213-A-6       |         2 250 |
| Renault Clio 5         | 51877-B-6       |         1 200 |
| Peugeot 208            | 60342-A-6       |         5 600 |
| Hyundai Accent         | 37129-D-6       |         2 240 |
| Dacia Duster           | 55901-B-6       |         5 400 |
| Toyota Corolla Hybride | 62458-A-6       |        12 200 |
| **Total Q8**           |                 |    **28 890** |

Les quatre totaux mensuels de Q3 donnent également **28 890 DH**. Par exemple, les deux paiements de R012 (1 000 DH et 400 DH) contribuent tous les deux au total de novembre et à celui de la Hyundai Accent.

## 9. Difficultés rencontrées

- **Unicité des réservations.** Deux contraintes séparées auraient empêché un client de réserver à nouveau et deux clients de partir le même jour. La contrainte composée porte sur `(client_id, date_debut)`. La définition renvoyée par MySQL confirme cette combinaison.
- **Correspondance des clés étrangères.** Le carnet identifie les clients par téléphone et les véhicules par immatriculation. Après le chargement, la consultation des tables `clients` et `vehicules` a permis de vérifier les identifiants utilisés dans les réservations.
- **Dates de création absentes.** Le CSV fournit les dates de location. La date de création reste inconnue. La colonne `date_creation` accepte donc `NULL` et le script d’insertion l’omet.
- **Regroupement par véhicule (Q8).** MySQL a renvoyé l’erreur 1055 avec `GROUP BY modele`. Deux voitures peuvent avoir le même modèle et des plaques différentes. Le regroupement par immatriculation, unique et obligatoire, donne une ligne par véhicule.
- **Filtrage des dates (Q9).** L’alias `prevue` défini dans `SELECT` était inconnu dans `WHERE` (erreur 1054). La condition utilise directement la colonne `e.date_prevue`.

## 10. Captures

### Tests d’intégrité

Le [diagramme entité-association](docs/erd.png) figure en section 3. La capture suivante montre les deux refus de MySQL, le retour arrière et le résultat du contrôle RG-12.

![Console MySQL avec les erreurs 1062 et 1451, le ROLLBACK et le résultat vide de l’auto-jointure](docs/integrity-tests.webp)

### Réservations par client (Q7)

La capture de développement montre les 22 lignes de la jointure, puis les trois clients retenus après regroupement et filtrage. La version finale compte les identifiants de réservation avec `COUNT(r.id)`. Le résultat est identique car chaque ligne de cette jointure correspond à une réservation et à un client.

![Résultat de Q7 dans MySQL avec trois réservations pour El Amrani et Benali et quatre pour Tahiri](docs/clients-reservations.webp)
