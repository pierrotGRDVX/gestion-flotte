[VEHICULE]

insert_vehicule = INSERT INTO vehicule(immat, date_mec, id_proprio, id_modele, num_serie, ptac, ptra, kilometrage_achat, prix_achat, etat, energie) VALUES (?,?,?,?,?,?,?,?,?,?,?);

insert_marque = INSERT INTO marque(marque) VALUES(?);

liste_marque = SELECT * FROM marque;

supprimer_marque = DELETE FROM marque WHERE marque = ?;

insert_categorie = INSERT INTO categorie(categorie) VALUES (?);

liste_categorie = SELECT * FROM categorie;

liste_vehicule = SELECT vehicule.immat, vehicule.etat, vehicule.energie, COALESCE((SELECT intervention.kilometrage FROM intervention WHERE intervention.immat = vehicule.immat AND intervention.kilometrage IS NOT NULL ORDER BY intervention.id_inter DESC LIMIT 1), vehicule.kilometrage_achat) AS kilometrage, categorie.categorie, (SELECT controle_technique.date_ct FROM ct_effectue JOIN controle_technique ON ct_effectue.id_ct = controle_technique.id_ct WHERE ct_effectue.immat = vehicule.immat ORDER BY controle_technique.date_ct DESC LIMIT 1) AS date_ct, (SELECT controle_technique.resultat_ct FROM ct_effectue JOIN controle_technique ON ct_effectue.id_ct = controle_technique.id_ct WHERE ct_effectue.immat = vehicule.immat ORDER BY controle_technique.date_ct DESC LIMIT 1) AS resultat_ct, marque.marque, modele.modele FROM vehicule JOIN modele ON vehicule.id_modele = modele.id_modele JOIN marque ON modele.marque = marque.marque JOIN categorie ON modele.categorie = categorie.categorie;

supprimer_categorie = DELETE FROM categorie WHERE categorie = ?;

modifier_categorie = UPDATE categorie SET categorie = ? WHERE categorie = ?;

raz_categories = DELETE FROM categorie;

insert_modele = INSERT INTO modele(modele, marque, categorie, cylindree, puissance, nbr_place) VALUES (?,?,?,?,?,?);

liste_modele = SELECT id_modele, modele, marque, categorie, cylindree, puissance, nbr_place FROM modele;

supprimer_modele = DELETE FROM modele WHERE id_modele = ?;

info_vehicule = SELECT vehicule.immat, proprietaire.id_proprio, proprietaire.nom_proprio, proprietaire.prenom_proprio, vehicule.date_mec, vehicule.num_serie, vehicule.ptac, vehicule.ptra, vehicule.kilometrage_achat, vehicule.prix_achat, vehicule.etat, vehicule.energie, modele.marque, modele.modele, categorie.categorie, COALESCE((SELECT intervention.kilometrage FROM intervention WHERE intervention.immat = vehicule.immat AND intervention.kilometrage IS NOT NULL ORDER BY intervention.id_inter DESC LIMIT 1), vehicule.kilometrage_achat) AS kilometrage, (SELECT controle_technique.date_ct FROM ct_effectue JOIN controle_technique ON ct_effectue.id_ct = controle_technique.id_ct WHERE ct_effectue.immat = vehicule.immat ORDER BY controle_technique.date_ct DESC LIMIT 1) AS date_ct, (SELECT controle_technique.resultat_ct FROM ct_effectue JOIN controle_technique ON ct_effectue.id_ct = controle_technique.id_ct WHERE ct_effectue.immat = vehicule.immat ORDER BY controle_technique.date_ct DESC LIMIT 1) AS resultat_ct FROM vehicule JOIN modele ON vehicule.id_modele = modele.id_modele JOIN categorie ON categorie.categorie = modele.categorie LEFT JOIN proprietaire ON proprietaire.id_proprio = vehicule.id_proprio WHERE vehicule.immat = ?;

insert_intervention = INSERT INTO intervention(immat, date, cout_inter, prix_litre, volume, kilometrage, id_type_inter, observation, intitule) VALUES (?,?,?,?,?,?,?,?,?);

insert_controle_technique = INSERT INTO controle_technique(date_ct, resultat_ct, observation_ct) VALUES (?,?,?);

insert_ct_effectue = INSERT INTO ct_effectue(immat, id_ct) VALUES (?,?);

liste_intervention = SELECT intervention.id_inter, intervention.immat, intervention.date, intervention.cout_inter, intervention.prix_litre, intervention.volume, intervention.kilometrage, intervention.id_type_inter, type_intervention.nom_intervention, intervention.observation, intervention.intitule FROM intervention LEFT JOIN type_intervention ON intervention.id_type_inter = type_intervention.id_type_inter WHERE intervention.immat = ? ORDER BY intervention.date DESC;

distance_conso_vhl = WITH
    parametres AS (
        SELECT
            date('now') AS date_jour,
            date('now', 'start of year') AS debut_annee,
            date('now', 'start of month') AS debut_mois,
            date('now', '-' || ((CAST(strftime('%w', 'now') AS INTEGER) + 6) % 7) || ' days') AS debut_semaine
    ),
    vehicule_source AS (
        SELECT
            v.immat,
            v.energie,
            CASE
                WHEN REPLACE(REPLACE(lower(REPLACE(v.energie, 'É', 'E')), 'é', 'e'), 'è', 'e') LIKE '%electri%'
                THEN 1 ELSE 0
            END AS est_electrique,
            COALESCE(v.kilometrage_achat, 0) AS km_achat,
            COALESCE(
                v.date_mec,
                (SELECT MIN(i.date) FROM intervention i WHERE i.immat = v.immat AND i.date IS NOT NULL)
            ) AS date_reference
        FROM vehicule v
        WHERE v.immat = ?
    ),
    interventions_source AS (
        SELECT i.id_inter, i.date, i.kilometrage, i.volume, i.id_type_inter
        FROM intervention i
        JOIN vehicule_source v ON v.immat = i.immat
        CROSS JOIN parametres p
        WHERE i.date IS NOT NULL AND i.date <= p.date_jour
    ),
    pleins AS (
        SELECT i.date, i.volume
        FROM interventions_source i
        JOIN type_intervention t ON t.id_type_inter = i.id_type_inter
        WHERE i.volume IS NOT NULL AND lower(t.nom_intervention) = 'plein'
    ),
    bornes AS (
        SELECT
            v.immat,
            v.energie,
            v.est_electrique,
            v.km_achat,
            v.date_reference,
            p.date_jour,
            p.debut_annee,
            p.debut_mois,
            p.debut_semaine,
            COALESCE((
                SELECT i.kilometrage FROM interventions_source i
                WHERE i.kilometrage IS NOT NULL
                ORDER BY i.date DESC, i.id_inter DESC LIMIT 1
            ), v.km_achat) AS km_actuel,
            COALESCE((
                SELECT i.kilometrage FROM interventions_source i
                WHERE i.kilometrage IS NOT NULL AND i.date < p.debut_annee
                ORDER BY i.date DESC, i.id_inter DESC LIMIT 1
            ), v.km_achat) AS km_debut_annee,
            (
                SELECT i.kilometrage FROM interventions_source i
                WHERE i.kilometrage IS NOT NULL AND i.date >= p.debut_annee
                ORDER BY i.date DESC, i.id_inter DESC LIMIT 1
            ) AS km_fin_annee,
            COALESCE((
                SELECT i.kilometrage FROM interventions_source i
                WHERE i.kilometrage IS NOT NULL AND i.date < p.debut_mois
                ORDER BY i.date DESC, i.id_inter DESC LIMIT 1
            ), v.km_achat) AS km_debut_mois,
            (
                SELECT i.kilometrage FROM interventions_source i
                WHERE i.kilometrage IS NOT NULL AND i.date >= p.debut_mois
                ORDER BY i.date DESC, i.id_inter DESC LIMIT 1
            ) AS km_fin_mois,
            COALESCE((
                SELECT i.kilometrage FROM interventions_source i
                WHERE i.kilometrage IS NOT NULL AND i.date < p.debut_semaine
                ORDER BY i.date DESC, i.id_inter DESC LIMIT 1
            ), v.km_achat) AS km_debut_semaine,
            (
                SELECT i.kilometrage FROM interventions_source i
                WHERE i.kilometrage IS NOT NULL AND i.date >= p.debut_semaine
                ORDER BY i.date DESC, i.id_inter DESC LIMIT 1
            ) AS km_fin_semaine
        FROM vehicule_source v
        CROSS JOIN parametres p
    ),
    distances AS (
        SELECT
            b.*,
            MAX(0, km_actuel - km_achat) AS distance_totale,
            MAX(0, COALESCE(km_fin_annee, km_debut_annee) - km_debut_annee) AS distance_annee,
            MAX(0, COALESCE(km_fin_mois, km_debut_mois) - km_debut_mois) AS distance_mois,
            MAX(0, COALESCE(km_fin_semaine, km_debut_semaine) - km_debut_semaine) AS distance_semaine
        FROM bornes b
    ),
    totaux AS (
        SELECT
            d.*,
            COALESCE((SELECT SUM(p.volume) FROM pleins p), 0) AS energie_totale,
            COALESCE((SELECT SUM(p.volume) FROM pleins p WHERE p.date >= d.debut_annee), 0) AS energie_annee,
            COALESCE((SELECT SUM(p.volume) FROM pleins p WHERE p.date >= d.debut_mois), 0) AS energie_mois,
            COALESCE((SELECT SUM(p.volume) FROM pleins p WHERE p.date >= d.debut_semaine), 0) AS energie_semaine
        FROM distances d
    ),
    calculs AS (
        SELECT
            t.*,
            CASE WHEN distance_totale > 0 AND energie_totale > 0 THEN 100.0 * energie_totale / distance_totale END AS consommation_totale,
            CASE WHEN distance_annee > 0 AND energie_annee > 0 THEN 100.0 * energie_annee / distance_annee END AS consommation_annee,
            CASE WHEN distance_mois > 0 AND energie_mois > 0 THEN 100.0 * energie_mois / distance_mois END AS consommation_mois,
            CASE WHEN distance_semaine > 0 AND energie_semaine > 0 THEN 100.0 * energie_semaine / distance_semaine END AS consommation_semaine,
            CASE
                WHEN date_reference IS NOT NULL AND julianday(date_jour) > julianday(date_reference)
                THEN distance_totale * 30.4375 / (julianday(date_jour) - julianday(date_reference))
            END AS distance_moyenne_achat,
            CASE
                WHEN date_reference IS NOT NULL AND julianday(date_jour) > julianday(date_reference)
                THEN energie_totale * 30.4375 / (julianday(date_jour) - julianday(date_reference))
            END AS energie_moyenne_achat
        FROM totaux t
    )
    SELECT
        immat,
        energie,
        CASE WHEN est_electrique = 1 THEN 'kWh' ELSE 'L' END AS unite_energie,
        CASE WHEN est_electrique = 1 THEN 'kWh/100 km' ELSE 'L/100 km' END AS unite_consommation,
        ROUND(distance_semaine, 2) AS distance_semaine,
        ROUND(energie_semaine, 2) AS energie_semaine,
        ROUND(consommation_semaine, 2) AS consommation_semaine,
        ROUND(distance_mois, 2) AS distance_mois,
        ROUND(energie_mois, 2) AS energie_mois,
        ROUND(consommation_mois, 2) AS consommation_mois,
        ROUND(distance_annee, 2) AS distance_annee,
        ROUND(energie_annee, 2) AS energie_annee,
        ROUND(consommation_annee, 2) AS consommation_annee,
        ROUND(distance_totale, 2) AS distance_totale,
        ROUND(energie_totale, 2) AS energie_totale,
        ROUND(consommation_totale, 2) AS consommation_totale,
        ROUND(distance_moyenne_achat, 2) AS distance_moyenne_achat,
        ROUND(energie_moyenne_achat, 2) AS energie_moyenne_achat,
        ROUND(consommation_totale, 2) AS consommation_moyenne_achat,
        ROUND(energie_totale, 2) AS litres_total,
        ROUND(energie_annee, 2) AS litres_annee,
        ROUND(energie_mois, 2) AS litres_mois,
        ROUND(energie_semaine, 2) AS litres_semaine,
        ROUND(distance_moyenne_achat * 12, 2) AS distance_moyenne_annee,
        ROUND(distance_moyenne_achat, 2) AS distance_moyenne_mois
    FROM calculs;

nbr_etat_vehicule = SELECT etat, COUNT(*) AS nbr FROM vehicule GROUP BY etat;

distance_parcourue = SELECT COALESCE((SELECT MAX(kilometrage) FROM intervention WHERE kilometrage IS NOT NULL), 0) - (SELECT COALESCE(MIN(kilometrage), 0) FROM intervention WHERE kilometrage IS NOT NULL) AS distance_totale, COALESCE((SELECT MAX(kilometrage) FROM intervention WHERE kilometrage IS NOT NULL AND strftime('%Y', date) = strftime('%Y', 'now')), 0) - (SELECT COALESCE(MIN(kilometrage), 0) FROM intervention WHERE kilometrage IS NOT NULL AND strftime('%Y', date) = strftime('%Y', 'now')) AS distance_annee, COALESCE((SELECT MAX(kilometrage) FROM intervention WHERE kilometrage IS NOT NULL AND strftime('%Y-%m', date) = strftime('%Y-%m', 'now')), 0) - (SELECT COALESCE(MIN(kilometrage), 0) FROM intervention WHERE kilometrage IS NOT NULL AND strftime('%Y-%m', date) = strftime('%Y-%m', 'now')) AS distance_mois;

insert_energie = INSERT INTO energie(nom) VALUES (?);

liste_energie = SELECT * FROM energie;

[PROPRIO]

insert_ville = INSERT INTO ville(nom_ville, code_postal) VALUES (?,?);

liste_ville = SELECT * FROM ville;

nbr_ville = SELECT COUNT(*) FROM ville;

supprimer_ville = DELETE FROM ville WHERE id_ville = ?;

insert_adresse = INSERT INTO adresse(id_ville, num_rue, rue,complement) VALUES (?,?,?,?);

liste_adresse = SELECT ville.nom_ville, ville.code_postal, adresse.id_adresse, adresse.num_rue, adresse.rue, adresse.complement FROM adresse JOIN ville ON ville.id_ville = adresse.id_ville;

supprimer_adresse = DELETE FROM adresse WHERE id_adresse = ?;

insert_pax = INSERT INTO proprietaire(nom_proprio, prenom_proprio, date_naissance, lieu_naissance, sexe, email_proprio, telephone_proprio, id_adresse_proprio, num_permis) VALUES (?,?,?,?,?,?,?,?,?);

liste_pax = SELECT proprietaire.id_proprio, proprietaire.nom_proprio, proprietaire.prenom_proprio, proprietaire.telephone_proprio, proprietaire.email_proprio FROM proprietaire ORDER BY proprietaire.nom_proprio, proprietaire.prenom_proprio;

supprimer_pax = DELETE FROM proprietaire WHERE id_proprio = ?;

insert_permis = INSERT INTO permis(num_permis) VALUES (?);

insert_categorie_permis = INSERT INTO categorie_detenues(num_permis, categorie) VALUES (?,?);

info_pax = SELECT proprietaire.id_proprio, proprietaire.nom_proprio, proprietaire.prenom_proprio, proprietaire.date_naissance, proprietaire.lieu_naissance, proprietaire.sexe, proprietaire.email_proprio, proprietaire.telephone_proprio, proprietaire.num_permis, adresse.num_rue, adresse.rue, adresse.complement, ville.nom_ville, ville.code_postal FROM proprietaire LEFT JOIN adresse ON proprietaire.id_adresse_proprio = adresse.id_adresse LEFT JOIN ville ON adresse.id_ville = ville.id_ville WHERE proprietaire.id_proprio = ?;

liste_categorie_pax = SELECT categorie FROM categorie_detenues WHERE num_permis = ? ORDER BY categorie;
