PRAGMA foreign_keys = ON;

BEGIN IMMEDIATE;

DROP TABLE IF EXISTS ct_effectue;
DROP TABLE IF EXISTS intervention;
DROP TABLE IF EXISTS controle_technique;
DROP TABLE IF EXISTS vehicule;
DROP TABLE IF EXISTS proprietaire;
DROP TABLE IF EXISTS categorie_detenues;
DROP TABLE IF EXISTS modele;
DROP TABLE IF EXISTS permis;
DROP TABLE IF EXISTS type_intervention;
DROP TABLE IF EXISTS resultat_ct;
DROP TABLE IF EXISTS energie;
DROP TABLE IF EXISTS marque;
DROP TABLE IF EXISTS categorie;
DROP TABLE IF EXISTS adresse;
DROP TABLE IF EXISTS ville;

CREATE TABLE ville (
    id_ville INTEGER PRIMARY KEY,
    nom_ville VARCHAR(256) NOT NULL,
    code_postal VARCHAR(5) NOT NULL CHECK (code_postal GLOB '[0-9][0-9][0-9][0-9][0-9]')
);

CREATE TABLE adresse (
    id_adresse INTEGER PRIMARY KEY,
    id_ville INTEGER NOT NULL,
    num_rue INTEGER,
    rue VARCHAR(256),
    complement VARCHAR(256),
    FOREIGN KEY (id_ville) REFERENCES ville(id_ville)
);

CREATE TABLE marque (
    marque VARCHAR(256) PRIMARY KEY NOT NULL
);

CREATE TABLE categorie (
    categorie VARCHAR(256) PRIMARY KEY NOT NULL
);

CREATE TABLE resultat_ct (
    resultat_ct VARCHAR(32) PRIMARY KEY NOT NULL
        CHECK (resultat_ct IN ('ok', 'reporte', 'refuse'))
);

CREATE TABLE type_intervention (
    id_type_inter INTEGER PRIMARY KEY,
    nom_intervention VARCHAR(256) NOT NULL UNIQUE
);

CREATE TABLE permis (
    num_permis VARCHAR(256) PRIMARY KEY NOT NULL
);

CREATE TABLE energie (
    nom VARCHAR(256) PRIMARY KEY NOT NULL
);

CREATE TABLE modele (
    id_modele INTEGER PRIMARY KEY,
    modele VARCHAR(256) NOT NULL,
    marque VARCHAR(256) NOT NULL,
    categorie VARCHAR(256) NOT NULL,
    cylindree NUMERIC CHECK (cylindree IS NULL OR cylindree >= 0),
    puissance NUMERIC CHECK (puissance IS NULL OR puissance >= 0),
    nbr_place INTEGER CHECK (nbr_place IS NULL OR nbr_place > 0),
    FOREIGN KEY (marque) REFERENCES marque(marque) ON UPDATE CASCADE,
    FOREIGN KEY (categorie) REFERENCES categorie(categorie) ON UPDATE CASCADE
);

CREATE TABLE proprietaire (
    id_proprio INTEGER PRIMARY KEY,
    nom_proprio VARCHAR(256) NOT NULL,
    prenom_proprio VARCHAR(256) NOT NULL,
    date_naissance DATE,
    lieu_naissance VARCHAR(256),
    sexe VARCHAR(1) CHECK (sexe IS NULL OR sexe IN ('M', 'F')),
    email_proprio VARCHAR(256) NOT NULL UNIQUE,
    telephone_proprio VARCHAR(32),
    id_adresse_proprio INTEGER NOT NULL,
    num_permis VARCHAR(256),
    FOREIGN KEY (id_adresse_proprio) REFERENCES adresse(id_adresse),
    FOREIGN KEY (num_permis) REFERENCES permis(num_permis) ON UPDATE CASCADE
);

CREATE TABLE vehicule (
    immat VARCHAR(32) PRIMARY KEY NOT NULL,
    date_mec DATE,
    id_proprio INTEGER,
    id_modele INTEGER,
    num_serie VARCHAR(256) UNIQUE,
    ptac NUMERIC CHECK (ptac IS NULL OR ptac >= 0),
    ptra NUMERIC CHECK (ptra IS NULL OR ptra >= 0),
    kilometrage_achat NUMERIC CHECK (kilometrage_achat IS NULL OR kilometrage_achat >= 0),
    prix_achat NUMERIC CHECK (prix_achat IS NULL OR prix_achat >= 0),
    etat VARCHAR(256) CHECK (etat IS NULL OR etat IN ('en_service', 'endommagé', 'non_roulant')),
    energie VARCHAR(256),
    FOREIGN KEY (id_proprio) REFERENCES proprietaire(id_proprio),
    FOREIGN KEY (id_modele) REFERENCES modele(id_modele),
    FOREIGN KEY (energie) REFERENCES energie(nom) ON UPDATE CASCADE
);

CREATE TABLE categorie_detenues (
    num_permis VARCHAR(256) NOT NULL,
    categorie VARCHAR(256) NOT NULL,
    PRIMARY KEY (num_permis, categorie),
    FOREIGN KEY (num_permis) REFERENCES permis(num_permis) ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY (categorie) REFERENCES categorie(categorie) ON UPDATE CASCADE
);

CREATE TABLE controle_technique (
    id_ct INTEGER PRIMARY KEY,
    date_ct DATE NOT NULL,
    resultat_ct VARCHAR(32) NOT NULL,
    observation_ct VARCHAR(256),
    FOREIGN KEY (resultat_ct) REFERENCES resultat_ct(resultat_ct)
);

CREATE TABLE intervention (
    id_inter INTEGER PRIMARY KEY,
    immat VARCHAR(32) NOT NULL,
    date DATE,
    cout_inter NUMERIC CHECK (cout_inter IS NULL OR cout_inter >= 0),
    prix_litre NUMERIC CHECK (prix_litre IS NULL OR prix_litre >= 0),
    volume NUMERIC CHECK (volume IS NULL OR volume >= 0),
    kilometrage NUMERIC CHECK (kilometrage IS NULL OR kilometrage >= 0),
    id_type_inter INTEGER,
    observation VARCHAR(256),
    intitule VARCHAR(256),
    FOREIGN KEY (immat) REFERENCES vehicule(immat) ON DELETE CASCADE,
    FOREIGN KEY (id_type_inter) REFERENCES type_intervention(id_type_inter)
);

CREATE TABLE ct_effectue (
    immat VARCHAR(32) NOT NULL,
    id_ct INTEGER NOT NULL,
    PRIMARY KEY (immat, id_ct),
    FOREIGN KEY (immat) REFERENCES vehicule(immat) ON DELETE CASCADE,
    FOREIGN KEY (id_ct) REFERENCES controle_technique(id_ct) ON DELETE CASCADE
);

CREATE INDEX idx_adresse_id_ville ON adresse(id_ville);
CREATE INDEX idx_proprietaire_id_adresse ON proprietaire(id_adresse_proprio);
CREATE INDEX idx_proprietaire_num_permis ON proprietaire(num_permis);
CREATE INDEX idx_modele_marque ON modele(marque);
CREATE INDEX idx_modele_categorie ON modele(categorie);
CREATE INDEX idx_vehicule_id_proprio ON vehicule(id_proprio);
CREATE INDEX idx_vehicule_id_modele ON vehicule(id_modele);
CREATE INDEX idx_intervention_immat_date ON intervention(immat, date DESC, id_inter DESC);
CREATE INDEX idx_intervention_id_type ON intervention(id_type_inter);
CREATE INDEX idx_controle_technique_date ON controle_technique(date_ct DESC);
CREATE INDEX idx_ct_effectue_id_ct ON ct_effectue(id_ct);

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

COMMIT;
