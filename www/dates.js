function dateFRValide(valeur) {
    const parties = String(valeur ?? "").split("/");
    if (parties.length !== 3 || !/^\d{2}$/.test(parties[0]) || !/^\d{2}$/.test(parties[1]) || !/^\d{4}$/.test(parties[2])) {
        return false;
    }

    const jour = Number(parties[0]);
    const mois = Number(parties[1]);
    const annee = Number(parties[2]);
    if (annee < 1) {
        return false;
    }
    const date = new Date(Date.UTC(annee, mois - 1, jour));
    if (annee >= 0 && annee < 100) {
        date.setUTCFullYear(annee);
    }
    return date.getUTCFullYear() === annee && date.getUTCMonth() === mois - 1 && date.getUTCDate() === jour;
}

function formatDateFR(valeur) {
    if (valeur === null || valeur === undefined || String(valeur).trim() === "") {
        return "";
    }

    const texte = String(valeur).trim();
    const iso = /^(\d{4})-(\d{1,2})-(\d{1,2})$/.exec(texte);
    const fr = /^(\d{1,2})([/-])(\d{1,2})\2(\d{4})$/.exec(texte);
    let resultat = "";

    if (iso) {
        resultat = `${iso[3].padStart(2, "0")}/${iso[2].padStart(2, "0")}/${iso[1]}`;
    } else if (fr) {
        resultat = `${fr[1].padStart(2, "0")}/${fr[3].padStart(2, "0")}/${fr[4]}`;
    }

    return dateFRValide(resultat) ? resultat : "";
}

function formatDateISO(valeur) {
    const dateFR = formatDateFR(valeur);
    if (!dateFR) {
        return null;
    }
    const parties = dateFR.split("/");
    return `${parties[2]}-${parties[1]}-${parties[0]}`;
}

function formaterChampDate(champ) {
    const chiffres = champ.value.replace(/\D/g, "").slice(0, 8);
    if (chiffres.length > 4) {
        champ.value = `${chiffres.slice(0, 2)}/${chiffres.slice(2, 4)}/${chiffres.slice(4)}`;
    } else if (chiffres.length > 2) {
        champ.value = `${chiffres.slice(0, 2)}/${chiffres.slice(2)}`;
    } else {
        champ.value = chiffres;
    }
}

function dateDuJourFR(date = new Date()) {
    const jour = String(date.getDate()).padStart(2, "0");
    const mois = String(date.getMonth() + 1).padStart(2, "0");
    return `${jour}/${mois}/${date.getFullYear()}`;
}

function initialiserChampDate(idChamp) {
    const champ = document.getElementById(idChamp);
    if (!champ) return;
    champ.value = dateDuJourFR();
    champ.addEventListener("input", function(event) {
        formaterChampDate(event.target);
    });
}

function dateVersObjetLocal(valeur) {
    const dateFR = formatDateFR(valeur);
    if (!dateFR) {
        return null;
    }
    const parties = dateFR.split("/").map(Number);
    return new Date(parties[2], parties[1] - 1, parties[0]);
}
