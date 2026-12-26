// 1. FETCH

async function chargerProprietaires() {
    try {
        const response = await fetch("/liste/proprietaire");
        const data = await response.json();
        if (!response.ok) {
            throw new Error(data.message || `Erreur HTTP ${response.status}`);
        }
        MAJTableauProprietaires(data);
    } catch (error) {
        console.error("Erreur lors du chargement des propriétaires :", error);
        const tag_erreur = document.getElementById("tag_erreur_chargement");
        tag_erreur.textContent = "Impossible de charger la liste des propriétaires.";
        tag_erreur.classList.remove("is-hidden");
    }
}

// 2. LECTEURS D'ÉVÈNEMENT HTML

document.addEventListener("DOMContentLoaded", () => {
    chargerProprietaires();
    document.getElementById("tab_liste_pax").addEventListener("click", (event) => {
        const ligne = event.target.closest("tr[data-id-proprio]");
        if (!ligne) return;
        const id_proprio = ligne.dataset.idProprio;
        window.location.href = `/pageInfoPax?valeur=${encodeURIComponent(id_proprio)}`;
    });
});

// 3. GESTION DES INTERVENTIONS UTILISATEUR

// 4. CONTRÔLE DES DONNÉES UTILISATEUR

// 5. ENVOI DES DONNÉES UTILISATEUR

// 6. FONCTIONS

function MAJTableauProprietaires(proprietaires) {
    const contenu = document.getElementById("tab_liste_pax");
    contenu.innerHTML = "";
    document.getElementById("tag_liste_vide").classList.toggle("is-hidden", proprietaires.length > 0);

    proprietaires.forEach(function(items) {
        const ligne = document.createElement("tr");
        ligne.dataset.idProprio = items.id_proprio;
        const valeurs = [
            items.id_proprio,
            items.nom_proprio,
            items.prenom_proprio,
            items.telephone_proprio,
            items.email_proprio
        ];
        valeurs.forEach(function(valeur) {
            const cellule = document.createElement("td");
            cellule.textContent = valeur ?? "";
            ligne.appendChild(cellule);
        });
        contenu.appendChild(ligne);
    });
}
