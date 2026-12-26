PRAGMA foreign_keys = ON;

BEGIN IMMEDIATE;

DELETE FROM ct_effectue;
DELETE FROM intervention;
DELETE FROM controle_technique;
DELETE FROM vehicule;
DELETE FROM proprietaire;
DELETE FROM categorie_detenues;
DELETE FROM modele;
DELETE FROM permis;
DELETE FROM adresse;
DELETE FROM ville;
DELETE FROM marque;
DELETE FROM energie;
DELETE FROM categorie;
DELETE FROM resultat_ct;
DELETE FROM type_intervention;

INSERT INTO resultat_ct (resultat_ct) VALUES
    ('ok'),
    ('reporte'),
    ('refuse');

INSERT INTO type_intervention (id_type_inter, nom_intervention) VALUES
    (1, 'plein'),
    (2, 'nettoyage'),
    (3, 'reparation'),
    (4, 'gardiennage');

INSERT INTO categorie (categorie) VALUES
    ('AM'),
    ('A1'),
    ('A2'),
    ('A'),
    ('B'),
    ('BE'),
    ('C1'),
    ('C'),
    ('CE'),
    ('D1'),
    ('D'),
    ('DE');

INSERT INTO energie (nom) VALUES
    ('Essence'),
    ('Diesel'),
    ('Electrique'),
    ('Hybride');

INSERT INTO marque (marque) VALUES
    ('Renault'),
    ('Peugeot'),
    ('Citroen'),
    ('Toyota'),
    ('Mercedes'),
    ('Ford'),
    ('Fiat');

INSERT INTO modele (id_modele, modele, marque, categorie, cylindree, puissance, nbr_place) VALUES
    (1, 'Clio 5', 'Renault', 'B', 1.3, 130, 5),
    (2, 'Kangoo', 'Renault', 'B', 1.5, 115, 2),
    (3, '208', 'Peugeot', 'B', 1.2, 110, 5),
    (4, 'Expert', 'Peugeot', 'B', 2.0, 150, 3),
    (5, 'C3', 'Citroen', 'B', 1.2, 110, 5),
    (6, 'Berlingo', 'Citroen', 'B', 1.6, 120, 2),
    (7, 'RAV4', 'Toyota', 'B', 2.5, 199, 5),
    (8, 'Sprinter', 'Mercedes', 'C1', 2.1, 170, 3),
    (9, 'Transit', 'Ford', 'C1', 2.0, 170, 3),
    (10, 'Ducato', 'Fiat', 'C1', 2.3, 150, 3),
    (11, 'Master', 'Renault', 'C1', 2.3, 150, 3),
    (12, 'Yaris', 'Toyota', 'B', 1.5, 116, 5),
    (13, 'Twingo', 'Renault', 'B', 1.0, 92, 4),
    (14, 'Partner', 'Peugeot', 'B', 1.6, 120, 2);

INSERT INTO ville (id_ville, nom_ville, code_postal) VALUES
    (1, 'Paris', '75001'),
    (2, 'Lyon', '69001'),
    (3, 'Marseille', '13001'),
    (4, 'Nantes', '44000'),
    (5, 'Bordeaux', '33000'),
    (6, 'Lille', '59000'),
    (7, 'Rennes', '35000'),
    (8, 'Strasbourg', '67000'),
    (9, 'Toulouse', '31000'),
    (10, 'Montpellier', '34000');

WITH RECURSIVE nums(n) AS (
    SELECT 1
    UNION ALL
    SELECT n + 1 FROM nums WHERE n < 10
)
INSERT INTO adresse (id_adresse, id_ville, num_rue, rue, complement)
SELECT
    n,
    n,
    1 + abs(random() % 199),
    CASE abs(random() % 8)
        WHEN 0 THEN 'Rue de la Paix'
        WHEN 1 THEN 'Avenue de la Republique'
        WHEN 2 THEN 'Boulevard Mirabeau'
        WHEN 3 THEN 'Rue Sainte-Catherine'
        WHEN 4 THEN 'Place Graslin'
        WHEN 5 THEN 'Rue des Lilas'
        WHEN 6 THEN 'Avenue Victor Hugo'
        ELSE 'Rue du Commerce'
    END,
    CASE abs(random() % 4)
        WHEN 0 THEN NULL
        WHEN 1 THEN 'Batiment ' || (1 + abs(random() % 5))
        WHEN 2 THEN 'Appartement ' || (1 + abs(random() % 30))
        ELSE 'Zone industrielle'
    END
FROM nums;

WITH RECURSIVE nums(n) AS (
    SELECT 1
    UNION ALL
    SELECT n + 1 FROM nums WHERE n < 10
)
INSERT INTO permis (num_permis)
SELECT
    'PERMIS-' || (2015 + abs(random() % 12)) || '-' ||
    printf('%04d', n) || '-' || upper(hex(randomblob(2)))
FROM nums;

WITH permis_numerotes AS (
    SELECT num_permis, row_number() OVER (ORDER BY rowid) AS n
    FROM permis
),
categories_requises(categorie) AS (
    VALUES ('B'), ('C1')
)
INSERT INTO categorie_detenues (num_permis, categorie)
SELECT num_permis, categorie
FROM permis_numerotes
CROSS JOIN categories_requises;

WITH permis_numerotes AS (
    SELECT num_permis, row_number() OVER (ORDER BY rowid) AS n
    FROM permis
)
INSERT INTO categorie_detenues (num_permis, categorie)
SELECT
    num_permis,
    CASE abs(random() % 5)
        WHEN 0 THEN 'AM'
        WHEN 1 THEN 'A1'
        WHEN 2 THEN 'A2'
        WHEN 3 THEN 'A'
        ELSE 'BE'
    END
FROM permis_numerotes;

WITH RECURSIVE nums(n) AS (
    SELECT 1
    UNION ALL
    SELECT n + 1 FROM nums WHERE n < 10
),
permis_numerotes AS (
    SELECT num_permis, row_number() OVER (ORDER BY rowid) AS n
    FROM permis
),
proprietaires_aleatoires AS MATERIALIZED (
    SELECT
        n,
        CASE abs(random() % 10)
            WHEN 0 THEN 'Martin'
            WHEN 1 THEN 'Bernard'
            WHEN 2 THEN 'Dubois'
            WHEN 3 THEN 'Thomas'
            WHEN 4 THEN 'Robert'
            WHEN 5 THEN 'Richard'
            WHEN 6 THEN 'Petit'
            WHEN 7 THEN 'Durand'
            WHEN 8 THEN 'Leroy'
            ELSE 'Moreau'
        END AS nom_proprio,
        CASE abs(random() % 10)
            WHEN 0 THEN 'Lucas'
            WHEN 1 THEN 'Emma'
            WHEN 2 THEN 'Louis'
            WHEN 3 THEN 'Chloe'
            WHEN 4 THEN 'Hugo'
            WHEN 5 THEN 'Lea'
            WHEN 6 THEN 'Nathan'
            WHEN 7 THEN 'Manon'
            WHEN 8 THEN 'Jules'
            ELSE 'Camille'
        END AS prenom_proprio,
        CASE abs(random() % 2) WHEN 0 THEN 'M' ELSE 'F' END AS sexe
    FROM nums
)
INSERT INTO proprietaire (
    id_proprio,
    nom_proprio,
    prenom_proprio,
    date_naissance,
    lieu_naissance,
    sexe,
    email_proprio,
    telephone_proprio,
    id_adresse_proprio,
    num_permis
)
SELECT
    a.n,
    a.nom_proprio,
    a.prenom_proprio,
    date(
        'now',
        '-' || (20 + abs(random() % 40)) || ' years',
        '-' || abs(random() % 365) || ' days'
    ),
    (SELECT nom_ville FROM ville ORDER BY random() LIMIT 1),
    a.sexe,
    lower(a.prenom_proprio || '.' || a.nom_proprio || '.' || a.n || '@example.fr'),
    '06 ' ||
        printf('%02d', abs(random() % 100)) || ' ' ||
        printf('%02d', abs(random() % 100)) || ' ' ||
        printf('%02d', abs(random() % 100)) || ' ' ||
        printf('%02d', abs(random() % 100)),
    a.n,
    p.num_permis
FROM proprietaires_aleatoires AS a
JOIN permis_numerotes AS p ON p.n = a.n;

WITH RECURSIVE nums(n) AS (
    SELECT 1
    UNION ALL
    SELECT n + 1 FROM nums WHERE n < 10
),
vehicules_aleatoires AS MATERIALIZED (
    SELECT
        n,
        upper(
            substr('ABCDEFGHJKLMNPRSTUVWXYZ', 1 + abs(random() % 23), 1) ||
            substr('ABCDEFGHJKLMNPRSTUVWXYZ', 1 + abs(random() % 23), 1) ||
            '-' || printf('%03d', n) || '-' ||
            substr('ABCDEFGHJKLMNPRSTUVWXYZ', 1 + abs(random() % 23), 1) ||
            substr('ABCDEFGHJKLMNPRSTUVWXYZ', 1 + abs(random() % 23), 1)
        ) AS immat,
        date('now', '-' || (1825 + abs(random() % 3650)) || ' days') AS date_mec,
        1 + abs(random() % 14) AS id_modele,
        upper(hex(randomblob(8)) || printf('%01X', n)) AS num_serie,
        abs(random() % 50001) AS kilometrage_achat,
        round(5000 + abs(random() % 3500001) / 100.0, 2) AS prix_achat,
        CASE abs(random() % 10)
            WHEN 0 THEN 'non_roulant'
            WHEN 1 THEN 'endommagé'
            WHEN 2 THEN 'endommagé'
            ELSE 'en_service'
        END AS etat,
        (SELECT nom FROM energie ORDER BY random() LIMIT 1) AS energie
    FROM nums
),
vehicules_complets AS MATERIALIZED (
    SELECT
        a.*,
        CASE
            WHEN (SELECT categorie FROM modele WHERE id_modele = a.id_modele) = 'C1'
                THEN 2800 + abs(random() % 701)
            ELSE 1200 + abs(random() % 801)
        END AS ptac
    FROM vehicules_aleatoires AS a
)
INSERT INTO vehicule (
    immat,
    date_mec,
    id_proprio,
    id_modele,
    num_serie,
    ptac,
    ptra,
    kilometrage_achat,
    prix_achat,
    etat,
    energie
)
SELECT
    immat,
    date_mec,
    n,
    id_modele,
    num_serie,
    ptac,
    ptac + CASE
        WHEN (SELECT categorie FROM modele WHERE id_modele = vehicules_complets.id_modele) = 'C1'
            THEN 1200 + abs(random() % 801)
        ELSE 700 + abs(random() % 501)
    END,
    kilometrage_achat,
    prix_achat,
    etat,
    energie
FROM vehicules_complets;

WITH RECURSIVE nums(n) AS (
    SELECT 1
    UNION ALL
    SELECT n + 1 FROM nums WHERE n < 20
),
controles_aleatoires AS MATERIALIZED (
    SELECT
        n,
        date('now', '-' || abs(random() % 730) || ' days') AS date_ct,
        CASE abs(random() % 10)
            WHEN 0 THEN 'refuse'
            WHEN 1 THEN 'reporte'
            WHEN 2 THEN 'reporte'
            ELSE 'ok'
        END AS resultat_ct
    FROM nums
)
INSERT INTO controle_technique (id_ct, date_ct, resultat_ct, observation_ct)
SELECT
    n,
    date_ct,
    resultat_ct,
    CASE resultat_ct
        WHEN 'ok' THEN
            CASE abs(random() % 3)
                WHEN 0 THEN 'Rien a signaler'
                WHEN 1 THEN 'Usure legere des pneus'
                ELSE 'Freins a surveiller'
            END
        WHEN 'reporte' THEN
            CASE abs(random() % 2)
                WHEN 0 THEN 'Pneus a remplacer'
                ELSE 'Eclairage a reprendre'
            END
        ELSE
            CASE abs(random() % 2)
                WHEN 0 THEN 'Corrosion importante'
                ELSE 'Freinage defaillant'
            END
    END
FROM controles_aleatoires;

WITH RECURSIVE nums(n) AS (
    SELECT 1
    UNION ALL
    SELECT n + 1 FROM nums WHERE n < 2
),
vehicules_numerotes AS (
    SELECT immat, row_number() OVER (ORDER BY immat) AS n_vehicule
    FROM vehicule
)
INSERT INTO ct_effectue (immat, id_ct)
SELECT v.immat, (v.n_vehicule - 1) * 2 + nums.n
FROM vehicules_numerotes AS v
CROSS JOIN nums;

WITH RECURSIVE nums(n) AS (
    SELECT 1
    UNION ALL
    SELECT n + 1 FROM nums WHERE n < 12
),
vehicules_numerotes AS (
    SELECT
        immat,
        kilometrage_achat,
        energie,
        row_number() OVER (ORDER BY immat) AS n_vehicule
    FROM vehicule
),
interventions_aleatoires AS MATERIALIZED (
    SELECT
        (v.n_vehicule - 1) * 12 + nums.n AS id_inter,
        v.immat,
        date(
            'now',
            '-' || ((12 - nums.n) * 25 + abs(random() % 20)) || ' days'
        ) AS date_inter,
        v.kilometrage_achat + nums.n * 1500 + abs(random() % 1000) AS kilometrage,
        CASE
            WHEN v.energie = 'Electrique' THEN 2 + abs(random() % 3)
            ELSE 1 + abs(random() % 4)
        END AS id_type_inter
    FROM vehicules_numerotes AS v
    CROSS JOIN nums
),
interventions_chiffrees AS MATERIALIZED (
    SELECT
        a.*,
        CASE
            WHEN id_type_inter = 1
                THEN round(1.5 + abs(random() % 1001) / 1000.0, 2)
        END AS prix_litre,
        CASE
            WHEN id_type_inter = 1
                THEN round(20 + abs(random() % 4001) / 100.0, 1)
        END AS volume
    FROM interventions_aleatoires AS a
)
INSERT INTO intervention (
    id_inter,
    immat,
    date,
    cout_inter,
    prix_litre,
    volume,
    kilometrage,
    id_type_inter,
    observation,
    intitule
)
SELECT
    id_inter,
    immat,
    date_inter,
    CASE id_type_inter
        WHEN 1 THEN round(prix_litre * volume, 2)
        WHEN 2 THEN round(30 + abs(random() % 12001) / 100.0, 2)
        WHEN 3 THEN round(100 + abs(random() % 140001) / 100.0, 2)
        ELSE round(50 + abs(random() % 25001) / 100.0, 2)
    END,
    prix_litre,
    volume,
    kilometrage,
    id_type_inter,
    CASE id_type_inter
        WHEN 3 THEN 'Reparation mecanique'
        WHEN 4 THEN 'Stationnement securise'
        ELSE NULL
    END,
    CASE id_type_inter
        WHEN 1 THEN 'Plein de carburant'
        WHEN 2 THEN
            CASE abs(random() % 3)
                WHEN 0 THEN 'Nettoyage interieur'
                WHEN 1 THEN 'Lavage complet'
                ELSE 'Nettoyage apres chantier'
            END
        WHEN 3 THEN
            CASE abs(random() % 5)
                WHEN 0 THEN 'Remplacement des freins'
                WHEN 1 THEN 'Revision de la distribution'
                WHEN 2 THEN 'Remplacement des pneumatiques'
                WHEN 3 THEN 'Reparation de l alternateur'
                ELSE 'Controle et reparation moteur'
            END
        ELSE 'Gardiennage du vehicule'
    END
FROM interventions_chiffrees;

COMMIT;
