from pathlib import Path
import re
import unicodedata

from flask import jsonify, request, Blueprint, current_app, send_from_directory, url_for
from DB.proprio_dao import proprioDAO
from DB.db import get_db, close_db
from DB.dates import date_vers_iso

proprio_bp = Blueprint("proprio", __name__)

types_documents = {
    "cni": ("fichier_cni", {"pdf", "png", "jpg", "jpeg"}),
    "permis": ("fichier_permis", {"pdf", "png", "jpg", "jpeg"}),
    "photo": ("fichier_photo", {"png", "jpg", "jpeg"})
}
taille_max_documents = 10 * 1024 * 1024


def normaliser_nom(valeur):
    texte = unicodedata.normalize("NFKD", valeur or "")
    texte = "".join(caractere for caractere in texte if not unicodedata.combining(caractere))
    texte = re.sub(r"[^A-Za-z0-9]+", "_", texte).strip("_")
    return texte or "SANS_NOM"


def dossier_documents(proprietaire):
    nom = normaliser_nom(proprietaire.nom_proprio).upper()
    prenom = "_".join(partie.capitalize() for partie in normaliser_nom(proprietaire.prenom_proprio).split("_"))
    nom_dossier = f"{nom}_{prenom}"
    racine = Path(current_app.config.get("DOCUMENTS_DIR", Path(current_app.root_path) / "documents"))
    noms_fichiers = {
        "cni": f"CNI_{nom_dossier}",
        "permis": f"PERMIS_{nom_dossier}",
        "photo": nom_dossier
    }
    return racine / nom_dossier, noms_fichiers


def liste_documents(proprietaire):
    dossier, noms_fichiers = dossier_documents(proprietaire)
    documents = []
    if not dossier.is_dir():
        return documents
    for type_document, (_, extensions) in types_documents.items():
        chemins = [dossier / f"{noms_fichiers[type_document]}.{extension}" for extension in sorted(extensions)]
        chemins = [chemin for chemin in chemins if chemin.is_file()]
        if not chemins:
            continue
        chemin = max(chemins, key=lambda element: element.stat().st_mtime)
        documents.append({
            "type_document": type_document,
            "nom_fichier": chemin.name,
            "url": url_for("proprio.telechargerDocumentProprio", id_proprio=proprietaire.id_proprio, type_document=type_document)
        })
    return documents


#ajoute une nouvelle ville
@proprio_bp.route("/nouvelle/ville", methods=["POST"])
def nouvelleVille():
    data = request.json
    print("reception données nouvelle ville")
    db = get_db()
    dao = proprioDAO(db)
    dao.insertVille(
        data["nom_ville"],
        data["code_postal"]
    )
    db.commit()
    return {"message": "nouvelle ville enregistrée"}, 201

#retourne la liste des villes
@proprio_bp.route("/liste/ville")
def listeVille():
    db = get_db()
    dao = proprioDAO(db)
    donnees = dao.listeVille()
    villesDicts = [m.listeVille() for m in donnees]
    return jsonify(villesDicts)

#supprime une ville
@proprio_bp.route("/supprimer/ville", methods=["POST"])
def supprimerVille():
    data = request.json
    db = get_db()
    dao = proprioDAO(db)
    dao.supprimerVille(
        data["id_ville"]
    )
    db.commit()
    return {"message": "ville supprimee"}, 201

#retourne le nombre de villes
@proprio_bp.route("/nbr/ville")
def returnNbrVille():
    db = get_db()
    dao = proprioDAO(db)
    nbr = dao.returnNbrVille()
    return jsonify({"nbr_ville": nbr})

#ajoute une nouvelle adresse
@proprio_bp.route("/nouvelle/adresse", methods=["POST"])
def nouvelleAdresse():
    data = request.json
    print("reception données nouvelle adresse")
    db = get_db()
    dao = proprioDAO(db)
    dao.insertAdresse(
        data["id_ville"],
        data["num_rue"],
        data["rue"],
        data["complement"]
    )
    db.commit()
    return {"message": "nouvelle ville enregistrée"}, 201

#supprime une adresse
@proprio_bp.route("/supprimer/adresse", methods=["POST"])
def supprimerAdresse():
    data = request.json
    db = get_db()
    dao = proprioDAO(db)
    dao.supprimerAdresse(
        data["id_adresse"]
    )
    db.commit()
    return {"message": "adresse supprimee"}, 201

#retourne la liste des adresses
@proprio_bp.route("/liste/adresse")
def listeAdresse():
    db = get_db()
    dao = proprioDAO(db)
    donnees = dao.listeAdresse()
    adresseDicts = [m.listeAdresse() for m in donnees]
    return jsonify(adresseDicts)

#insere une nouvelle personne
@proprio_bp.route("/nouveau/proprio", methods=["POST"])
def nouveauPropriétaire():
    data =request.json
    print("reception d'une nouvelle personne")
    try:
        date_naissance = date_vers_iso(data["date_naissance"])
    except ValueError as error:
        return {"message": str(error)}, 400
    db = get_db()
    dao = proprioDAO(db)
    id_proprio = dao.insert_pax(
        data["nom_proprio"],
        data["prenom_proprio"],
        date_naissance,
        data["lieu_naissance"],
        data["sexe"],
        data["email_proprio"],
        data["telephone_proprio"],
        data["id_adresse_proprio"],
        data.get("num_permis"))
    db.commit()
    return {"message": "nouveau propriétaire enregistré", "id_proprio": id_proprio}, 201

#supprime un proprietaire
@proprio_bp.route("/supprimer/proprio", methods=["POST"])
def supprimerProprietaire():
    data = request.json
    db = get_db()
    dao = proprioDAO(db)
    dao.supprimerProprietaire(
        data["id_proprio"]
    )
    db.commit()
    return {"message": "proprietaire supprime"}, 201

#retourne la lite des personnes enregistrées
@proprio_bp.route("/liste/proprietaire")
def listeProprio():
    db = get_db()
    dao = proprioDAO(db)
    donnees = dao.listeProprio()
    proprioDicts = [m.listeProprio() for m in donnees]
    return jsonify(proprioDicts)

#retourne les infos d'un personnel
@proprio_bp.route("/info/proprio/<int:id_proprio>")
def infoProprio(id_proprio):
    db = get_db()
    dao = proprioDAO(db)
    donnee = dao.infoProprio(id_proprio)
    if donnee is None:
        return {"message": "personnel introuvable"}, 404
    informations = donnee.infoProprio()
    informations["documents"] = liste_documents(donnee)
    return jsonify(informations)

#insere un nouveau permis
@proprio_bp.route("/nouveau/permis", methods=["POST"])
def nouveauPermis():
    data = request.json
    print("reception d'un nouveau permis")
    db = get_db()
    dao = proprioDAO(db)
    dao.insert_permis(
        data["num_permis"],
        data["liste_categorie"])
    db.commit()
    return {"message": "nouveau permis enregistré"}

#insere une nouvelle categorie a un permis
@proprio_bp.route("/nouvelle/categoriepermis", methods=["POST"])
def nouvelleCategoriePermis():
    data = request.json
    print("reception nouvelle categorie d'un permis")
    db = get_db()
    dao = proprioDAO(db)
    dao.insert_categorie_permis(
        data["num_permis"],
        data["liste_categorie"])
    db.commit()
    return {"message":"nouvelles categories du permis ajoutées"}


@proprio_bp.route("/documents/proprio/<int:id_proprio>", methods=["POST"])
def deposerDocumentsProprio(id_proprio):
    if request.content_length and request.content_length > taille_max_documents:
        return {"message": "les documents ne doivent pas dépasser 10 Mo au total"}, 413
    db = get_db()
    dao = proprioDAO(db)
    proprietaire = dao.infoProprio(id_proprio)
    if proprietaire is None:
        return {"message": "personnel introuvable"}, 404

    dossier, noms_fichiers = dossier_documents(proprietaire)
    fichiers_valides = []
    for type_document, (champ, extensions) in types_documents.items():
        fichier = request.files.get(champ)
        if fichier is None or not fichier.filename:
            continue
        extension = fichier.filename.rsplit(".", 1)[1].lower() if "." in fichier.filename else ""
        if extension not in extensions:
            return {"message": f"format non autorisé pour le document {type_document}"}, 400
        nom_fichier = f"{noms_fichiers[type_document]}.{extension}"
        fichiers_valides.append((fichier, dossier / nom_fichier))

    if not fichiers_valides:
        return {"message": "aucun document à enregistrer"}, 400

    dossier.mkdir(parents=True, exist_ok=True)
    for fichier, destination in fichiers_valides:
        fichier.save(destination)
    return {"message": "documents enregistrés", "documents": liste_documents(proprietaire)}, 201


@proprio_bp.route("/documents/proprio/<int:id_proprio>/<type_document>")
def telechargerDocumentProprio(id_proprio, type_document):
    if type_document not in types_documents:
        return {"message": "type de document inconnu"}, 404
    db = get_db()
    dao = proprioDAO(db)
    proprietaire = dao.infoProprio(id_proprio)
    if proprietaire is None:
        return {"message": "personnel introuvable"}, 404
    document = next((element for element in liste_documents(proprietaire) if element["type_document"] == type_document), None)
    if document is None:
        return {"message": "document introuvable"}, 404
    dossier, _ = dossier_documents(proprietaire)
    return send_from_directory(dossier, document["nom_fichier"], as_attachment=True)
