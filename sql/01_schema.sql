-- AFRICA BUSINESS SARL : schéma (MySQL 8 / MariaDB, Laragon + phpMyAdmin)
DROP DATABASE IF EXISTS africa_business;
CREATE DATABASE africa_business CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE africa_business;

CREATE TABLE service (
  id_service INT AUTO_INCREMENT PRIMARY KEY,
  nom VARCHAR(80) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE employe (
  id_employe INT AUTO_INCREMENT PRIMARY KEY,
  nom VARCHAR(60) NOT NULL,
  prenoms VARCHAR(100) NOT NULL,
  adresse VARCHAR(150),
  telephone VARCHAR(20),
  fonction VARCHAR(60),
  login VARCHAR(40) NOT NULL UNIQUE,
  mot_de_passe_hash VARCHAR(255) NOT NULL,
  id_service INT NOT NULL,
  CONSTRAINT fk_employe_service FOREIGN KEY (id_service)
    REFERENCES service(id_service) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE client (
  id_client INT AUTO_INCREMENT PRIMARY KEY,
  nom VARCHAR(100) NOT NULL,
  telephone VARCHAR(20),
  adresse VARCHAR(150),
  email VARCHAR(100)
) ENGINE=InnoDB;

CREATE TABLE fournisseur (
  id_fournisseur INT AUTO_INCREMENT PRIMARY KEY,
  nom VARCHAR(100) NOT NULL,
  telephone VARCHAR(20),
  adresse VARCHAR(150)
) ENGINE=InnoDB;

CREATE TABLE categorie (
  id_categorie INT AUTO_INCREMENT PRIMARY KEY,
  libelle VARCHAR(80) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE produit (
  id_produit INT AUTO_INCREMENT PRIMARY KEY,
  designation VARCHAR(120) NOT NULL,
  prix_achat DECIMAL(12,2) NOT NULL CHECK (prix_achat > 0),
  prix_vente DECIMAL(12,2) NOT NULL CHECK (prix_vente > 0),
  stock INT UNSIGNED NOT NULL DEFAULT 0,
  seuil_alerte INT UNSIGNED NOT NULL DEFAULT 5,
  id_categorie INT NOT NULL,
  CHECK (prix_vente >= prix_achat),
  CONSTRAINT fk_produit_categorie FOREIGN KEY (id_categorie)
    REFERENCES categorie(id_categorie) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE vente (
  id_vente INT AUTO_INCREMENT PRIMARY KEY,
  date_vente DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  id_client INT NOT NULL,
  id_employe INT NOT NULL,
  CONSTRAINT fk_vente_client FOREIGN KEY (id_client)
    REFERENCES client(id_client) ON DELETE RESTRICT,
  CONSTRAINT fk_vente_employe FOREIGN KEY (id_employe)
    REFERENCES employe(id_employe) ON DELETE RESTRICT,
  INDEX idx_vente_date (date_vente)
) ENGINE=InnoDB;

CREATE TABLE ligne_vente (
  id_vente INT NOT NULL,
  id_produit INT NOT NULL,
  quantite INT UNSIGNED NOT NULL CHECK (quantite > 0),
  prix_unitaire DECIMAL(12,2) NOT NULL CHECK (prix_unitaire > 0),
  PRIMARY KEY (id_vente, id_produit),
  CONSTRAINT fk_lv_vente FOREIGN KEY (id_vente)
    REFERENCES vente(id_vente) ON DELETE RESTRICT,
  CONSTRAINT fk_lv_produit FOREIGN KEY (id_produit)
    REFERENCES produit(id_produit) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE facture (
  id_facture INT AUTO_INCREMENT PRIMARY KEY,
  date_facture DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  montant_total DECIMAL(12,2) NOT NULL CHECK (montant_total >= 0),
  statut ENUM('impayee','partielle','payee') NOT NULL DEFAULT 'impayee',
  id_vente INT NOT NULL UNIQUE,
  CONSTRAINT fk_facture_vente FOREIGN KEY (id_vente)
    REFERENCES vente(id_vente) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE paiement (
  id_paiement INT AUTO_INCREMENT PRIMARY KEY,
  date_paiement DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  montant DECIMAL(12,2) NOT NULL CHECK (montant > 0),
  mode ENUM('especes','mobile_money','virement','cheque') NOT NULL,
  id_facture INT NOT NULL,
  CONSTRAINT fk_paiement_facture FOREIGN KEY (id_facture)
    REFERENCES facture(id_facture) ON DELETE RESTRICT,
  INDEX idx_paiement_date (date_paiement)
) ENGINE=InnoDB;

CREATE TABLE commande_fournisseur (
  id_commande INT AUTO_INCREMENT PRIMARY KEY,
  date_commande DATE NOT NULL,
  statut ENUM('brouillon','envoyee','partielle','recue','annulee') NOT NULL DEFAULT 'brouillon',
  id_fournisseur INT NOT NULL,
  id_employe INT NOT NULL,
  CONSTRAINT fk_cf_fournisseur FOREIGN KEY (id_fournisseur)
    REFERENCES fournisseur(id_fournisseur) ON DELETE RESTRICT,
  CONSTRAINT fk_cf_employe FOREIGN KEY (id_employe)
    REFERENCES employe(id_employe) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE ligne_commande (
  id_commande INT NOT NULL,
  id_produit INT NOT NULL,
  quantite INT UNSIGNED NOT NULL CHECK (quantite > 0),
  prix_achat DECIMAL(12,2) NOT NULL CHECK (prix_achat > 0),
  PRIMARY KEY (id_commande, id_produit),
  CONSTRAINT fk_lc_commande FOREIGN KEY (id_commande)
    REFERENCES commande_fournisseur(id_commande) ON DELETE RESTRICT,
  CONSTRAINT fk_lc_produit FOREIGN KEY (id_produit)
    REFERENCES produit(id_produit) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Triggers : contrôle et mise à jour automatique du stock (RG3)
DELIMITER $$
CREATE TRIGGER trg_ligne_vente_bi BEFORE INSERT ON ligne_vente
FOR EACH ROW
BEGIN
  DECLARE v_stock INT;
  SELECT stock INTO v_stock FROM produit
  WHERE id_produit = NEW.id_produit FOR UPDATE;
  IF v_stock < NEW.quantite THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Stock insuffisant';
  END IF;
END$$

CREATE TRIGGER trg_ligne_vente_ai AFTER INSERT ON ligne_vente
FOR EACH ROW
BEGIN
  UPDATE produit SET stock = stock - NEW.quantite
  WHERE id_produit = NEW.id_produit;
END$$
DELIMITER ;