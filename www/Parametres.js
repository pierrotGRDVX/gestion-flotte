
// 1. FETCH

async function chargerLogoEntreprise() {
    try {
        const reponse = await fetch('/api/parametres/logoEntreprise');
        const donnees = await reponse.json();
        if (donnees.status === 'success' && donnees.url) {
            afficherApercuLogo(donnees.url + '?t=' + Date.now(), 'Logo actuellement enregistré');
        }
    } catch (error) {
        console.error('Erreur lors du chargement du logo :', error);
    }
}

async function chargerInformationsEntreprise() {
    try {
        const reponse = await fetch('/api/parametres/informationsEntreprise');
        const resultat = await reponse.json();
        if (resultat.status !== 'success') return;
        const champs = {
            nom: 'ipt_nom_entreprise',
            devise: 'slt_devise_entreprise',
            telephone: 'ipt_telephone_entreprise',
            email: 'ipt_email_entreprise',
            rue: 'ipt_rue_entreprise',
            ville: 'ipt_ville_entreprise',
            code_postal: 'ipt_code_postal_entreprise'
        };
        for (const [champ, id] of Object.entries(champs)) {
            document.getElementById(id).value = resultat.donnees[champ] || (champ === 'devise' ? 'EUR' : '');
        }
    } catch (error) {
        console.error('Erreur lors du chargement des informations de l’entreprise :', error);
    }
}


// 2. LECTEURS D'ÉVÈNEMENT HTML

//lecteurs devenements

document.addEventListener('DOMContentLoaded', () => {
    //titre et sous-titre de la page
    document.getElementById("tag_base_title").textContent = "Paramètres";
    document.getElementById("tag_base_subtitle").textContent = "Administration de la plateforme";

    document.querySelectorAll('#tag_onglets_parametres li[data-tab]').forEach((onglet) => {
        onglet.addEventListener('click', (event) => {
            event.preventDefault();
            changerOngletParametres(onglet);
        });
    });

    document.getElementById('ipt_logo_entreprise').addEventListener('change', (event) => {
        afficherLogoEntreprise(event.target.files[0]);
    });

    document.getElementById('btn_televerser_logo').addEventListener('click', televerserLogoEntreprise);

    document.getElementById('tag_formulaire_entreprise').addEventListener('submit', (event) => {
        event.preventDefault();
        enregistrerInformationsEntreprise();
    });

    //lecture du bouton remise a zero de la base de donnees
    document.getElementById("btn_reset").addEventListener('click', async () => {
        if (!confirm("Attention : toutes les données vont être effacées. Continuer ?")) return;
        const reponse = await fetch('/razBDD');
        afficherMessage(reponse);
    });

    //lecture du bouton insertion des donnees factices
    document.getElementById("btn_insert_donnees").addEventListener('click', async () => {
        const reponse = await fetch('/api/parametres/injecterDonneesFactices', { method: 'POST' });
        afficherMessage(reponse);
        chargerTables();
    });

    //lecture du bouton export CSV
    document.getElementById("btn_export_csv").addEventListener('click', () => {
        const table = document.getElementById("slt_table_export").value;
        if (table) window.location = '/api/parametres/exportCSV/' + table;
    });

    //lecture du bouton import CSV (ouvre le selecteur de fichier)
    document.getElementById("btn_import_csv").addEventListener('click', () => {
        document.getElementById("ipt_file_csv").click();
    });

    //lecture du fichier CSV choisi puis envoi vers le serveur
    document.getElementById("ipt_file_csv").addEventListener('change', async (event) => {
        const table = document.getElementById("slt_table_import").value;
        const fichier = event.target.files[0];
        if (!table || !fichier) return;
        const formData = new FormData();
        formData.append('fichier', fichier);
        const reponse = await fetch('/api/parametres/importCSV/' + table, { method: 'POST', body: formData });
        afficherMessage(reponse);
        event.target.value = '';
    });

    //lecture du bouton ajout d'une categorie
    document.getElementById("btn_cat_autre").addEventListener('click', async () => {
        const categorie = document.getElementById("ipt_new_categorie").value.trim();
        if (!categorie) return;
        const reponse = await fetch('/nouvelle/categorie', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ categorie: categorie })
        });
        afficherMessage(reponse);
        document.getElementById("ipt_new_categorie").value = '';
    });

    //jeu de categories conforme au code de la route francais
    document.getElementById("btn_cat_route").addEventListener('click', () => {
        const liste = ["AM", "A1", "A2", "A", "B", "BE", "C1", "C", "CE", "D1", "D", "DE"];
        appliquerJeuCategories(liste, "Remplacer la liste par les catégories du code de la route ?");
    });

    //jeu de categories simplifiees (vue flotte)
    document.getElementById("btn_cat_simplifie").addEventListener('click', () => {
        const liste = ["Moto", "VL", "PL", "TC"];
        appliquerJeuCategories(liste, "Remplacer la liste par les catégories simplifiées ?");
    });

    //jeu de categories saisi par l'utilisateur
    document.getElementById("btn_cat_autre").addEventListener('click', async () => {
        const saisie = prompt("Entrez les catégories souhaitées, séparées par des virgules :", "");
        if (!saisie) return;
        const liste = saisie.split(',').map(c => c.trim()).filter(c => c !== "");
        if (liste.length === 0) return;
        appliquerJeuCategories(liste, null);
    });

    //chargement initial
    chargerTables();
    chargerInformationsEntreprise();
    chargerLogoEntreprise();
});


// 3. GESTION DES INTERVENTIONS UTILISATEUR

function changerOngletParametres(ongletSelectionne) {
    document.querySelectorAll('#tag_onglets_parametres li[data-tab]').forEach((onglet) => {
        const estActif = onglet === ongletSelectionne;
        onglet.classList.toggle('is-active', estActif);
        onglet.querySelector('a').setAttribute('aria-selected', String(estActif));
    });

    document.querySelectorAll('#tag_contenu_parametres > .tab-content').forEach((contenu) => {
        contenu.style.display = contenu.id === ongletSelectionne.dataset.tab ? 'block' : 'none';
    });
}

function afficherLogoEntreprise(fichier) {
    const conteneurApercu = document.getElementById('tag_conteneur_apercu_logo');
    const apercu = document.getElementById('tag_apercu_logo_entreprise');
    const nomFichier = document.getElementById('tag_nom_fichier_logo');

    if (!fichier) {
        conteneurApercu.hidden = true;
        apercu.removeAttribute('src');
        nomFichier.textContent = 'Aucun fichier sélectionné';
        return;
    }

    const lecteur = new FileReader();
    lecteur.onload = () => {
        afficherApercuLogo(lecteur.result, fichier.name);
    };
    lecteur.readAsDataURL(fichier);
}

// 4. CONTRÔLE DES DONNÉES UTILISATEUR

function validerFichierLogo(fichier) {
    if (!fichier) {
        afficherMessageParametres('Veuillez choisir une image de logo.', false);
        return false;
    }
    if (fichier.size > 2 * 1024 * 1024) {
        afficherMessageParametres('Le logo ne doit pas dépasser 2 Mo.', false);
        return false;
    }
    return true;
}

function validerInformationsEntreprise(donnees) {
    if (donnees.telephone && !/^\+?[0-9 .()\/-]{5,20}$/.test(donnees.telephone)) {
        afficherMessageParametres('Veuillez saisir un numéro de téléphone valide.', false);
        return false;
    }
    if (donnees.email && !/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(donnees.email)) {
        afficherMessageParametres('Veuillez saisir une adresse mail valide.', false);
        return false;
    }
    return true;
}

// 5. ENVOI DES DONNÉES UTILISATEUR

async function enregistrerInformationsEntreprise() {
    const donnees = {
        nom: document.getElementById('ipt_nom_entreprise').value.trim(),
        devise: document.getElementById('slt_devise_entreprise').value,
        telephone: document.getElementById('ipt_telephone_entreprise').value.trim(),
        email: document.getElementById('ipt_email_entreprise').value.trim(),
        rue: document.getElementById('ipt_rue_entreprise').value.trim(),
        ville: document.getElementById('ipt_ville_entreprise').value.trim(),
        code_postal: document.getElementById('ipt_code_postal_entreprise').value.trim()
    };
    if (!validerInformationsEntreprise(donnees)) return;

    const bouton = document.getElementById('btn_enregistrer_entreprise');
    bouton.disabled = true;
    try {
        const reponse = await fetch('/api/parametres/informationsEntreprise', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(donnees)
        });
        await afficherMessage(reponse);
    } catch (error) {
        console.error('Erreur lors de l’enregistrement des informations de l’entreprise :', error);
        afficherMessageParametres('Les informations de l’entreprise n’ont pas pu être enregistrées.', false);
    } finally {
        bouton.disabled = false;
    }
}

async function televerserLogoEntreprise() {
    const champFichier = document.getElementById('ipt_logo_entreprise');
    const fichier = champFichier.files[0];
    if (!validerFichierLogo(fichier)) return;

    const bouton = document.getElementById('btn_televerser_logo');
    const formData = new FormData();
    formData.append('fichier', fichier);
    bouton.disabled = true;

    try {
        const reponse = await fetch('/api/parametres/logoEntreprise', { method: 'POST', body: formData });
        const donnees = await afficherMessage(reponse);
        if (donnees.status === 'success') {
            afficherApercuLogo(donnees.url + '?t=' + Date.now(), fichier.name);
            champFichier.value = '';
        }
    } catch (error) {
        console.error('Erreur lors du téléversement du logo :', error);
        afficherMessageParametres('Le logo n’a pas pu être téléversé.', false);
    } finally {
        bouton.disabled = false;
    }
}

//envoie la nouvelle liste de categories au serveur
async function appliquerJeuCategories(liste, confirmation) {
    if (confirmation && !confirm(confirmation)) return;
    const reponse = await fetch('/api/parametres/razCategories', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ categories: liste })
    });
    afficherMessage(reponse);
}



// 6. FONCTIONS

//maj des elements HTML

//affiche les tables dans les deux listes deroulantes
async function chargerTables() {
    const reponse = await fetch('/api/parametres/listeTables');
    const donnees = await reponse.json();
    if (donnees.status !== 'success') return;
    for (const selectId of ["slt_table_export", "slt_table_import"]) {
        const select = document.getElementById(selectId);
        select.innerHTML = '';
        for (const table of donnees.tables) {
            const option = document.createElement('option');
            option.value = table;
            option.textContent = table;
            select.appendChild(option);
        }
    }
}

function afficherApercuLogo(source, nomFichier) {
    const conteneurApercu = document.getElementById('tag_conteneur_apercu_logo');
    const apercu = document.getElementById('tag_apercu_logo_entreprise');
    apercu.src = source;
    conteneurApercu.hidden = false;
    document.getElementById('tag_nom_fichier_logo').textContent = nomFichier;
}

function afficherMessageParametres(texte, succes) {
    const message = document.getElementById('tag_message_parametres');
    message.textContent = succes ? '✔ ' + texte : '✘ Erreur : ' + texte;
    message.style.color = succes ? 'green' : 'red';
}

//affiche le message retourne par le serveur
async function afficherMessage(reponse) {
    const donnees = await reponse.json();
    afficherMessageParametres(donnees.message, donnees.status === 'success');
    return donnees;
}


