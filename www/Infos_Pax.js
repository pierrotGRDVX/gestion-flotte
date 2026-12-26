const urlParams = new URLSearchParams(window.location.search);
const id_proprio = urlParams.get("valeur");

// 1. FETCH

async function chargerInfosProprio() {
    try {
        const response = await fetch(`/info/proprio/${encodeURIComponent(id_proprio)}`);
        const items = await response.json();
        if (!response.ok) {
            throw new Error(items.message || `Erreur HTTP ${response.status}`);
        }
        MAJTitre(items);
        MAJInput(items);
        MAJDocuments(items.documents || []);
    } catch (error) {
        console.error("Erreur lors du chargement du propriétaire :", error);
        const tag_erreur = document.getElementById("tag_erreur_chargement");
        tag_erreur.textContent = "Impossible de charger les informations du propriétaire.";
        tag_erreur.classList.remove("is-hidden");
    }
}

// 2. LECTEURS D'ÉVÈNEMENT HTML

document.addEventListener("DOMContentLoaded", chargerInfosProprio);

// 3. GESTION DES INTERVENTIONS UTILISATEUR

// 4. CONTRÔLE DES DONNÉES UTILISATEUR

// 5. ENVOI DES DONNÉES UTILISATEUR

// 6. FONCTIONS

function formatDate(valeur) {
    if (!valeur) return "";
    const parties = String(valeur).split(/[-/]/);
    if (parties.length !== 3) return String(valeur);
    if (parties[0].length === 4) {
        return `${parties[2].padStart(2, "0")}/${parties[1].padStart(2, "0")}/${parties[0]}`;
    }
    if (parties[2].length === 4) {
        return `${parties[0].padStart(2, "0")}/${parties[1].padStart(2, "0")}/${parties[2]}`;
    }
    return String(valeur);
}

function formatSexe(valeur) {
    if (valeur === "M" || valeur === "Homme") return "Homme";
    if (valeur === "F" || valeur === "Femme") return "Femme";
    return valeur || "";
}

function MAJTitre(items) {
    const nom = (items.nom_proprio || "").toUpperCase();
    const prenomBrut = items.prenom_proprio || "";
    const prenom = prenomBrut.charAt(0).toUpperCase() + prenomBrut.slice(1);
    const titre = `${nom} ${prenom}`.trim();
    document.getElementById("tag_base_title").textContent = titre;
    document.title = titre;
}

function MAJInput(items) {
    document.getElementById("ipt_id").value = items.id_proprio ?? "";
    document.getElementById("ipt_nom").value = items.nom_proprio ?? "";
    document.getElementById("ipt_prenom").value = items.prenom_proprio ?? "";
    document.getElementById("ipt_naissance").value = formatDate(items.date_naissance);
    document.getElementById("ipt_lieu_naissance").value = items.lieu_naissance ?? "";
    document.getElementById("ipt_sexe").value = formatSexe(items.sexe);
    document.getElementById("ipt_telephone").value = items.telephone_proprio ?? "";
    document.getElementById("ipt_email").value = items.email_proprio ?? "";
    document.getElementById("ipt_rue").value = `${items.num_rue || ""} ${items.rue || ""}`.trim();
    document.getElementById("ipt_complement").value = items.complement ?? "";
    document.getElementById("ipt_code_postal").value = items.code_postal ?? "";
    document.getElementById("ipt_ville").value = items.nom_ville ?? "";
    document.getElementById("ipt_num_permis").value = items.num_permis ?? "";

    const tag_fld_categorie = document.getElementById("tag_fld_categorie");
    tag_fld_categorie.innerHTML = "";
    const categories = items.liste_categorie || [];
    if (categories.length === 0) {
        tag_fld_categorie.textContent = "Aucune catégorie enregistrée";
        return;
    }
    categories.forEach(function(categorie) {
        const tag = document.createElement("span");
        tag.className = "tag is-info";
        tag.textContent = categorie;
        tag_fld_categorie.appendChild(tag);
    });
}

function MAJDocuments(documents) {
    const conteneur = document.getElementById("tag_liste_documents");
    conteneur.innerHTML = "";
    document.getElementById("tag_documents_vides").classList.toggle("is-hidden", documents.length > 0);
    const libelles = {
        cni: "Carte d'identité",
        permis: "Permis de conduire",
        photo: "Photo d'identité"
    };
    documents.forEach(function(document_proprio, index) {
        const lien = document.createElement("a");
        lien.id = `btn_document_${document_proprio.type_document}_${index}`;
        lien.className = "button is-link";
        lien.href = document_proprio.url;
        lien.target = "_blank";
        lien.rel = "noopener";
        lien.textContent = `${libelles[document_proprio.type_document] || "Document"} : ${document_proprio.nom_fichier}`;
        conteneur.appendChild(lien);
    });
}
