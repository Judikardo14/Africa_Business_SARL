USE africa_business;

INSERT INTO service (nom) VALUES
('Direction Générale'),
('Commercial'),
('Achats'),
('Magasin'),
('Comptabilité'),
('Ressources humaines');

INSERT INTO employe (nom, prenoms, adresse, telephone, fonction, login, mot_de_passe_hash, id_service) VALUES
('AGBO','Koffi Jean','Cotonou','0197000001','Directeur Général','dg',SHA2('dg2026',256),1),
('HOUNKPATIN','Marie Estelle','Abomey-Calavi','0197000002','Responsable RH','rh',SHA2('rh2026',256),6),
('SOSSOU','Adjovi Clarisse','Cotonou','0197000003','Commercial','com1',SHA2('com12026',256),2),
('DOSSOU','Fiacre','Porto-Novo','0197000004','Commercial','com2',SHA2('com22026',256),2),
('TOKPO','Casimir','Cotonou','0197000005','Responsable des achats','achats',SHA2('achats2026',256),3),
('ZINSOU','Parfait','Godomey','0197000006','Magasinier','magasin',SHA2('mag2026',256),4),
('GBEDO','Hermine','Cotonou','0197000007','Comptable','compta',SHA2('cpt2026',256),5);

INSERT INTO client (nom, telephone, adresse, email) VALUES
('Société SOGEBAT','0196100001','Cotonou','contact@sogebat.bj'),
('Cabinet LEGBA','0196100002','Porto-Novo','info@legba.bj'),
('Ecole Les Lauréats','0196100003','Abomey-Calavi','direction@laureats.bj'),
('Pharmacie Saint Michel','0196100004','Cotonou','stmichel@mail.bj'),
('ADJOVI Prosper','0196100005','Bohicon',NULL),
('Hôtel Le Bénin','0196100006','Ouidah','hotel@lebenin.bj');

INSERT INTO fournisseur (nom, telephone, adresse) VALUES
('TechImport Bénin','0195200001','Cotonou'),
('Office Plus Afrique','0195200002','Lomé'),
('Global Print','0195200003','Cotonou');

INSERT INTO categorie (libelle) VALUES
('Ordinateurs'),
('Périphériques'),
('Imprimantes'),
('Fournitures bureautiques'),
('Stockage'),
('Écrans et câbles');

-- Stock initial avant les ventes ci-dessous (les triggers décrémenteront automatiquement)
INSERT INTO produit (designation, prix_achat, prix_vente, stock, seuil_alerte, id_categorie) VALUES
('Ordinateur portable HP 15',280000,330000,10,3,1), -- restera 6 après ventes (3+1)
('PC de bureau Dell',250000,300000,5,2,1),          -- restera 3 après ventes (2)
('Souris sans fil',3000,5000,48,10,2),             -- restera 40 après ventes (2+4+2)
('Clavier USB',4000,7000,28,10,2),                 -- restera 25 après ventes (2+1)
('Imprimante Canon',90000,115000,4,2,3),           -- restera 2 après ventes (1+1)
('Rame papier A4',2500,3500,100,20,4),             -- restera 90 après ventes (5+5)
('Clé USB 32 Go',2500,4500,40,10,5),               -- restera 30 après ventes (10)
('Écran 24 pouces',70000,90000,8,3,6),             -- jamais vendu
('Câble HDMI 2 m',1500,3000,50,10,6);              -- jamais vendu

INSERT INTO vente (date_vente, id_client, id_employe) VALUES
('2026-11-03 10:15:00',1,3),
('2026-11-05 11:00:00',2,3),
('2026-11-10 09:30:00',1,4),
('2026-11-12 15:45:00',3,4),
('2026-11-18 14:20:00',4,3),
('2026-11-22 16:05:00',1,3),
('2026-11-25 10:50:00',2,4),
('2026-12-01 12:10:00',1,4);

INSERT INTO ligne_vente (id_vente, id_produit, quantite, prix_unitaire) VALUES
(1,1,3,330000),(1,3,2,5000),
(2,5,1,115000),(2,6,5,3500),
(3,2,2,300000),(3,4,2,7000),
(4,7,10,4500),(4,3,4,5000),
(5,1,1,330000),
(6,6,5,3500),(6,4,1,7000),
(7,5,1,115000),
(8,3,2,5000);

INSERT INTO facture (date_facture, montant_total, statut, id_vente) VALUES
('2026-11-03 10:20:00',1000000,'payee',1),
('2026-11-05 11:05:00',132500,'payee',2),
('2026-11-10 09:35:00',614000,'partielle',3),
('2026-11-12 15:50:00',65000,'impayee',4),
('2026-11-18 14:25:00',330000,'payee',5),
('2026-11-22 16:10:00',24500,'payee',6),
('2026-11-25 10:55:00',115000,'partielle',7),
('2026-12-01 12:15:00',10000,'impayee',8);

INSERT INTO paiement (date_paiement, montant, mode, id_facture) VALUES
('2026-11-03 10:25:00',600000,'virement',1),
('2026-11-20 09:00:00',400000,'virement',1),
('2026-11-05 11:10:00',132500,'especes',2),
('2026-11-10 09:40:00',300000,'mobile_money',3),
('2026-11-18 14:30:00',330000,'especes',5),
('2026-11-22 16:15:00',24500,'especes',6),
('2026-11-25 11:00:00',50000,'mobile_money',7);

INSERT INTO commande_fournisseur (date_commande, statut, id_fournisseur, id_employe) VALUES
('2026-10-20','recue',1,5),
('2026-11-15','recue',2,5),
('2026-12-02','envoyee',3,5);

INSERT INTO ligne_commande (id_commande, id_produit, quantite, prix_achat) VALUES
(1,1,10,280000),(1,2,5,250000),
(2,3,50,3000),(2,4,30,4000),(2,7,40,2500),
(3,5,4,90000),(3,6,100,2500);