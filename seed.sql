USE kraya;

INSERT INTO clients (nom, prenom, telephone, email, ville, date_permis)
VALUES
    ('El Amrani', 'Karim', '0612345601', 'karim.elamrani@exemple.ma', 'Nador', '2015-06-12'),
    ('Benali', 'Sara', '0623456702', 'sara.benali@exemple.ma', 'Nador', '2019-03-04'),
    ('Ouazzani', 'Mehdi', '0634567803', 'mehdi.ouazzani@exemple.ma', 'Selouane', '2012-11-20'),
    ('Haddou', 'Nadia', '0645678904', 'nadia.haddou@exemple.ma', 'Nador', '2020-09-15'),
    ('Martin', 'Julien', '0656789005', 'julien.martin@exemple.fr', 'Lyon', '2010-01-08'),
    ('Ait Brahim', 'Youssra', '0667890106', 'youssra.aitbrahim@exemple.ma', 'Zaio', '2018-07-30'),
    ('Tahiri', 'Omar', '0678901207', 'omar.tahiri@exemple.ma', 'Nador', '2016-05-22'),
    ('Rahmouni', 'Imane', '0689012308', 'imane.rahmouni@exemple.ma', 'Al Hoceima', '2021-02-11'),
    ('Garcia', 'Lucia', '0690123409', 'lucia.garcia@exemple.es', 'Malaga', '2014-10-03'),
    ('Bouzid', 'Anas', '0601234510', 'anas.bouzid@exemple.ma', 'Nador', '2022-12-01');

INSERT INTO vehicules (immatriculation, marque, modele, annee, carburant, couleur, prix_jour_centimes, kilometrage)
VALUES
    ('48213-A-6', 'Dacia', 'Logan', 2021, 'diesel', 'blanc', 25000, 45200),
    ('51877-B-6', 'Renault', 'Clio 5', 2022, 'essence', 'gris', 30000, 31800),
    ('60342-A-6', 'Peugeot', '208', 2023, 'essence', 'rouge', 35000, 18900),
    ('37129-D-6', 'Hyundai', 'Accent', 2020, 'diesel', 'noir', 28000, 78400),
    ('55901-B-6', 'Dacia', 'Duster', 2022, 'diesel', 'bleu', 45000, 40150),
    ('62458-A-6', 'Toyota', 'Corolla Hybride', 2024, 'hybride', 'blanc', 60000, 9600);

INSERT INTO reservations (client_id, vehicule_id, date_debut, date_fin,prix_jour_centimes, caution_centimes, statut)
VALUES
    (1, 1, '2026-09-05', '2026-09-08', 25000, 200000, 'terminee'),
    (5, 6, '2026-09-10', '2026-09-20', 60000, 500000, 'terminee'),
    (2, 2, '2026-09-12', '2026-09-14', 30000, 150000, 'terminee'),
    (7, 5, '2026-09-18', '2026-09-25', 45000, 300000, 'terminee'),
    (3, 4, '2026-09-28', '2026-10-01', 28000, 0, 'terminee'),
    (9, 3, '2026-10-02', '2026-10-12', 35000, 250000, 'terminee'),
    (1, 2, '2026-10-10', '2026-10-12', 30000, 150000, 'terminee'),
    (4, 1, '2026-10-15', '2026-10-18', 25000, 200000, 'annulee'),
    (7, 6, '2026-10-20', '2026-10-23', 60000, 400000, 'terminee'),
    (6, 5, '2026-10-28', '2026-11-02', 45000, 300000, 'terminee'),
    (8, 3, '2026-11-05', '2026-11-07', 35000, 200000, 'terminee'),
    (2, 4, '2026-11-10', '2026-11-15', 28000, 150000, 'terminee'),
    (7, 1, '2026-11-14', '2026-11-16', 25000, 200000, 'terminee'),
    (1, 6, '2026-11-20', '2026-11-24', 60000, 400000, 'terminee'),
    (5, 5, '2026-12-01', '2026-12-05', 45000, 300000, 'annulee'),
    (3, 3, '2026-12-10', '2026-12-18', 35000, 200000, 'en_cours'),
    (4, 1, '2026-12-12', '2026-12-20', 25000, 200000, 'en_cours'),
    (6, 2, '2026-12-19', '2026-12-22', 30000, 150000, 'confirmee'),
    (9, 6, '2026-12-23', '2027-01-03', 60000, 500000, 'confirmee'),
    (8, 4, '2026-12-26', '2026-12-28', 28000, 150000, 'en_attente'),
    (7, 5, '2027-01-05', '2027-01-09', 45000, 300000, 'en_attente'),
    (2, 1, '2027-01-15', '2027-01-17', 25000, 200000, 'confirmee');

INSERT INTO paiements (reservation_id, date_paiement, montant_centimes, mode)
VALUES
    (1, '2026-09-08', 75000, 'especes'),
    (2, '2026-09-10', 300000, 'carte'),
    (2, '2026-09-20', 300000, 'carte'),
    (3, '2026-09-14', 60000, 'especes'),
    (4, '2026-09-25', 315000, 'virement'),
    (5, '2026-10-01', 84000, 'especes'),
    (6, '2026-10-12', 350000, 'carte'),
    (7, '2026-10-12', 60000, 'especes'),
    (9, '2026-10-23', 180000, 'carte'),
    (10, '2026-11-02', 225000, 'virement'),
    (11, '2026-11-07', 70000, 'especes'),
    (12, '2026-11-15', 100000, 'especes'),
    (13, '2026-11-16', 50000, 'especes'),
    (14, '2026-11-24', 240000, 'carte'),
    (16, '2026-12-10', 140000, 'especes'),
    (17, '2026-12-12', 100000, 'especes'),
    (19, '2026-12-01', 200000, 'virement'),
    (12, '2026-11-30', 40000, 'especes');

INSERT INTO entretiens (vehicule_id, type, date_prevue, date_realisee, cout_centimes)
VALUES
    (1, 'vidange', '2026-09-20', '2026-09-20', 45000),
    (4, 'pneus', '2026-10-05', '2026-10-06', 180000),
    (6, 'revision', '2026-10-28', '2026-10-29', 120000),
    (5, 'freins', '2026-11-05', '2026-11-05', 65000),
    (2, 'vidange', '2026-11-18', '2026-11-18', 40000),
    (3, 'controle technique', '2026-12-28', NULL, 30000),
    (4, 'courroie distribution', '2027-01-08', NULL, 250000),
    (1, 'vidange', '2027-01-02', NULL, 45000),
    (6, 'revision', '2027-03-15', NULL, 120000);