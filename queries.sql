USE kraya;

-- 1. Quels véhicules sont disponibles aujourd'hui ?

SELECT *
FROM vehicules
WHERE NOT EXISTS (
    SELECT 1
    FROM reservations
    WHERE reservations.vehicule_id = vehicules.id
      AND CURDATE() >= reservations.date_debut
      AND CURDATE() < reservations.date_fin
      AND reservations.statut IN ('en_cours', 'confirmee', 'en_attente')
);

-- 2. Quelles sont les réservations d'un client, avec modèle et immatriculation ?

SELECT
    clients.nom,
    reservations.date_debut,
    reservations.date_fin,
    vehicules.modele,
    vehicules.immatriculation
FROM reservations
INNER JOIN vehicules
    ON reservations.vehicule_id = vehicules.id
INNER JOIN clients
    ON reservations.client_id = clients.id
WHERE clients.id = 1;

-- 3. Quel est le chiffre d'affaires par mois ?

SELECT
    YEAR(date_paiement) AS annee,
    MONTH(date_paiement) AS mois,
    SUM(montant_centimes) / 100 AS chiffre_affaires_dh
FROM paiements
GROUP BY annee, mois;

-- 4. Quels clients n'ont jamais réservé ?

SELECT c.nom
FROM clients c
LEFT JOIN reservations r
    ON r.client_id = c.id
WHERE r.id IS NULL;

-- Q5 : Quels véhicules ont un prix par jour supérieur à la moyenne ?

SELECT immatriculation, marque, modele, prix_jour_centimes
FROM vehicules
WHERE prix_jour_centimes > (
    SELECT AVG(prix_jour_centimes)
    FROM vehicules
);