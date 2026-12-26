let liste_villes = [];
let liste_adresses = [];
let liste_categories = [];

// 1. FETCH

async function chargerDonneesInitiales() {
    try {
        const responses = await Promise.all([
            fetch("/liste/ville"),
            fetch("/liste/categorie"),
            fetch("/liste/adresse")
        ]);
        responses.forEach(function(response) {
            if (!response.ok) throw new Error(`Erreur HTTP ${response.status}`);
        });
        const donnees = await Promise.all(responses.map(response => response.json()));
        liste_villes = donnees[0];
        liste_categories = donnees[1];
        liste_adresses = donnees[2];
        MAJSelectionVille(liste_villes);
        MAJSelectionCategorie(liste_categories);
        MAJSelectionAdresse(liste_adresses);
    } catch (error) {
        console.error("Erreur lors du chargement des listes :", error);
        alert("Impossible de charger les villes, adresses et catégories.");
    }
}

// 2. LECTEURS D'ÉVÈNEMENT HTML

document.addEventListener("DOMContentLoaded", () => {
    chargerDonneesInitiales();

    document.getElementById("btn_ville").addEventListener("click", () => ouvrirPopup("tag_pup_ville"));
    document.getElementById("btn_adresse").addEventListener("click", () => ouvrirPopup("tag_pup_adresse"));
    document.getElementById("btn_categorie").addEventListener("click", () => ouvrirPopup("tag_pup_categorie"));

    const popups = [
        ["btn_pup_ville_close", "tag_pup_ville"],
        ["btn_pup_adresse_close", "tag_pup_adresse"],
        ["btn_pup_categorie_close", "tag_pup_categorie"]
    ];
    popups.forEach(function([id_bouton, id_popup]) {
        document.getElementById(id_bouton).addEventListener("click", () => fermerPopup(id_popup));
    });
    document.querySelectorAll(".modal-background").forEach(function(arriere_plan) {
        arriere_plan.addEventListener("click", () => arriere_plan.closest(".modal").classList.remove("is-active"));
    });

    document.getElementById("btn_save_pup_ville").addEventListener("click", ajouterVille);
    document.getElementById("btn_save_pup_adresse").addEventListener("click", ajouterAdresse);
    document.getElementById("btn_pup_save_categorie").addEventListener("click", ajouterCategorie);
    document.getElementById("tag_formulaire_pax").addEventListener("submit", enregistrerFormulaire);

    document.getElementById("ipt_naissance").addEventListener("input", function(event) {
        formaterSaisieDate(event.target);
    });
    document.querySelectorAll(".contenue-central input, .contenue-central select").forEach(function(champ) {
        champ.addEventListener("input", () => champ.classList.remove("is-danger", "champ-invalide"));
        champ.addEventListener("change", () => champ.classList.remove("is-danger", "champ-invalide"));
    });
    document.querySelectorAll('input[name="sexe"]').forEach(function(radio) {
        radio.addEventListener("change", () => document.getElementById("tag_champ_sexe").classList.remove("champ-invalide"));
    });
    document.getElementById("tag_liste_categories").addEventListener("change", () => {
        document.getElementById("tag_champ_categories").classList.remove("champ-invalide");
        document.getElementById("ipt_num_permis").classList.remove("is-danger", "champ-invalide");
    });
});

// 3. GESTION DES INTERVENTIONS UTILISATEUR

function ouvrirPopup(id_popup) {
    document.getElementById(id_popup).classList.add("is-active");
}

function fermerPopup(id_popup) {
    document.getElementById(id_popup).classList.remove("is-active");
}

async function ajouterVille() {
    const nom_ville = document.getElementById("ipt_pup_ville").value.trim();
    const code_postal = document.getElementById("ipt_pup_code_postal").value.trim();
    const champ_code_postal = document.getElementById("ipt_pup_code_postal");
    let valide = controleChamps(["ipt_pup_ville", "ipt_pup_code_postal"]);
    if (code_postal && !/^\d{5}$/.test(code_postal)) {
        champ_code_postal.classList.add("is-danger", "champ-invalide");
        valide = false;
    }
    if (!valide) {
        alert("Renseignez une ville et un code postal de 5 chiffres.");
        return;
    }
    try {
        await envoyerNouvelleVille(nom_ville, code_postal);
        viderChamps("ipt_pup_ville", "ipt_pup_code_postal");
        fermerPopup("tag_pup_ville");
        await chargerDonneesInitiales();
    } catch (error) {
        afficherErreur(error);
    }
}

async function ajouterAdresse() {
    const id_ville = document.getElementById("slt_pup_ville").value;
    const num_rue = document.getElementById("ipt_pup_numero").value.trim();
    const rue = document.getElementById("ipt_pup_rue").value.trim();
    const complement = document.getElementById("ipt_pup_complement").value.trim();
    if (!controleChamps(["slt_pup_ville", "ipt_pup_numero", "ipt_pup_rue"])) {
        alert("Renseignez la ville, le numéro et la rue.");
        return;
    }
    try {
        await envoyerNouvelleAdresse(Number(id_ville), Number(num_rue), rue, complement);
        viderChamps("slt_pup_ville", "ipt_pup_numero", "ipt_pup_rue", "ipt_pup_complement");
        fermerPopup("tag_pup_adresse");
        await chargerDonneesInitiales();
    } catch (error) {
        afficherErreur(error);
    }
}

async function ajouterCategorie() {
    const categorie = document.getElementById("ipt_pup_categorie").value.trim();
    if (!controleChamps(["ipt_pup_categorie"])) {
        alert("Renseignez une catégorie.");
        return;
    }
    try {
        await envoyerNouvelleCategorie(categorie);
        viderChamps("ipt_pup_categorie");
        fermerPopup("tag_pup_categorie");
        await chargerDonneesInitiales();
    } catch (error) {
        afficherErreur(error);
    }
}

async function enregistrerFormulaire(event) {
    event.preventDefault();
    if (!controleRemplissage()) {
        alert("Veuillez corriger les champs surlignés en rouge.");
        return;
    }

    const btn_enregistrer = document.getElementById("btn_enregistrer");
    const num_permis = document.getElementById("ipt_num_permis").value.trim();
    const categories = Array.from(document.querySelectorAll('input[name="categories_permis"]:checked')).map(champ => champ.value);
    let id_proprio = null;
    btn_enregistrer.disabled = true;
    btn_enregistrer.classList.add("is-loading");

    try {
        if (num_permis) {
            await envoyerPermis(num_permis, categories);
        }
        const donnees_proprio = {
            nom_proprio: document.getElementById("ipt_nom").value.trim(),
            prenom_proprio: document.getElementById("ipt_prenom").value.trim(),
            date_naissance: formatDatePourBDD(document.getElementById("ipt_naissance").value),
            lieu_naissance: document.getElementById("ipt_lieu_naissance").value.trim(),
            sexe: document.querySelector('input[name="sexe"]:checked').value,
            email_proprio: document.getElementById("ipt_email").value.trim(),
            telephone_proprio: document.getElementById("ipt_telephone").value.trim(),
            id_adresse_proprio: Number(document.getElementById("slt_adresse").value),
            num_permis: num_permis || null
        };
        const proprietaire = await envoyerProprietaire(donnees_proprio);
        id_proprio = proprietaire.id_proprio;

        const form_data = new FormData();
        let nombre_documents = 0;
        ["cni", "permis", "photo"].forEach(function(type_document) {
            const fichier = document.getElementById(`ipt_fichier_${type_document}`).files[0];
            if (fichier) {
                form_data.append(`fichier_${type_document}`, fichier);
                nombre_documents += 1;
            }
        });
        if (nombre_documents > 0) {
            await envoyerDocuments(id_proprio, form_data);
        }
        window.location.href = `/pageInfoPax?valeur=${encodeURIComponent(id_proprio)}`;
    } catch (error) {
        console.error("Erreur lors de l'enregistrement du propriétaire :", error);
        if (id_proprio) {
            alert("Le propriétaire est enregistré, mais ses documents n'ont pas pu être ajoutés.");
            window.location.href = `/pageInfoPax?valeur=${encodeURIComponent(id_proprio)}`;
        } else {
            afficherErreur(error);
        }
    } finally {
        btn_enregistrer.disabled = false;
        btn_enregistrer.classList.remove("is-loading");
    }
}

// 4. CONTRÔLE DES DONNÉES UTILISATEUR

function controleChamps(id_champs) {
    let resultat = true;
    id_champs.forEach(function(id_champ) {
        const champ = document.getElementById(id_champ);
        if (!champ.value.trim()) {
            champ.classList.add("is-danger", "champ-invalide");
            resultat = false;
        } else {
            champ.classList.remove("is-danger", "champ-invalide");
        }
    });
    return resultat;
}

function dateEstValide(valeur) {
    const parties = valeur.split("/");
    if (parties.length !== 3 || parties[0].length !== 2 || parties[1].length !== 2 || parties[2].length !== 4) {
        return false;
    }
    const jour = Number(parties[0]);
    const mois = Number(parties[1]);
    const annee = Number(parties[2]);
    const date = new Date(Date.UTC(annee, mois - 1, jour));
    return date.getUTCFullYear() === annee && date.getUTCMonth() === mois - 1 && date.getUTCDate() === jour;
}

function controleRemplissage() {
    let resultat = controleChamps([
        "ipt_nom",
        "ipt_prenom",
        "ipt_naissance",
        "ipt_lieu_naissance",
        "ipt_email",
        "ipt_telephone",
        "slt_adresse"
    ]);

    const champ_date = document.getElementById("ipt_naissance");
    if (champ_date.value && !dateEstValide(champ_date.value)) {
        champ_date.classList.add("is-danger", "champ-invalide");
        resultat = false;
    }
    const champ_email = document.getElementById("ipt_email");
    if (champ_email.value && !champ_email.validity.valid) {
        champ_email.classList.add("is-danger", "champ-invalide");
        resultat = false;
    }
    const champ_telephone = document.getElementById("ipt_telephone");
    if (champ_telephone.value && !/^\+?[0-9][0-9\s.-]{7,19}$/.test(champ_telephone.value.trim())) {
        champ_telephone.classList.add("is-danger", "champ-invalide");
        resultat = false;
    }

    const sexe_selectionne = document.querySelector('input[name="sexe"]:checked');
    document.getElementById("tag_champ_sexe").classList.toggle("champ-invalide", !sexe_selectionne);
    if (!sexe_selectionne) resultat = false;

    const num_permis = document.getElementById("ipt_num_permis").value.trim();
    const categories = document.querySelectorAll('input[name="categories_permis"]:checked');
    const permis_incoherent = Boolean(num_permis) !== (categories.length > 0);
    document.getElementById("ipt_num_permis").classList.toggle("is-danger", permis_incoherent);
    document.getElementById("ipt_num_permis").classList.toggle("champ-invalide", permis_incoherent);
    document.getElementById("tag_champ_categories").classList.toggle("champ-invalide", permis_incoherent);
    if (permis_incoherent) resultat = false;

    return resultat;
}

// 5. ENVOI DES DONNÉES UTILISATEUR

async function envoyerNouvelleVille(nom_ville, code_postal) {
    const response = await fetch("/nouvelle/ville", {
        method: "POST",
        headers: {"Content-Type": "application/json"},
        body: JSON.stringify({nom_ville, code_postal})
    });
    const data = await response.json().catch(() => ({}));
    if (!response.ok) throw new Error(data.message || "Impossible d'enregistrer la ville.");
    return data;
}

async function envoyerNouvelleAdresse(id_ville, num_rue, rue, complement) {
    const response = await fetch("/nouvelle/adresse", {
        method: "POST",
        headers: {"Content-Type": "application/json"},
        body: JSON.stringify({id_ville, num_rue, rue, complement})
    });
    const data = await response.json().catch(() => ({}));
    if (!response.ok) throw new Error(data.message || "Impossible d'enregistrer l'adresse.");
    return data;
}

async function envoyerNouvelleCategorie(categorie) {
    const response = await fetch("/nouvelle/categorie", {
        method: "POST",
        headers: {"Content-Type": "application/json"},
        body: JSON.stringify({categorie})
    });
    const data = await response.json().catch(() => ({}));
    if (!response.ok) throw new Error(data.message || "Impossible d'enregistrer la catégorie.");
    return data;
}

async function envoyerPermis(num_permis, liste_categorie) {
    const response = await fetch("/nouveau/permis", {
        method: "POST",
        headers: {"Content-Type": "application/json"},
        body: JSON.stringify({num_permis, liste_categorie})
    });
    const data = await response.json().catch(() => ({}));
    if (!response.ok) throw new Error(data.message || "Impossible d'enregistrer le permis.");
    return data;
}

async function envoyerProprietaire(donnees_proprio) {
    const response = await fetch("/nouveau/proprio", {
        method: "POST",
        headers: {"Content-Type": "application/json"},
        body: JSON.stringify(donnees_proprio)
    });
    const data = await response.json().catch(() => ({}));
    if (!response.ok) throw new Error(data.message || "Impossible d'enregistrer le propriétaire.");
    return data;
}

async function envoyerDocuments(id_proprio, form_data) {
    const response = await fetch(`/documents/proprio/${encodeURIComponent(id_proprio)}`, {
        method: "POST",
        body: form_data
    });
    const data = await response.json().catch(() => ({}));
    if (!response.ok) throw new Error(data.message || "Impossible d'enregistrer les documents.");
    return data;
}

// 6. FONCTIONS

function MAJSelectionVille(villes) {
    const select = document.getElementById("slt_pup_ville");
    select.innerHTML = '<option value="">-- Sélectionner --</option>';
    villes.forEach(function(ville) {
        const option = document.createElement("option");
        option.value = ville.id_ville;
        option.textContent = `${ville.code_postal} - ${ville.nom_ville}`;
        select.appendChild(option);
    });
}

function MAJSelectionAdresse(adresses) {
    const select = document.getElementById("slt_adresse");
    select.innerHTML = '<option value="">-- Sélectionner --</option>';
    adresses.forEach(function(adresse) {
        const option = document.createElement("option");
        option.value = adresse.id_adresse;
        const complement = adresse.complement ? ` | ${adresse.complement}` : "";
        option.textContent = `${adresse.code_postal} ${adresse.nom_ville} | ${adresse.num_rue || ""} ${adresse.rue || ""}${complement}`;
        select.appendChild(option);
    });
}

function MAJSelectionCategorie(categories) {
    const conteneur = document.getElementById("tag_liste_categories");
    conteneur.innerHTML = "";
    if (categories.length === 0) {
        conteneur.textContent = "Aucune catégorie disponible";
        return;
    }
    categories.forEach(function(item, index) {
        const categorie = item.categorie || item;
        const label = document.createElement("label");
        label.className = "checkbox mr-3";
        label.htmlFor = `ckb_categorie_${index}`;
        const input = document.createElement("input");
        input.type = "checkbox";
        input.id = `ckb_categorie_${index}`;
        input.name = "categories_permis";
        input.value = categorie;
        label.appendChild(input);
        label.appendChild(document.createTextNode(` ${categorie}`));
        conteneur.appendChild(label);
    });
}

function formaterSaisieDate(champ) {
    const chiffres = champ.value.replace(/\D/g, "").slice(0, 8);
    if (chiffres.length > 4) {
        champ.value = `${chiffres.slice(0, 2)}/${chiffres.slice(2, 4)}/${chiffres.slice(4)}`;
    } else if (chiffres.length > 2) {
        champ.value = `${chiffres.slice(0, 2)}/${chiffres.slice(2)}`;
    } else {
        champ.value = chiffres;
    }
}

function formatDatePourBDD(valeur) {
    const parties = valeur.split("/");
    return `${parties[2]}-${parties[1]}-${parties[0]}`;
}

function viderChamps(...id_champs) {
    id_champs.forEach(function(id_champ) {
        const champ = document.getElementById(id_champ);
        champ.value = "";
        champ.classList.remove("is-danger", "champ-invalide");
    });
}

function afficherErreur(error) {
    console.error(error);
    alert(error.message || "Une erreur est survenue.");
}
