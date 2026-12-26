const urlParams = new URLSearchParams(window.location.search);
const immat = urlParams.get("valeur");
let vehicule = [];
let change_etat = [];

console.log("immatriculation", immat)
const Save = document.getElementById('btn_enregistrer');


const data = {
    immatriculation: immat
    };
console.log('données a envoyer',data)


// 1. FETCH

fetch(`/info/vehicule/${encodeURIComponent(immat)}`)
  .then(response => {
    if (!response.ok) {
        throw new Error(`Erreur HTTP! statut: ${response.status}`);
    }
    return response.json();
  })
  .then(data => {
      console.log("Chargement infos véhicule lancé", data);
      MAJInput(data);
  })
  .catch(error => {
      console.error("Erreur lors de la requête:", error);
  });

fetch(`/distance/conso/${encodeURIComponent(immat)}`)
  .then(response => {
    if (!response.ok) {
        throw new Error(`Erreur HTTP! statut: ${response.status}`);
    }
    return response.json();
  })
  .then(data => {
      console.log("Chargement distances/consommations lancé", data);
      MAJDistanceConso(data);
  })
  .catch(error => {
      console.error("Erreur lors du chargement des distances/consommations:", error);
      document.getElementById('tag_erreur_conso').textContent = "Impossible de charger les distances et consommations.";
  });

fetch(`/liste/intervention/${encodeURIComponent(immat)}`)
  .then(response => response.json())
  .then(data => {
      console.log("Chargement interventions lancé", data);
      MAJTableauInterventions(data);
      MAJGraphiquePleins(data);
  })
  .catch(error => {
      console.error("Erreur lors de la requête:", error);
  });




// 2. LECTEURS D'ÉVÈNEMENT HTML

document.addEventListener('DOMContentLoaded', () => {

  // Gestion des onglets
  document.querySelectorAll('.tabs li[data-tab]').forEach(function(onglet){
    onglet.addEventListener('click', function(){
      document.querySelectorAll('.tabs li').forEach(function(li){ li.classList.remove('is-active'); });
      onglet.classList.add('is-active');
      document.querySelectorAll('.tab-content').forEach(function(contenu){ contenu.style.display = 'none'; });
      document.getElementById(onglet.dataset.tab).style.display = 'block';
    });
  });

  // Ouvrir le pop up Energie
  document.getElementById('btn_pup_etat').addEventListener('click', async () => {
      tag_pup_etat.classList.add('is-active');
      });
  // Fermer le pop up energie
  document.getElementById('btn_pup_etat_close').addEventListener('click', () => {
      tag_pup_etat.classList.remove('is-active');
      });
  // Fermer la popup Energie en cliquant à l'extérieur
  document.getElementById('tag_pup_etat').querySelector('.modal-background').addEventListener('click', () => {
      tag_pup_etat.classList.remove('is-active');
      });

  document.getElementById('btn_ok').addEventListener('click', async () => {
    change_etat = "en_service";
    SaveChangementEtat();
  });
  document.getElementById('btn_ed').addEventListener('click', async () => {
    change_etat = "endommagé";
    SaveChangementEtat();
  });
  document.getElementById('btn_nr').addEventListener('click', async () => {
    change_etat = "non_roulant";
    SaveChangementEtat();
  });
  });


// 3. GESTION DES INTERVENTIONS UTILISATEUR

// 4. CONTRÔLE DES DONNÉES UTILISATEUR

// 5. ENVOI DES DONNÉES UTILISATEUR

function SaveChangementEtat(){
      const data = {
        etat: change_etat,
        immat: immat
        };
    console.log('changement d etat', data)

    fetch('/cars/state', {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json',
        },
        body: JSON.stringify(data),
        });
    window.location.reload();
}

// 6. FONCTIONS

//met a jour le tag CT selon la date et le resultat du dernier controle technique
function MAJTagCT(dateCtValeur, resultatCt){
    const tag = document.getElementById('tag_ct');
    if (!tag) return;
    let classe = "is-success";
    let texte = "";
    let icone = '<i class="fas fa-check-square"></i>';
    const dateCt = dateVersObjetLocal(dateCtValeur);

    if (dateCt && resultatCt) {
        const maintenant = new Date();
        maintenant.setHours(0, 0, 0, 0);
        const ilY2Ans = new Date(maintenant);
        ilY2Ans.setFullYear(ilY2Ans.getFullYear() - 2);
        const dans2Mois = new Date(maintenant);
        dans2Mois.setMonth(dans2Mois.getMonth() + 2);

        if (resultatCt === "refuse") {
            classe = "is-danger";
            texte = "CT refusé";
            icone = '<i class="fas fa-ban"></i>';
        } else if (resultatCt === "reporte") {
            classe = "is-warning";
            texte = "CT à repasser";
            icone = '<i class="fas fa-exclamation-triangle"></i>';
        } else if (dateCt < ilY2Ans) {
            classe = "is-danger";
            texte = "CT dépassé";
            icone = '<i class="fas fa-ban"></i>';
        } else if (dateCt < dans2Mois) {
            classe = "is-warning";
            texte = "CT bientôt expiré";
            icone = '<i class="fas fa-exclamation-triangle"></i>';
        }
    }

    tag.className = "tag " + classe;
    tag.innerHTML = '<span class="icon">' + icone + '</span>' + texte;
}

function formatNombre(valeur){
      if (valeur === null || valeur === undefined || valeur === "") return "—";
      const nombre = Number(valeur);
      if (!Number.isFinite(nombre)) return "—";
      return nombre.toLocaleString("fr-FR", { maximumFractionDigits: 2 });
    }

function formatMesure(valeur, unite){
      const nombre = formatNombre(valeur);
      return nombre === "—" ? nombre : nombre + " " + unite;
    }

function MAJDistanceConso(d){
      const uniteEnergie = d.unite_energie || "L";
      const uniteConsommation = d.unite_consommation || uniteEnergie + "/100 km";
      const lignes = [
        { id: "semaine", distance: d.distance_semaine, energie: d.energie_semaine, consommation: d.consommation_semaine, uniteDistance: "km", uniteEnergie: uniteEnergie },
        { id: "mois", distance: d.distance_mois, energie: d.energie_mois, consommation: d.consommation_mois, uniteDistance: "km", uniteEnergie: uniteEnergie },
        { id: "annee", distance: d.distance_annee, energie: d.energie_annee, consommation: d.consommation_annee, uniteDistance: "km", uniteEnergie: uniteEnergie },
        { id: "totale", distance: d.distance_totale, energie: d.energie_totale, consommation: d.consommation_totale, uniteDistance: "km", uniteEnergie: uniteEnergie },
        { id: "moyenne", distance: d.distance_moyenne_achat, energie: d.energie_moyenne_achat, consommation: d.consommation_moyenne_achat, uniteDistance: "km/mois", uniteEnergie: uniteEnergie + "/mois" }
      ];
      lignes.forEach(function(ligne){
        document.getElementById("tag_distance_" + ligne.id).textContent = formatMesure(ligne.distance, ligne.uniteDistance);
        document.getElementById("tag_energie_" + ligne.id).textContent = formatMesure(ligne.energie, ligne.uniteEnergie);
        document.getElementById("tag_consommation_" + ligne.id).textContent = formatMesure(ligne.consommation, uniteConsommation);
      });
      document.getElementById("tag_erreur_conso").textContent = "";
    }

function MAJInput(items){
      document.getElementById('ipt_immatriculation').value = items.immat;
      document.getElementById('ipt_marque').value = items.marque;
      document.getElementById('ipt_model').value = items.modele;
      document.getElementById('ipt_mise_en_circulation').value = formatDateFR(items.date_mec);
      document.getElementById('ipt_couleur').value = items.couleur;
      document.getElementById('ipt_kilometrage').value = items.kilometrage;
      document.getElementById('ipt_date_ct').value = formatDateFR(items.date_ct);
      MAJTagCT(items.date_ct, items.resultat_ct);
      document.getElementById('ipt_energie').value = items.energie;
      document.getElementById('ipt_prix').value = items.prix_achat;
      document.getElementById('ipt_categorie').value = items.categorie;
      document.getElementById('ipt_proprio').value = items.prenom_proprio ? items.prenom_proprio + " " + items.nom_proprio : "";
      const tag_fld_etat = document.getElementById('tag_fld_etat')
      tag_fld_etat.innerHTML = "";
      const conteneurHTML = document.createElement("button");
      if (items.etat === "en_service"){
        conteneurHTML.className = "button is-success"
        conteneurHTML.textContent = "en_service"
        tag_fld_etat.appendChild(conteneurHTML)};
      if (items.etat === "endommagé"){
        conteneurHTML.className = "button is-warning"
        conteneurHTML.textContent = "Endommagé"
        tag_fld_etat.appendChild(conteneurHTML)};
      if (items.etat === "non_roulant"){
        conteneurHTML.className = "button is-danger"
        conteneurHTML.textContent = "Non roulant"
        tag_fld_etat.appendChild(conteneurHTML)};
    };

function ligneTableau(valeurs){
      const tr = document.createElement("tr");
      valeurs.forEach(function(valeur){
        const td = document.createElement("td");
        td.textContent = (valeur === null || valeur === undefined) ? "" : valeur;
        tr.appendChild(td);
      });
      return tr;
    };

function MAJTableauInterventions(interventions){
      const tbodyPleins = document.getElementById('tab_body_pleins');
      const tbodyInter = document.getElementById('tab_body_interventions');
      tbodyPleins.innerHTML = "";
      tbodyInter.innerHTML = "";
      interventions.forEach(function(inter){
        if (inter.nom_intervention === "plein"){
          tbodyPleins.appendChild(ligneTableau([formatDateFR(inter.date), inter.kilometrage, inter.cout_inter, inter.prix_litre, inter.volume]));
        } else {
          tbodyInter.appendChild(ligneTableau([formatDateFR(inter.date), inter.nom_intervention, inter.kilometrage, inter.cout_inter, inter.observation]));
        }
      });
    };

function MAJGraphiquePleins(interventions){
      const canvas = document.getElementById('tag_graph_pleins');
      if (!canvas || typeof Chart === 'undefined') return;
      const pleins = interventions
        .filter(function(inter){ return inter.nom_intervention === "plein" && inter.kilometrage != null && inter.volume != null; })
        .sort(function(a, b){ return a.kilometrage - b.kilometrage; });
      new Chart(canvas.getContext('2d'), {
        type: 'scatter',
        data: {
          datasets: [{
            label: 'Volume (L)',
            data: pleins.map(function(p){ return { x: p.kilometrage, y: p.volume }; }),
            backgroundColor: 'rgba(0, 209, 178, 0.7)'
          }]
        },
        options: {
          responsive: true,
          scales: {
            x: { title: { display: true, text: 'Kilométrage (km)' } },
            y: { title: { display: true, text: 'Consommation (L)' }, beginAtZero: true }
          },
          plugins: { legend: { display: true } }
        }
      });
    };

