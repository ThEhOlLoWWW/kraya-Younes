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

