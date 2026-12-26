from DB.dates import date_vers_fr


class vehiculesDTO:

    def __init__(self,categorie = "", immat = "", id_proprio = "", nom_proprio = "", prenom_proprio = "", date = "", cout_inter = "", prix_litre = "", volume = "", kilometrage = "", id_type_inter = "", nom_intervention = "", observation = "", id_inter = "", intitule = "", marque = "", date_mec = "", num_serie = "", ptac = "", ptra = "", kilometrage_achat = "", prix_achat = "", etat = "", modele = "", id_modele = "", cylindree = "", puissance = "", nbr_place = "", date_ct = "", resultat_ct = "", nbr_etat = 0, energie = "", distance_totale = 0, distance_annee = 0, distance_mois = 0, litres_total = 0, litres_annee = 0, litres_mois = 0, distance_moyenne_annee = 0, distance_moyenne_mois = 0):
        self.categorie = categorie
        self.id_proprio = id_proprio
        self.nom_proprio = nom_proprio
        self.prenom_proprio = prenom_proprio
        self.immat = immat
        self.marque = marque
        self.modele = modele
        self.id_modele = id_modele
        self.cylindree = cylindree
        self.puissance = puissance
        self.nbr_place = nbr_place
        self.date_mec = date_mec
        self.num_serie = num_serie
        self.ptac = ptac
        self.ptra = ptra
        self.kilometrage_achat = kilometrage_achat
        self.prix_achat = prix_achat
        self.etat = etat
        self.date = date
        self.cout_inter = cout_inter
        self.prix_litre = prix_litre
        self.volume = volume
        self.kilometrage = kilometrage
        self.id_type_inter = id_type_inter
        self.nom_intervention = nom_intervention
        self.observation = observation
        self.intitule = intitule
        self.id_inter = id_inter
        self.date_ct = date_ct
        self.resultat_ct = resultat_ct
        self.nbr_etat = nbr_etat
        self.energie = energie
        self.distance_totale = distance_totale
        self.distance_annee = distance_annee
        self.distance_mois = distance_mois
        self.litres_total = litres_total
        self.litres_annee = litres_annee
        self.litres_mois = litres_mois
        self.distance_moyenne_annee = distance_moyenne_annee
        self.distance_moyenne_mois = distance_moyenne_mois

    def listeCategorie(self):
        return {
            "categorie": self.categorie}

    def listeMarque(self):
        return {
            "marque": self.marque}

    def listeModele(self):
        return {
            "id_modele": self.id_modele,
            "modele": self.modele,
            "marque": self.marque,
            "categorie": self.categorie,
            "cylindree": self.cylindree,
            "puissance": self.puissance,
            "nbr_place": self.nbr_place}

    def infoVehicule(self):
        return {
            "immat": self.immat,
            "id_proprio": self.id_proprio,
            "nom_proprio": self.nom_proprio,
            "prenom_proprio": self.prenom_proprio,
            "date_mec": date_vers_fr(self.date_mec),
            "num_serie": self.num_serie,
            "ptac": self.ptac,
            "ptra": self.ptra,
            "kilometrage_achat": self.kilometrage_achat,
            "kilometrage": self.kilometrage,
            "prix_achat": self.prix_achat,
            "etat": self.etat,
            "energie": self.energie,
            "marque": self.marque,
            "modele": self.modele,
            "categorie": self.categorie,
            "date_ct": date_vers_fr(self.date_ct),
            "resultat_ct": self.resultat_ct}

    def listeIntervention(self):
        return {
            "id_inter": self.id_inter,
            "immat": self.immat,
            "date": date_vers_fr(self.date),
            "cout_inter": self.cout_inter,
            "prix_litre": self.prix_litre,
            "volume": self.volume,
            "kilometrage": self.kilometrage,
            "id_type_inter": self.id_type_inter,
            "nom_intervention": self.nom_intervention,
            "observation": self.observation,
            "intitule": self.intitule}

    def listeVehicule(self):
        return {
            "immat": self.immat,
            "etat": self.etat,
            "energie": self.energie,
            "kilometrage": self.kilometrage_achat,
            "categorie": self.categorie,
            "date_ct": date_vers_fr(self.date_ct),
            "resultat_ct": self.resultat_ct,
            "marque": self.marque,
            "modele": self.modele}

    def listeEtatVehicule(self):
        return {
            "etat": self.etat,
            "nbr_etat": self.nbr_etat}

    def distanceParcourue(self):
        return {
            "distance_totale": self.distance_totale,
            "distance_annee": self.distance_annee,
            "distance_mois": self.distance_mois}

    def distanceConsoVhl(self):
        return {
            "immat": self.immat,
            "distance_totale": self.distance_totale,
            "litres_total": self.litres_total,
            "distance_annee": self.distance_annee,
            "litres_annee": self.litres_annee,
            "distance_mois": self.distance_mois,
            "litres_mois": self.litres_mois,
            "distance_moyenne_annee": self.distance_moyenne_annee,
            "distance_moyenne_mois": self.distance_moyenne_mois}

    def listeEnergie(self):
        return {
            "nom": self.energie}
