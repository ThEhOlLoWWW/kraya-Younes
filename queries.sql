USE kraya;

-- Q1 : Quels véhicules sont disponibles aujourd'hui ?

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

-- Q2 : Quelles sont les réservations d'un client, avec modèle et immatriculation ?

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

-- Q3 : Quel est le chiffre d'affaires par mois ?

SELECT
    YEAR(date_paiement) AS annee,
    MONTH(date_paiement) AS mois,
    SUM(montant_centimes) / 100 AS chiffre_affaires_dh
FROM paiements
GROUP BY annee, mois;

-- Q4 : Quels clients n'ont jamais réservé ?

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

-- Q6 : Combien de réservations par statut ?

SELECT
    r.statut,
    COUNT(r.statut) AS nombre_reservations
FROM reservations r
GROUP BY r.statut;

-- Q7 : Quels clients ont plus de 2 réservations ?

SELECT
    c.id,
    c.nom,
    c.prenom,
    COUNT(r.id) AS nombre_reservations
FROM clients c
INNER JOIN reservations r
    ON c.id = r.client_id
GROUP BY c.id
HAVING COUNT(r.id) > 2;

-- Q8 : Combien a été encaissé par véhicule ?

SELECT
    v.modele,
    v.immatriculation,
    SUM(p.montant_centimes) / 100 AS total_encaisse_dh
FROM vehicules v
INNER JOIN reservations r
    ON v.id = r.vehicule_id
INNER JOIN paiements p
    ON p.reservation_id = r.id
GROUP BY v.immatriculation;

-- Q9 : Quels entretiens sont prévus dans les 30 prochains jours ?

SELECT
    e.type,
    e.date_prevue,
    v.immatriculation
FROM vehicules v
INNER JOIN entretiens e
    ON v.id = e.vehicule_id
WHERE e.date_prevue BETWEEN CURDATE()
    AND DATE_ADD(CURDATE(), INTERVAL 30 DAY)
    AND e.date_realisee IS NULL;

-- Q10 : Quels sont les 3 véhicules les plus loués ?

SELECT
    v.modele,
    v.immatriculation,
    COUNT(r.id) AS nombre_locations
FROM vehicules v
INNER JOIN reservations r
    ON v.id = r.vehicule_id
WHERE r.statut IN ('terminee', 'en_cours')
GROUP BY v.id
ORDER BY nombre_locations DESC, v.id ASC
LIMIT 3;