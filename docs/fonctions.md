# Fonctions du projet gestion de flotte

*Inventaire généré depuis le code (serveurFlask.py, routes/, DB/).*

**Conventions de nommage :** `insertX` \= écriture en BDD · `listeX` \= lecture BDD · `nouveau/nouvelle` \= création via POST · `raz` \= remise à zéro.

---

## 1\. Fonctions Véhicules

*fichier routes : routes/vehicules\_routes.py · classe DAO : vehiculeDAO (DB/vehicules\_dao.py)*

| Description | Fonction Flask | HTTP | Path | Entrée | Sortie | Fonction DAO |
| :---- | :---- | :---- | :---- | :---- | :---- | :---- |
| Ajouter un nouveau véhicule | nouveauVehicule(immat, date\_mec, id\_proprio, id\_modele, num\_serie, ptac, ptra, kilometrage\_achat, prix\_achat, etat, energie) | POST | /cars | .json | success | insertVehicule(...) mêmes paramètres |
| Obtenir la liste des véhicules | `listeVehicule()` | GET | `/liste/vehicule` | — | .json (immat, etat, energie, kilometrage, categorie, date\_ct, resultat\_ct, marque, modele). `kilometrage` = kilométrage de la dernière intervention du véhicule ayant un kilométrage, sinon `kilometrage_achat` | `listeVehicule()` → DTO |
| Ajouter une nouvelle marque | nouvelleMarque(marque) | POST | /nouvelle/marque | .json | success | insertMarque(marque) |
| Ajouter une nouvelle catégorie | nouvelleCategorie(categorie) | POST | /nouvelle/categorie | .json | success | insertCategorie(categorie) |
| Obtenir la liste des catégories | listeCategorie() | GET | /liste/categorie | — | .json | listeCategorie() → DTO listeCategorie() |
| Supprimer une catégorie | `supprimerCategorie(categorie)` | POST | `/supprimer/categorie` | .json | success | `supprimerCategorie(categorie)` |
| Obtenir la liste des marques | ⚠️ aucune route | — | — | — | .json | listeMarque() |
| Ajouter un nouveau modèle | `nouveauModele(modele, marque, categorie, cylindree, puissance, nbr_place)` | POST | `/nouveau/modele` | .json | success | `insertModele(...)` |
| Obtenir la liste des modèles | `listeModele()` | GET | `/liste/modele` | — | .json | `listeModele()` → DTO |
| Supprimer un modèle | `supprimerModele(id_modele)` | POST | `/supprimer/modele` | .json | success | `supprimerModele(id_modele)` |
| Obtenir les infos d'un véhicule | `infoVehicule(immat)` | GET | `/info/vehicule/<immat>` | — | .json (immat, date_mec, num_serie, ptac, ptra, kilometrage_achat, kilometrage, prix_achat, etat, energie, marque, modele, categorie, date_ct, resultat_ct). `kilometrage` = kilométrage de la dernière intervention du véhicule ayant un kilométrage, sinon `kilometrage_achat` ; `date_ct`/`resultat_ct` = dernier contrôle technique enregistré | `infoVehicule(immat)` → DTO |
| Ajouter une nouvelle intervention | nouvelleIntervention( immat, date,  cout\_inter, prix\_litre, volume, kilometrage, id\_type\_inter, observation, intitule) | POST | /nouvelle/intervention | .json (intitule facultatif, renseigné pour Nettoyage/Réparation/Parking) | success | insertIntervention(immat, date,  cout\_inter, prix\_litre, volume, kilometrage, id\_type\_inter, observation, intitule) |
| Obtenir la liste des interventions d'un véhicule | `listeIntervention(immat)` | GET | `/liste/intervention/<immat>` | — | .json (id_inter, immat, date, cout_inter, prix_litre, volume, kilometrage, id_type_inter, nom_intervention, observation, intitule), trié par date décroissante | `listeIntervention(immat)` → DTO |
| Ajouter un nouveau contrôle technique (résultat : ok / reporte / refuse) — appelé par la fonction JS dédiée `enregistrerControleTechnique()` (immat, date, résultat, observation), pas par `/nouvelle/intervention` | `nouveauControleTechnique(immat, date_ct, resultat_ct, observation_ct)` | POST | `/nouvelle/controle-technique` | .json (immat, date_ct, resultat_ct, observation_ct) | success | `insertControleTechnique(immat, date_ct, resultat_ct, observation_ct)` → insère dans `controle_technique` puis lien `ct_effectue` |
| Compter les véhicules par état (en_service / endommagé / non_roulant) | `listeEtatVehicule()` | GET | `/liste/etat/vehicule` | — | .json (etat, nbr\_etat) | `listeEtatVehicule()` → DTO |
| Distance parcourue par l'ensemble des véhicules (total, année en cours, mois en cours), calculée depuis les kilométrages des interventions | `distanceParcourue()` | GET | `/distance/parcourue` | — | .json (distance_totale, distance_annee, distance_mois) = MAX(kilometrage) − MIN(kilometrage) des interventions, filtrées ou non sur l'année/mois en cours | `distanceParcourue()` → DTO distanceParcourue() (requête distance_parcourue de req.sql) |
| Distances et consommations d'un véhicule (semaine/mois/année en cours, total et moyenne mensuelle depuis l'achat) | `distanceConsoVhl(immat)` | GET | `/distance/conso/<immat>` | — | .json (immat, energie, unite_energie, unite_consommation, distance_/energie_/consommation_ pour semaine, mois, annee et totale, distance_moyenne_achat, energie_moyenne_achat, consommation_moyenne_achat ; anciens champs litres_* conservés) | `distanceConsoVhl(immat)` → DTO distanceConsoVhl() (requête unique distance_conso_vhl de req.sql) |
| Ajouter une nouvelle énergie | nouvelleEnergie(nom) | POST | /nouvelle/energie | .json | success | insertEnergie(nom) |
| Obtenir la liste des énergies | `listeEnergie()` | GET | `/liste/energie` | — | .json (nom) | `listeEnergie()` → DTO listeEnergie() |
|  |  |  |  |  |  |  |

Pour `distanceConsoVhl`, la distance d'une période est la différence entre le dernier kilométrage enregistré dans la période et le dernier kilométrage antérieur (ou le kilométrage d'achat). L'énergie est la somme des volumes des interventions de type `plein` ; elle est exprimée en kWh pour un véhicule électrique et en L sinon. La consommation aux 100 km reste vide si la distance ou l'énergie enregistrée est insuffisante. La moyenne mensuelle utilise `date_mec`, ou à défaut la première intervention, car le schéma ne contient pas encore de date d'achat distincte.

&nbsp;

## 2\. Fonctions Propriétaires

*fichier routes : routes/proprio\_routes.py · classe DAO : proprioDAO (DB/proprio\_dao.py)*

Pour une base existante, exécuter une fois `DB/migration_personnel.sql` dans DB Browser afin d'ajouter `lieu_naissance` et `telephone_proprio`.

| Description | Fonction Flask | HTTP | Path | Entrée | Sortie | Fonction DAO |
| :---- | :---- | :---- | :---- | :---- | :---- | :---- |
| Insérer une nouvelle ville | nouvelleVille(nom\_ville, code\_postal) | POST | /nouvelle/ville | .json | success | insertVille(nom\_ville, code\_postal) |
| Obtenir le nombre de villes | returnNbrVille() | GET | /nbr/ville | — | .json (nbr\_ville) | returnNbrVille() |
| Obtenir la liste des villes | listeVille() | GET | /liste/ville | — | .json | listeVille() → DTO listeVille() |
| Supprimer une ville | `supprimerVille(id_ville)` | POST | `/supprimer/ville` | .json | success | `supprimerVille(id_ville)` |
| Insérer une nouvelle adresse | nouvelleAdresse(id\_ville, num\_rue, rue, complement) | POST | /nouvelle/adresse | .json | success | insertAdresse(...) mêmes paramètres |
| Obtenir la liste des adresses | listeAdresse() | GET | /liste/adresse | — | .json | listeAdresse() → DTO listeAdresse() |
| Supprimer une adresse | `supprimerAdresse(id_adresse)` | POST | `/supprimer/adresse` | .json | success | `supprimerAdresse(id_adresse)` |
| Insérer un nouveau propriétaire | nouveauProprietaire(nom\_proprio, prenom\_proprio, date\_naissance, lieu\_naissance, sexe, email\_proprio, telephone\_proprio, id\_adresse\_proprio, num\_permis) | POST | /nouveau/proprio | .json | success + id\_proprio | insert\_pax(...) mêmes paramètres |
| Obtenir la liste des propriétaires | listeProprio() | GET | /liste/proprietaire | — | .json (id\_proprio, nom\_proprio, prenom\_proprio, telephone\_proprio, email\_proprio) | listeProprio() → DTO listeProprio() |
| Obtenir les infos et documents d'un propriétaire | infoProprio(id\_proprio) | GET | /info/proprio/&lt;id\_proprio&gt; | — | .json (identité, contact, adresse, permis, catégories, documents) | infoProprio(id\_proprio) → DTO infoProprio() |
| Supprimer un propriétaire | `supprimerProprietaire(id_proprio)` | POST | `/supprimer/proprio` | .json | success | `supprimerProprietaire(id_proprio)` |
| Insérer un nouveau permis \+ catégories | nouveauPermis(num\_permis, liste\_categorie) | POST | /nouveau/permis | .json | success | insert\_permis(num\_permis, liste\_categorie) |
| Ajouter une catégorie à un permis | nouvelleCategoriePermis(num\_permis, liste\_categorie) | POST | /nouvelle/categoriepermis | .json | success | insert\_categorie\_permis(num\_permis, liste\_categorie) |
| Déposer la CNI, le permis ou la photo | deposerDocumentsProprio(id\_proprio) | POST | /documents/proprio/&lt;id\_proprio&gt; | multipart (fichier\_cni, fichier\_permis, fichier\_photo) | success + documents | fichiers dans documents/NOM\_Prenom/ |
| Télécharger un document | telechargerDocumentProprio(id\_proprio, type\_document) | GET | /documents/proprio/&lt;id\_proprio&gt;/&lt;type\_document&gt; | — | fichier | fichiers dans documents/NOM\_Prenom/ |

&nbsp;

## 3\. Gestion de la base de données

*fichier routes : routes/parametres\_routes.py · classe DAO : baseDeDonneesDAO (DB/bdd\_dao.py)*

Pour initialiser une base avec DB Browser, exécuter les scripts dans cet ordre :

1. `DB/création base de données.sql` supprime et recrée les 15 tables, puis insère les catégories, énergies, résultats de contrôle technique et types d'intervention.
2. `DB/DonneesBaseBDD.sql` supprime les données existantes, puis génère 10 propriétaires, 10 véhicules, 20 contrôles techniques et 120 interventions aléatoires et cohérents.

**Attention : ces deux scripts sont destructifs.** Sauvegarder `DB/vehicules.db` avant de les exécuter sur une base contenant des données à conserver. Les dates sont stockées au format SQLite `AAAA-MM-JJ` et converties au format `JJ/MM/AAAA` dans les pages et les réponses JSON.

| Description | Fonction Flask | HTTP | Path | Entrée | Sortie | Fonction DAO |
| :---- | :---- | :---- | :---- | :---- | :---- | :---- |
| Remise à zéro de la BDD | razBDD() ⚠️ la fonction s'appelle encore listeVille dans le code | GET | /razBDD | — | success / error | razBDD() |
| Injecter des données aléatoires (essai de la plateforme) | injecterDonneesFactices() | POST | /api/parametres/injecterDonneesFactices | — | success / error | injecterDonneesFactices() → lit et exécute DB/DonneesBaseBDD.sql, qui remplace lui-même les données existantes |
| Lister les tables de la BDD | listeTables() | GET | /api/parametres/listeTables | — | .json (liste des noms de tables) | listerTables() |
| Extraire une table au format CSV | exportCSV(table) | GET | /api/parametres/exportCSV/<table> | — | fichier .csv (téléchargement, en-tête des colonnes via cur.description) | extraireCSV(nomTable) |
| Importer des données depuis un CSV | importCSV(table) | POST | /api/parametres/importCSV/<table> | fichier .csv (multipart/form-data) | success / error | injecterCSV(nomTable, contenuCSV) → INSERT paramétrés ligne par ligne dans une transaction (commit final ou rollback). ⚠️ valider le nom de table contre la liste blanche renvoyée par listerTables() |

&nbsp;

## 4\. Partie configuration \(page Paramètres\)

*Les catégories du code de la route \(AM, A1, A2, A, B, BE, C1, C, CE, D1, D, DE…\) sont déjà gérées par les routes de la section 1 \(nouvelleCategorie, listeCategorie, supprimerCategorie\), réutilisées par la page Paramètres\. La page www/templates/Parametres.html expose les 3 sections : base de données, personnalisation \(à venir\), configuration.*

| Description | Fonction Flask | HTTP | Path | Entrée | Sortie | Fonction DAO |
| :---- | :---- | :---- | :---- | :---- | :---- | :---- |
| Modifier une catégorie | `modifierCategorie(categorie)` | PUT | `/api/parametres/categories/<categorie>` | .json (nouvelleCategorie) | success | `modifierCategorie(ancienneCategorie, nouvelleCategorie)` (vehicules\_dao.py, requête modifier\_categorie de req.sql) |
| Remplacer l'ensemble des catégories (jeux prédéfinis : code de la route / simplifiées Moto, VL, PL, TC / saisie manuelle) | `razCategories()` | POST | `/api/parametres/razCategories` | .json (categories) | success / error | `razCategories(nouvellesCategories)` (vehicules\_dao.py, requête raz\_categories de req.sql) |

&nbsp;

## 5\. Pages HTML

*fichier routes : routes/gestion\_routes.py*

| Description | Fonction Flask | HTTP | Path | Template HTML |
| :---- | :---- | :---- | :---- | :---- |
| Page d'accueil | index() | GET | / | Accueil.html |
| Gestion des véhicules | Gestion\_Vhl() | GET | /pageGestionVhl | Gestion\_Vhl.html |
| Nouvelle intervention | Ajout\_Inter() | GET | /pageAjoutInter | Nvle\_Inter.html (reçoit la liste des véhicules) |
| Ajouter un personnel | Ajout\_Pax() | GET | /pageAjoutPax | Ajouter\_Pax.html |
| Gestion du personnel | Gestion\_Pax() | GET | /pageGestionPax | Gestion\_Pax.html |
| Ajouter un véhicule | Ajout\_Vhl() | GET | /pageAjoutVhl | Ajouter\_Vhl.html |
| Infos d'un véhicule | pageInfoVhl(valeur) | GET | /pageInfoVhl | Infos\_Vhl.html |
| Infos d'un personnel | pageInfoPax(valeur) | GET | /pageInfoPax | Infos\_Pax.html |
| Paramètres | pageParametres() | GET | /pageParametres | Parametres.html |

&nbsp;

---

## ⚠️ Bugs et écarts détectés dans le code

1. **POST /cars** appelle `VehiculeDAO` (avec majuscule) alors que la classe s'appelle `vehiculeDAO` → erreur à l'exécution.  
2. **routes/routes\_bdd.py** : fichier inutilisé, importe des modules qui n'existent pas → à supprimer.  
3. **/razBDD** : la fonction route s'appelle `listeVille` (copier-coller) → à renommer.  
4. **listeMarque()** : existe dans le DAO mais aucune route ne l'expose.

---

## 📋 Gabarit pour ajouter une fonction

Copier la ligne ci-dessous et remplir chaque colonne :

| Description | fonctionFlask(paramètres) | METHODE | /chemin/de/la/route | .json ou vide | success / .json / integer | fonctionDAO(paramètres) |
| :---- | :---- | :---- | :---- | :---- | :---- | :---- |
| (ce que fait la fonction) | (nom et paramètres) | GET/POST | (chemin) | (entrée) | (sortie) | (nom et paramètres) |

&nbsp;