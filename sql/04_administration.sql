-- Administration : utilisateurs, privilèges, sécurité (exécuter en root)
-- ATTENTION : remplacer les mots de passe ci-dessous avant tout usage réel.

DROP USER IF EXISTS 'directeur'@'localhost', 'commercial'@'localhost',
                    'resp_achats'@'localhost', 'magasinier'@'localhost',
                    'comptable'@'localhost', 'gest_rh'@'localhost',
                    'admin_bd'@'localhost';

-- Création des comptes par acteur
CREATE USER 'directeur'@'localhost'   IDENTIFIED BY 'Dg#Abs2026!x';
CREATE USER 'commercial'@'localhost'  IDENTIFIED BY 'Com#Abs2026!x';
CREATE USER 'resp_achats'@'localhost' IDENTIFIED BY 'Ach#Abs2026!x';
CREATE USER 'magasinier'@'localhost'  IDENTIFIED BY 'Mag#Abs2026!x';
CREATE USER 'comptable'@'localhost'   IDENTIFIED BY 'Cpt#Abs2026!x';
CREATE USER 'gest_rh'@'localhost'     IDENTIFIED BY 'Rh#Abs2026!x';
CREATE USER 'admin_bd'@'localhost'    IDENTIFIED BY 'Adm#Abs2026!x';

-- Directeur : lecture seule sur toutes les tables
GRANT SELECT ON africa_business.* TO 'directeur'@'localhost';

-- Commercial : clients, ventes, lignes, factures ; lecture produits (stock géré par trigger)
GRANT SELECT, INSERT, UPDATE, DELETE ON africa_business.client      TO 'commercial'@'localhost';
GRANT SELECT, INSERT, UPDATE         ON africa_business.vente       TO 'commercial'@'localhost';
GRANT SELECT, INSERT, UPDATE         ON africa_business.ligne_vente TO 'commercial'@'localhost';
GRANT SELECT, INSERT, UPDATE         ON africa_business.facture     TO 'commercial'@'localhost';
GRANT SELECT                         ON africa_business.produit     TO 'commercial'@'localhost';

-- Responsable achats : fournisseurs et commandes
GRANT SELECT, INSERT, UPDATE, DELETE ON africa_business.fournisseur          TO 'resp_achats'@'localhost';
GRANT SELECT, INSERT, UPDATE         ON africa_business.commande_fournisseur TO 'resp_achats'@'localhost';
GRANT SELECT, INSERT, UPDATE         ON africa_business.ligne_commande       TO 'resp_achats'@'localhost';
GRANT SELECT                         ON africa_business.produit              TO 'resp_achats'@'localhost';

-- Magasinier : produits, catégories, réception des commandes (statut uniquement)
GRANT SELECT, INSERT, UPDATE, DELETE ON africa_business.produit              TO 'magasinier'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON africa_business.categorie            TO 'magasinier'@'localhost';
GRANT SELECT                         ON africa_business.commande_fournisseur TO 'magasinier'@'localhost';
GRANT SELECT                         ON africa_business.ligne_commande       TO 'magasinier'@'localhost';
GRANT UPDATE (statut)                ON africa_business.commande_fournisseur TO 'magasinier'@'localhost';

-- Comptable : paiements, factures et consultation des ventes
GRANT SELECT, INSERT, UPDATE ON africa_business.paiement TO 'comptable'@'localhost';
GRANT SELECT, INSERT, UPDATE ON africa_business.facture  TO 'comptable'@'localhost';
GRANT SELECT                 ON africa_business.vente    TO 'comptable'@'localhost';

-- Gestionnaire RH : employés (sans accès en lecture à mot_de_passe_hash) et services
GRANT SELECT (id_employe, nom, prenoms, adresse, telephone, fonction, login, id_service)
      ON africa_business.employe TO 'gest_rh'@'localhost';
GRANT INSERT, UPDATE, DELETE ON africa_business.employe TO 'gest_rh'@'localhost';
GRANT SELECT, INSERT, UPDATE ON africa_business.service TO 'gest_rh'@'localhost';

-- Administrateur BD : tous les droits sur la base
GRANT ALL PRIVILEGES ON africa_business.* TO 'admin_bd'@'localhost';

-- Sécurisation : renouvellement tous les 90 jours et plafond de connexions simultanées
ALTER USER 'directeur'@'localhost', 'commercial'@'localhost', 'resp_achats'@'localhost',
           'magasinier'@'localhost', 'comptable'@'localhost', 'gest_rh'@'localhost',
           'admin_bd'@'localhost' PASSWORD EXPIRE INTERVAL 90 DAY;

ALTER USER 'directeur'@'localhost'   WITH MAX_USER_CONNECTIONS 2;
ALTER USER 'commercial'@'localhost'  WITH MAX_USER_CONNECTIONS 3;
ALTER USER 'resp_achats'@'localhost' WITH MAX_USER_CONNECTIONS 2;
ALTER USER 'magasinier'@'localhost'  WITH MAX_USER_CONNECTIONS 2;
ALTER USER 'comptable'@'localhost'   WITH MAX_USER_CONNECTIONS 2;
ALTER USER 'gest_rh'@'localhost'     WITH MAX_USER_CONNECTIONS 2;
ALTER USER 'admin_bd'@'localhost'    WITH MAX_USER_CONNECTIONS 2;

-- Sécurisation du compte root et suppression des comptes anonymes (à adapter) :
-- ALTER USER 'root'@'localhost' IDENTIFIED BY '<mot_de_passe_root_fort>';
DROP USER IF EXISTS ''@'localhost';

FLUSH PRIVILEGES;
SHOW GRANTS FOR 'commercial'@'localhost';

-- ===== SAUVEGARDE COMPLÈTE ET RESTAURATION (Invite de commandes Windows, Laragon) =====
-- cd C:\laragon\bin\mysql\<version>\bin
-- mysqldump -u root -p --routines --triggers africa_business > ..\..\..\..\sql\backup\africa_business_full.sql
-- mysql -u root -p -e "CREATE DATABASE africa_business_test CHARACTER SET utf8mb4;"
-- mysql -u root -p africa_business_test < ..\..\..\..\sql\backup\africa_business_full.sql

-- Contrôle : comparer le nombre de lignes par table entre les deux bases
SELECT table_schema, table_name, table_rows
FROM information_schema.tables
WHERE table_schema IN ('africa_business', 'africa_business_test')
ORDER BY table_name, table_schema;