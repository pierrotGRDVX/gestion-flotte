import csv
import re
from pathlib import Path

from flask import jsonify, request, Response, Blueprint, current_app, url_for, abort, send_file
from DB.bdd_dao import baseDeDonneesDAO
from DB.vehicules_dao import vehiculeDAO
from DB.db import get_db, close_db

parametres_bp = Blueprint("parametres", __name__)

TAILLE_MAX_LOGO = 2 * 1024 * 1024
FORMATS_LOGO = ('png', 'jpg', 'webp')
TYPES_MIME_LOGO = {'png': 'image/png', 'jpg': 'image/jpeg', 'webp': 'image/webp'}
CHAMPS_ENTREPRISE = ('nom', 'devise', 'telephone', 'email', 'rue', 'ville', 'code_postal')
DEVISES_ENTREPRISE = ('EUR', 'USD', 'GBP', 'CHF', 'CAD')
LIMITES_CHAMPS_ENTREPRISE = {
    'nom': 100,
    'devise': 3,
    'telephone': 20,
    'email': 254,
    'rue': 150,
    'ville': 100,
    'code_postal': 10
}


def dossierDocumentsEntreprise():
    return Path(current_app.config.get(
        'ENTREPRISE_DOCUMENTS_FOLDER',
        Path(current_app.root_path) / 'documents' / 'entreprise'
    ))


def dossierLogoEntreprise():
    return dossierDocumentsEntreprise()


def dossierAncienLogoEntreprise():
    return Path(current_app.static_folder) / 'images'


def cheminInformationsEntreprise():
    return dossierDocumentsEntreprise() / 'entreprise.csv'


def informationsEntrepriseVides():
    donnees = {champ: '' for champ in CHAMPS_ENTREPRISE}
    donnees['devise'] = 'EUR'
    return donnees


def lireInformationsEntreprise():
    donnees = informationsEntrepriseVides()
    chemin = cheminInformationsEntreprise()
    if not chemin.is_file():
        return donnees
    with chemin.open('r', encoding='utf-8-sig', newline='') as fichier:
        ligne = next(csv.DictReader(fichier), None)
    if ligne:
        for champ in CHAMPS_ENTREPRISE:
            donnees[champ] = ligne.get(champ) or ''
    if not donnees['devise']:
        donnees['devise'] = 'EUR'
    return donnees


def validerInformationsEntreprise(donnees):
    for champ, limite in LIMITES_CHAMPS_ENTREPRISE.items():
        if len(donnees[champ]) > limite:
            return 'Une ou plusieurs informations sont trop longues.'
    if donnees['devise'] not in DEVISES_ENTREPRISE:
        return 'La devise choisie est invalide.'
    if donnees['telephone'] and not re.fullmatch(r'\+?[0-9 .()/-]{5,20}', donnees['telephone']):
        return 'Le numéro de téléphone est invalide.'
    if donnees['email'] and not re.fullmatch(r'[^@\s]+@[^@\s]+\.[^@\s]+', donnees['email']):
        return 'L’adresse mail est invalide.'
    return None


def trouverLogoEntreprise():
    for dossier in (dossierLogoEntreprise(), dossierAncienLogoEntreprise()):
        for extension in FORMATS_LOGO:
            if (dossier / f'logo_entreprise.{extension}').is_file():
                return extension
    return None


def detecterFormatLogo(contenu):
    if contenu.startswith(b'\x89PNG\r\n\x1a\n'):
        return 'png'
    if contenu.startswith(b'\xff\xd8\xff'):
        return 'jpg'
    if len(contenu) >= 12 and contenu[:4] == b'RIFF' and contenu[8:12] == b'WEBP':
        return 'webp'
    return None


def urlLogoEntreprise(extension):
    return url_for('parametres.contenuLogoEntreprise', extension=extension)


@parametres_bp.route("/api/parametres/logoEntreprise/<extension>")
def contenuLogoEntreprise(extension):
    if extension not in FORMATS_LOGO:
        abort(404)
    for dossier in (dossierLogoEntreprise(), dossierAncienLogoEntreprise()):
        chemin = dossier / f'logo_entreprise.{extension}'
        if chemin.is_file():
            return send_file(chemin, mimetype=TYPES_MIME_LOGO[extension], max_age=0)
    abort(404)


@parametres_bp.route("/api/parametres/logoEntreprise")
def obtenirLogoEntreprise():
    extension = trouverLogoEntreprise()
    if extension:
        return jsonify({"status": "success", "url": urlLogoEntreprise(extension)})
    return jsonify({"status": "success", "url": None})


@parametres_bp.route("/api/parametres/informationsEntreprise")
def obtenirInformationsEntreprise():
    try:
        return jsonify({"status": "success", "donnees": lireInformationsEntreprise()})
    except (OSError, UnicodeError, csv.Error):
        return jsonify({"status": "error", "message": "Les informations de l’entreprise n’ont pas pu être lues."}), 500


@parametres_bp.route("/api/parametres/informationsEntreprise", methods=['POST'])
def enregistrerInformationsEntreprise():
    donneesRecues = request.get_json(silent=True)
    if not isinstance(donneesRecues, dict):
        return jsonify({"status": "error", "message": "Les informations reçues sont invalides."}), 400

    donnees = informationsEntrepriseVides()
    for champ in CHAMPS_ENTREPRISE:
        valeur = donneesRecues.get(champ, donnees[champ])
        if valeur is None:
            valeur = ''
        if not isinstance(valeur, str):
            return jsonify({"status": "error", "message": "Les informations doivent être des textes."}), 400
        donnees[champ] = valeur.strip()

    erreur = validerInformationsEntreprise(donnees)
    if erreur:
        return jsonify({"status": "error", "message": erreur}), 400

    dossier = dossierDocumentsEntreprise()
    chemin = cheminInformationsEntreprise()
    temporaire = dossier / '.entreprise.csv.tmp'
    try:
        dossier.mkdir(parents=True, exist_ok=True)
        with temporaire.open('w', encoding='utf-8-sig', newline='') as fichier:
            writer = csv.DictWriter(fichier, fieldnames=CHAMPS_ENTREPRISE)
            writer.writeheader()
            writer.writerow(donnees)
        temporaire.replace(chemin)
    except (OSError, csv.Error):
        try:
            temporaire.unlink(missing_ok=True)
        except OSError:
            pass
        return jsonify({"status": "error", "message": "Les informations de l’entreprise n’ont pas pu être enregistrées."}), 500

    return jsonify({
        "status": "success",
        "message": "Informations de l’entreprise enregistrées avec succès.",
        "donnees": donnees
    })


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
    for ancienneExtension in FORMATS_LOGO:
        (dossierAncienLogoEntreprise() / f'logo_entreprise.{ancienneExtension}').unlink(missing_ok=True)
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
