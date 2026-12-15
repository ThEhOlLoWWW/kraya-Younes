CREATE DATABASE kraya;
USE kraya;

CREATE TABLE clients(
id INT PRIMARY KEY AUTO_INCREMENT,
nom VARCHAR(100) NOT NULL,
prenom VARCHAR(100) NOT NULL,
telephone CHAR(10) NOT NULL UNIQUE,
email VARCHAR(150),
ville VARCHAR(100),
date_permis DATE,

CHECK(telephone REGEXP '^06[0-9]{8}$')
);

CREATE TABLE vehicules (
    id INT PRIMARY KEY AUTO_INCREMENT,
    immatriculation CHAR(9) NOT NULL UNIQUE,
    marque VARCHAR(50) NOT NULL,
    modele VARCHAR(100) NOT NULL,
    annee YEAR NOT NULL,
    carburant VARCHAR(30) NOT NULL,
    couleur VARCHAR(30) NOT NULL,
    prix_jour_centimes INT NOT NULL,
    kilometrage INT NOT NULL,

    CHECK (REGEXP_LIKE(immatriculation, '^[0-9]{5}-[A-Z]-[0-9]$', 'c')),
    CHECK (prix_jour_centimes BETWEEN 20000 AND 80000),
    CHECK (kilometrage >= 0)
);

CREATE TABLE reservations ( 
    id INT AUTO_INCREMENT PRIMARY KEY,
    client_id INT NOT NULL,
    vehicule_id INT NOT NULL,
    date_debut DATE NOT NULL,
    date_fin DATE NOT NULL,
    prix_jour_centimes INT NOT NULL,
    caution_centimes INT NOT NULL,
    statut VARCHAR(20) NOT NULL DEFAULT 'en_attente',
    date_creation DATE NULL,

    FOREIGN KEY (client_id) REFERENCES clients(id)
        ON DELETE RESTRICT,
    FOREIGN KEY (vehicule_id) REFERENCES vehicules(id)
        ON DELETE RESTRICT,

    CHECK (date_fin > date_debut),
    CHECK (prix_jour_centimes BETWEEN 20000 AND 80000),
    CHECK (caution_centimes BETWEEN 0 AND 500000),
    CHECK (statut IN ('en_attente', 'confirmee', 'terminee', 'annulee', 'en_cours')),
    UNIQUE (client_id, date_debut)
); 

CREATE TABLE paiements (
    id INT AUTO_INCREMENT PRIMARY KEY,
    reservation_id INT NOT NULL,
    date_paiement DATE NOT NULL,
    montant_centimes INT NOT NULL,
    mode VARCHAR(20) NOT NULL,

    FOREIGN KEY (reservation_id) REFERENCES reservations(id)
        ON DELETE CASCADE,

    CHECK (montant_centimes > 0),
    CHECK (mode IN ('especes', 'carte', 'virement'))
);

CREATE TABLE entretiens (
    id INT AUTO_INCREMENT PRIMARY KEY,
    vehicule_id INT NOT NULL,
    type VARCHAR(100) NOT NULL,
    date_prevue DATE NOT NULL,
    date_realisee DATE,
    cout_centimes INT NOT NULL,

    FOREIGN KEY (vehicule_id) REFERENCES vehicules(id)
        ON DELETE RESTRICT,
    
    CHECK (cout_centimes >= 0)
);