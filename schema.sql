CREATE DATABASE kraya;
USE kraya;

CREATE TABLE client(
id INT PRIMARY KEY AUTO_INCREMENT,
nom VARCHAR(100) NOT NULL,
prenom VARCHAR(100) NOT NULL,
telephone CHAR(10) NOT NULL UNIQUE,
email VARCHAR(150),
ville VARCHAR(100),
date_permis DATE,

CHECK(telephone REGEXP '^06[0-9]{8}$')
);

CREATE TABLE vehicule (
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