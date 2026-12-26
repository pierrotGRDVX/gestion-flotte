from datetime import date, datetime

FORMATS_DATE = ("%d/%m/%Y", "%Y-%m-%d", "%d-%m-%Y")


def _date_depuis_valeur(valeur):
    if isinstance(valeur, datetime):
        return valeur.date()
    if isinstance(valeur, date):
        return valeur

    texte = str(valeur).strip()
    for format_date in FORMATS_DATE:
        try:
            return datetime.strptime(texte, format_date).date()
        except ValueError:
            pass
    raise ValueError(f"Date invalide : {texte}. Format attendu : JJ/MM/AAAA.")


def date_vers_iso(valeur):
    if valeur is None or str(valeur).strip() == "":
        return None
    return _date_depuis_valeur(valeur).isoformat()


def date_vers_fr(valeur):
    if valeur is None or str(valeur).strip() == "":
        return valeur
    date_convertie = _date_depuis_valeur(valeur)
    return f"{date_convertie.day:02d}/{date_convertie.month:02d}/{date_convertie.year:04d}"
