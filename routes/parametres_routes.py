from pathlib import Path

from flask import jsonify, request, Response, Blueprint, current_app, url_for
from DB.bdd_dao import baseDeDonneesDAO
from DB.vehicules_dao import vehiculeDAO
from DB.db import get_db, close_db

parametres_bp = Blueprint("parametres", __name__)

TAILLE_MAX_LOGO = 2 * 1024 * 1024
FORMATS_LOGO = ('png', 'jpg', 'webp')


def dossierLogoEntreprise():
    return Path(current_app.config.get(
        'LOGO_UPLOAD_FOLDER',
        Path(current_app.static_folder) / 'images'
    ))


def detecterFormatLogo(contenu):
    if contenu.startswith(b'\x89PNG\r\n\x1a\n'):
        return 'png'
    if contenu.startswith(b'\xff\xd8\xff'):
        return 'jpg'
    if len(contenu) >= 12 and contenu[:4] == b'RIFF' and contenu[8:12] == b'WEBP':
        return 'webp'
    return None


def urlLogoEntreprise(extension):
    return url_for('static', filename=f'images/logo_entreprise.{extension}')


@parametres_bp.route("/api/parametres/logoEntreprise")
def obtenirLogoEntreprise():
    dossier = dossierLogoEntreprise()
    for extension in FORMATS_LOGO:
        if (dossier / f'logo_entreprise.{extension}').is_file():
            return jsonify({"status": "success", "url": urlLogoEntreprise(extension)})
    return jsonify({"status": "success", "url": None})


@parametres_bp.route("/api/parametres/logoEntreprise", methods=['POST'])
def televerserLogoEntreprise():
    if 'fichier' not in request.files:
        return jsonify({"status": "error", "message": "Aucun fichier reçu (champ 'fichier' manquant)."}), 400
    fichier = request.files['fichier']
    if not fichier.filename:
        return jsonify({"status": "error", "message": "Veuillez choisir une image."}), 400

    contenu = fichier.stream.read(TAILLE_MAX_LOGO + 1)
    if len(contenu) > TAILLE_MAX_LOGO:
        return jsonify({"status": "error", "message": "Le logo ne doit pas dépasser 2 Mo."}), 400
    extension = detecterFormatLogo(contenu)
    if extension is None:
        return jsonify({"status": "error", "message": "Format d’image invalide. Formats acceptés : PNG, JPEG ou WebP."}), 400

    dossier = dossierLogoEntreprise()
    chemin = dossier / f'logo_entreprise.{extension}'
    temporaire = dossier / f'.logo_entreprise.{extension}.tmp'
    try:
        dossier.mkdir(parents=True, exist_ok=True)
        temporaire.write_bytes(contenu)
        temporaire.replace(chemin)
    except OSError:
        try:
            temporaire.unlink(missing_ok=True)
        except OSError:
            pass
        return jsonify({"status": "error", "message": "Le logo n’a pas pu être enregistré sur le serveur."}), 500

    for autreExtension in FORMATS_LOGO:
        if autreExtension != extension:
            (dossier / f'logo_entreprise.{autreExtension}').unlink(missing_ok=True)
    return jsonify({
        "status": "success",
        "message": "Logo de l’entreprise téléversé avec succès.",
        "url": urlLogoEntreprise(extension)
    })

#remise a zero de la base de donnees
@parametres_bp.route("/razBDD")
def razBDD():
    db = get_db()
    try:
        dao = baseDeDonneesDAO(db)
        dao.razBDD()
        return jsonify({"status": "success", "message": "Base de données réinitialisée avec succès."})
    except Exception as e:
        return jsonify({"status": "error", "message": str(e)}), 500

#injection des donnees factices (DB/DonneesBaseBDD.sql)
@parametres_bp.route("/api/parametres/injecterDonneesFactices", methods=['POST'])
def injecterDonneesFactices():
    db = get_db()
    try:
        dao = baseDeDonneesDAO(db)
        dao.injecterDonneesFactices()
        return jsonify({"status": "success", "message": "Données factices injectées avec succès."})
    except Exception as e:
        return jsonify({"status": "error", "message": str(e)}), 500

#liste des tables de la base de donnees
@parametres_bp.route("/api/parametres/listeTables")
def listeTables():
    db = get_db()
    try:
        dao = baseDeDonneesDAO(db)
        tables = dao.listerTables()
        return jsonify({"status": "success", "tables": tables})
    except Exception as e:
        return jsonify({"status": "error", "message": str(e)}), 500

#export d'une table au format CSV
@parametres_bp.route("/api/parametres/exportCSV/<table>")
def exportCSV(table):
    db = get_db()
    try:
        dao = baseDeDonneesDAO(db)
        contenu = dao.extraireCSV(table)
        return Response(
            contenu,
            mimetype='text/csv',
            headers={'Content-Disposition': f'attachment; filename={table}.csv'}
        )
    except ValueError as e:
        return jsonify({"status": "error", "message": str(e)}), 400
    except Exception as e:
        return jsonify({"status": "error", "message": str(e)}), 500

#import de donnees dans une table a partir d'un fichier CSV
@parametres_bp.route("/api/parametres/importCSV/<table>", methods=['POST'])
def importCSV(table):
    db = get_db()
    try:
        if 'fichier' not in request.files:
            return jsonify({"status": "error", "message": "Aucun fichier reçu (champ 'fichier' manquant)."}), 400
        fichier = request.files['fichier']
        contenuCSV = fichier.read().decode('utf-8-sig')
        dao = baseDeDonneesDAO(db)
        dao.injecterCSV(table, contenuCSV)
        return jsonify({"status": "success", "message": f"Données importées dans la table {table} avec succès."})
    except ValueError as e:
        return jsonify({"status": "error", "message": str(e)}), 400
    except UnicodeDecodeError:
        return jsonify({"status": "error", "message": "Encodage du fichier CSV invalide (UTF-8 attendu)."}), 400
    except Exception as e:
        return jsonify({"status": "error", "message": str(e)}), 500

#remplacement de l'ensemble des categories par une nouvelle liste
@parametres_bp.route("/api/parametres/razCategories", methods=['POST'])
def razCategories():
    db = get_db()
    try:
        donnees = request.get_json()
        if not donnees or 'categories' not in donnees:
            return jsonify({"status": "error", "message": "Champ 'categories' manquant."}), 400
        dao = vehiculeDAO(db)
        dao.razCategories(donnees['categories'])
        return jsonify({"status": "success", "message": "Liste des catégories mise à jour avec succès."})
    except Exception as e:
        return jsonify({"status": "error", "message": str(e)}), 500

#modification d'une categorie du code de la route
@parametres_bp.route("/api/parametres/categories/<categorie>", methods=['PUT'])
def modifierCategorie(categorie):
    db = get_db()
    try:
        donnees = request.get_json()
        if not donnees or 'nouvelleCategorie' not in donnees:
            return jsonify({"status": "error", "message": "Champ 'nouvelleCategorie' manquant."}), 400
        dao = vehiculeDAO(db)
        dao.modifierCategorie(categorie, donnees['nouvelleCategorie'])
        return jsonify({"status": "success", "message": "Catégorie modifiée avec succès."})
    except Exception as e:
        return jsonify({"status": "error", "message": str(e)}), 500
