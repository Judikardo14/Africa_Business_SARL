USE africa_business;

-- 1. Les 5 produits les plus vendus
SELECT p.id_produit, p.designation, SUM(lv.quantite) AS total_vendu
FROM produit p JOIN ligne_vente lv ON lv.id_produit = p.id_produit
GROUP BY p.id_produit, p.designation
ORDER BY total_vendu DESC LIMIT 5;

-- 2. Clients ayant effectué moins de 3 achats
SELECT c.id_client, c.nom, COUNT(v.id_vente) AS nb_achats
FROM client c LEFT JOIN vente v ON v.id_client = c.id_client
GROUP BY c.id_client, c.nom
HAVING COUNT(v.id_vente) < 3;

-- 3. Montant total des ventes par commercial
SELECT e.id_employe, e.nom, e.prenoms,
       COUNT(DISTINCT v.id_vente) AS nb_ventes,
       SUM(lv.quantite * lv.prix_unitaire) AS montant_ventes
FROM employe e JOIN vente v ON v.id_employe = e.id_employe
JOIN ligne_vente lv ON lv.id_vente = v.id_vente
GROUP BY e.id_employe, e.nom, e.prenoms;

-- 4. Fournisseurs de l'entreprise
SELECT id_fournisseur, nom, telephone, adresse
FROM fournisseur ORDER BY nom;

-- 5. Produits jamais vendus
SELECT p.id_produit, p.designation
FROM produit p LEFT JOIN ligne_vente lv ON lv.id_produit = p.id_produit
WHERE lv.id_produit IS NULL;

-- 6. Factures impayées ou partiellement payées
SELECT f.id_facture, f.montant_total,
       COALESCE(SUM(pa.montant), 0) AS deja_paye,
       f.montant_total - COALESCE(SUM(pa.montant), 0) AS reste_a_payer
FROM facture f LEFT JOIN paiement pa ON pa.id_facture = f.id_facture
GROUP BY f.id_facture, f.montant_total
HAVING COALESCE(SUM(pa.montant), 0) < f.montant_total;

-- 7. Montant total des paiements reçus
SELECT SUM(montant) AS total_paiements FROM paiement;

-- 8. Ventes réalisées entre deux dates (borne haute exclue)
SELECT v.id_vente, v.date_vente, c.nom AS client,
       SUM(lv.quantite * lv.prix_unitaire) AS montant
FROM vente v JOIN client c ON c.id_client = v.id_client
JOIN ligne_vente lv ON lv.id_vente = v.id_vente
WHERE v.date_vente >= '2026-01-01' AND v.date_vente < '2027-01-01'
GROUP BY v.id_vente, v.date_vente, c.nom;

-- 9. Meilleur client selon le montant total de ses achats
SELECT c.id_client, c.nom, SUM(lv.quantite * lv.prix_unitaire) AS total_achats
FROM client c JOIN vente v ON v.id_client = c.id_client
JOIN ligne_vente lv ON lv.id_vente = v.id_vente
GROUP BY c.id_client, c.nom
ORDER BY total_achats DESC LIMIT 1;

-- 10. Chiffre d'affaires de chaque commercial (encaissé)
SELECT e.id_employe, e.nom, e.prenoms, COALESCE(SUM(pa.montant), 0) AS ca_encaisse
FROM employe e JOIN vente v ON v.id_employe = e.id_employe
JOIN facture f ON f.id_vente = v.id_vente
LEFT JOIN paiement pa ON pa.id_facture = f.id_facture
GROUP BY e.id_employe, e.nom, e.prenoms;

-- 11. (Complémentaire) Produits au niveau ou sous le seuil d'alerte
SELECT id_produit, designation, stock, seuil_alerte
FROM produit WHERE stock <= seuil_alerte ORDER BY stock;

-- 12. (Complémentaire) Recettes journalières
SELECT DATE(date_paiement) AS jour, SUM(montant) AS recette
FROM paiement GROUP BY DATE(date_paiement) ORDER BY jour DESC;