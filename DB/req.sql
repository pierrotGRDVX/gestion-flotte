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

distance_conso_vhl = SELECT immat, km_actuel - km_achat AS distance_totale, litres_total, km_actuel - km_debut_annee AS distance_annee, litres_annee, km_actuel - km_debut_mois AS distance_mois, litres_mois, CASE WHEN date_ref IS NOT NULL AND julianday('now') > julianday(date_ref) THEN (km_actuel - km_achat) * 365.25 / (julianday('now') - julianday(date_ref)) ELSE NULL END AS distance_moyenne_annee, CASE WHEN date_ref IS NOT NULL AND julianday('now') > julianday(date_ref) THEN (km_actuel - km_achat) * 30.4375 / (julianday('now') - julianday(date_ref)) ELSE NULL END AS distance_moyenne_mois FROM (SELECT vehicule.immat AS immat, vehicule.kilometrage_achat AS km_achat, COALESCE(vehicule.date_mec, (SELECT MIN(i0.date) FROM intervention i0 WHERE i0.immat = vehicule.immat)) AS date_ref, COALESCE((SELECT i.kilometrage FROM intervention i WHERE i.immat = vehicule.immat AND i.kilometrage IS NOT NULL AND i.date IS NOT NULL ORDER BY i.date DESC, i.id_inter DESC LIMIT 1), vehicule.kilometrage_achat) AS km_actuel, COALESCE((SELECT i.kilometrage FROM intervention i WHERE i.immat = vehicule.immat AND i.kilometrage IS NOT NULL AND i.date IS NOT NULL AND i.date < strftime('%Y-01-01', 'now') ORDER BY i.date DESC, i.id_inter DESC LIMIT 1), vehicule.kilometrage_achat) AS km_debut_annee, COALESCE((SELECT i.kilometrage FROM intervention i WHERE i.immat = vehicule.immat AND i.kilometrage IS NOT NULL AND i.date IS NOT NULL AND i.date < strftime('%Y-%m-01', 'now') ORDER BY i.date DESC, i.id_inter DESC LIMIT 1), vehicule.kilometrage_achat) AS km_debut_mois, (SELECT COALESCE(SUM(i.volume), 0) FROM intervention i WHERE i.immat = vehicule.immat AND i.volume IS NOT NULL) AS litres_total, (SELECT COALESCE(SUM(i.volume), 0) FROM intervention i WHERE i.immat = vehicule.immat AND i.volume IS NOT NULL AND i.date >= strftime('%Y-01-01', 'now')) AS litres_annee, (SELECT COALESCE(SUM(i.volume), 0) FROM intervention i WHERE i.immat = vehicule.immat AND i.volume IS NOT NULL AND i.date >= strftime('%Y-%m-01', 'now')) AS litres_mois FROM vehicule WHERE vehicule.immat = ?);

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
