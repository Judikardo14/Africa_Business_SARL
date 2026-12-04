# AFRICA BUSINESS SARL : dispositif de gestion informatisé

Conception d'un système de gestion pour une entreprise de vente de matériel informatique et d'outils bureautiques : analyse des besoins, modélisation UML, conception et administration d'une base de données MySQL.

## Livrables

| Livrable | Contenu | Accès |
|---|---|---|
| Livrable 1 : analyse fonctionnelle | Analyse des besoins, acteurs et interactions, règles de gestion, modélisation, MCD/MLD/MPD, administration | [`Analyse Gestion Informatique`](Analyse_Gestion_Informatique.pdf) |
| Livrable 2 : dossier de modélisation UML | Cas d'utilisation, classes, séquence, activité, composants, déploiement | Liens Lucidchart ci-dessous |
| Base de données | Scripts SQL : schéma, données, requêtes, administration | Dossier [`sql/`](sql/) |

## Diagrammes (Lucidchart)

Tous les diagrammes sont dans catégorisés en deux documents : Un pour les diagrammes UML et un pour les modèles de données à raison d'un diagramme ou modèle par page. Les liens ci-dessous permettent d'ouvrir les diagrammes et modèles dans Lucidchart. Cliquez sur ouvrir pour y accéder.

| Diagramme | Lien |
|---|---|
| Cas d'utilisation(Page1), Classes (Page2), séquence(Page3), activité(Page4), composants(Page5) | [Ouvrir](https://lucid.app/lucidchart/28cd591e-ce92-4eb0-be3b-5b2208dda03d/edit?viewport_loc=-135%2C128%2C2150%2C1053%2C0_0&invitationId=inv_7ec1bf30-c121-4cab-a81e-f79708b97bc1) |


| Modèle de données | Lien |
|---|---|
|MCD (Page1) , MCD (Page2) , MLD (Page3) | [Ouvrir](https://lucid.app/lucidchart/c4633d8f-03ae-475e-8a9e-32aecd044aa3/edit?view_items=0dASjN1g_Y6o&page=0_0&invitationId=inv_3b2998d9-9d3e-42b3-99de-fcefa3ac309c) |

## Structure du dépôt

```
├── README.md
├── Analyse_Gestion_Informatique.pdf
└── sql/
    ├── 01_schema.sql          Création de la base et des tables
    ├── 02_donnees.sql         Jeu de données de test
    ├── 03_requetes.sql        Requêtes de gestion
    ├── 04_administration.sql  Utilisateurs, privilèges, sécurité, sauvegarde et restauration
    └── backup/                Sauvegarde complète (africa_business_full.sql)
```

## Installation de la base (Laragon + phpMyAdmin)

1. Démarrer Laragon (Apache + MySQL) et ouvrir phpMyAdmin.
2. Onglet **Importer** : importer dans l'ordre `01_schema.sql` puis `02_donnees.sql`.
3. Onglet **SQL** : exécuter `03_requetes.sql`, puis `04_administration.sql` avec le compte `root`.
4. Sauvegarde et restauration : voir l'annexe B de `Analyse Gestion Informatique`.

## Auteur

Judicaël Karol DOBOEVI, ENSGMM (UNSTIM), GMM 2
