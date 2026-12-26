from flask import jsonify, request, Blueprint
from DB.vehicules_dao import vehiculeDAO
from DB.db import get_db, close_db
from DB.dates import date_vers_iso

vehicules_bp = Blueprint("vehicules", __name__)


@vehicules_bp.route("/cars", methods=["POST"])
def nouveauVehicule():
    data = request.json
    print(data)
    try:
        date_mec = date_vers_iso(data["date_mec"])
    except ValueError as error:
        return {"message": str(error)}, 400
    db = get_db()
    dao = vehiculeDAO(db)

    dao.insertVehicule(
        data["immat"],
        date_mec,
        data["id_proprio"],
        data["id_modele"],
        data["num_serie"],
        data["ptac"],
        data["ptra"],
        data["kilometrage_achat"],
        data["prix_achat"],
        data["etat"],
        data["energie"]
    )
    db.commit()
    return {"message": "Véhicule créé"}, 201

#ajoute une nouvelle marque
@vehicules_bp.route("/nouvelle/marque", methods= ["POST"])
def nouvelleMarque():
    print("route marque lancé")
    data = request.json
    db = get_db()
    dao = vehiculeDAO(db)
    dao.insertMarque(
        data["marque"]
    )
    print("marque enregistré" + data["marque"])
    db.commit()
    return {"message": "nouvelle marque enregistrée"}, 201

#ajoute une nouvelle categorie
@vehicules_bp.route("/nouvelle/categorie", methods=["POST"])
def nouvelleCategorie():
    data = request.json
    db = get_db()
    dao = vehiculeDAO(db)
    dao.insertCategorie(
        data["categorie"]
    )
    db.commit()
    return {"message": "nouvelle categorie enregistrée"}, 201

#retourne la liste des categories
@vehicules_bp.route("/liste/categorie")
def listeCategorie():
    db = get_db()
    dao = vehiculeDAO(db)
    donnees = dao.listeCategorie()
    AdresseDicts = [m.listeCategorie() for m in donnees]
    return jsonify(AdresseDicts)

#supprime une categorie
@vehicules_bp.route("/supprimer/categorie", methods=["POST"])
def supprimerCategorie():
    data = request.json
    db = get_db()
    dao = vehiculeDAO(db)
    dao.supprimerCategorie(
        data["categorie"]
    )
    db.commit()
    return {"message": "categorie supprimee"}, 201

#ajoute une nouvelle energie
@vehicules_bp.route("/nouvelle/energie", methods=["POST"])
def nouvelleEnergie():
    data = request.json
    db = get_db()
    dao = vehiculeDAO(db)
    dao.insertEnergie(
        data["nom"]
    )
    db.commit()
    return {"message": "nouvelle energie enregistrée"}, 201

#retourne la liste des energies
@vehicules_bp.route("/liste/energie")
def listeEnergie():
    db = get_db()
    dao = vehiculeDAO(db)
    donnees = dao.listeEnergie()
    energiesDicts = [m.listeEnergie() for m in donnees]
    return jsonify(energiesDicts)

#retourne la liste des marques
@vehicules_bp.route("/liste/marque")
def listeMarque():
    db = get_db()
    dao = vehiculeDAO(db)
    donnees = dao.listeMarque()
    marquesDicts = [m.listeMarque() for m in donnees]
    return jsonify(marquesDicts)

#ajoute un nouveau modele
@vehicules_bp.route("/nouveau/modele", methods=["POST"])
def nouveauModele():
    data = request.json
    db = get_db()
    dao = vehiculeDAO(db)
    dao.insertModele(
        data["modele"],
        data["marque"],
        data["categorie"],
        data["cylindree"],
        data["puissance"],
        data["nbr_place"]
    )
    db.commit()
    return {"message": "nouveau modele enregistre"}, 201

#retourne la liste des modeles
@vehicules_bp.route("/liste/modele")
def listeModele():
    db = get_db()
    dao = vehiculeDAO(db)
    donnees = dao.listeModele()
    modelesDicts = [m.listeModele() for m in donnees]
    return jsonify(modelesDicts)

#supprime un modele
@vehicules_bp.route("/supprimer/modele", methods=["POST"])
def supprimerModele():
    data = request.json
    db = get_db()
    dao = vehiculeDAO(db)
    dao.supprimerModele(
        data["id_modele"]
    )
    db.commit()
    return {"message": "modele supprime"}, 201

#retourne les infos d'un vehicule
@vehicules_bp.route("/info/vehicule/<immat>")
def infoVehicule(immat):
    db = get_db()
    dao = vehiculeDAO(db)
    donnee = dao.infoVehicule(immat)
    if donnee is None:
        return {"message": "vehicule introuvable"}, 404
    return jsonify(donnee.infoVehicule())

#insere une nouvelle intervention
@vehicules_bp.route("/nouvelle/intervention", methods=["POST"])
def nouvelleIntervention():
    data = request.json
    print("reception données nouvelle intervention")
    try:
        date_intervention = date_vers_iso(data["date"])
    except ValueError as error:
        return {"message": str(error)}, 400
    db = get_db()
    dao = vehiculeDAO(db)
    dao.insertIntervention(
        data["immat"],
        date_intervention,
        data["cout_inter"],
        data["prix_litre"],
        data["volume"],
        data["kilometrage"],
        data["id_type_inter"],
        data["observation"],
        data.get("intitule")
    )
    db.commit()
    return {"message": "nouvelle intervention enregistrée"}, 201

#insere un nouveau controle technique (resultat : ok, reporte, refuse)
@vehicules_bp.route("/nouvelle/controle-technique", methods=["POST"])
def nouveauControleTechnique():
    data = request.json
    print("reception données nouveau contrôle technique")
    try:
        date_ct = date_vers_iso(data["date_ct"])
    except ValueError as error:
        return {"message": str(error)}, 400
    db = get_db()
    dao = vehiculeDAO(db)
    dao.insertControleTechnique(
        data["immat"],
        date_ct,
        data["resultat_ct"],
        data.get("observation_ct")
    )
    return {"message": "nouveau contrôle technique enregistré"}, 201

#retourne la liste des interventions d'un vehicule
@vehicules_bp.route("/liste/intervention/<immat>")
def listeIntervention(immat):
    db = get_db()
    dao = vehiculeDAO(db)
    donnees = dao.listeIntervention(immat)
    interventionsDicts = [m.listeIntervention() for m in donnees]
    return jsonify(interventionsDicts)

#retourne la liste des vehicules
@vehicules_bp.route("/liste/vehicule")
def listeVehicule():
    db = get_db()
    dao = vehiculeDAO(db)
    donnees = dao.listeVehicule()
    vehiculesDicts = [m.listeVehicule() for m in donnees]
    return jsonify(vehiculesDicts)

#retourne le nombre de vehicules par etat (en_service, endommagé, non_roulant)
@vehicules_bp.route("/liste/etat/vehicule")
def listeEtatVehicule():
    db = get_db()
    dao = vehiculeDAO(db)
    donnees = dao.listeEtatVehicule()
    etatsDicts = [m.listeEtatVehicule() for m in donnees]
    return jsonify(etatsDicts)

#retourne la distance parcourue par l'ensemble des vehicules (total, annee en cours, mois en cours)
@vehicules_bp.route("/distance/parcourue")
def distanceParcourue():
    db = get_db()
    dao = vehiculeDAO(db)
    donnees = dao.distanceParcourue()
    return jsonify(donnees.distanceParcourue())

#retourne les distances et consommations d'un vehicule
@vehicules_bp.route("/distance/conso/<immat>")
def distanceConsoVhl(immat):
    db = get_db()
    dao = vehiculeDAO(db)
    donnee = dao.distanceConsoVhl(immat)
    if donnee is None:
        return {"message": "vehicule introuvable"}, 404
    return jsonify(donnee.distanceConsoVhl())
