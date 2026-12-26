# Règles HTML et JavaScript du projet gestion de flotte

*Ce fichier enregistre les règles de formatage à respecter dans tous les scripts JavaScript et toutes les pages HTML du dossier `www/`. Toute modification de code doit se conformer à ces règles.*

---

## 1. Préfixes des id des éléments gérés par une page

Dans chaque page HTML (`www/templates/`) et chaque script JavaScript (`www/`), **l'`id` de tout élément utile à la gestion de la page** (élément lu, modifié ou écouté en JavaScript, y compris les éléments créés dynamiquement) **doit commencer par le préfixe correspondant à son type** :

| Préfixe | Type d'élément HTML | Exemples |
| :---- | :---- | :---- |
| `btn_` | bouton (`<button>`, `<a class="button">`) | `btn_enregistrer`, `btn_reset` |
| `tab_` | table et son contenu (`<table>`, `<tbody>`) | `tab_vehicule`, `tab_body_pleins` |
| `tag_` | tout autre élément HTML générique (`<div>`, `<h1>`, `<p>`, `<section>`, `<canvas>`, popup/modal…) | `tag_titre_carte_grise`, `tag_pup_marque`, `tag_en_tete` |
| `ipt_` | champ de saisie (`<input>`, y compris `type="file"`) | `ipt_nom`, `ipt_file_csv` |
| `txa_` | zone de texte (`<textarea>`, ou `<input>` stylé en textarea) | `txa_cout`, `txa_observation_ct` |
| `slt_` | liste déroulante (`<select>`) | `slt_marque`, `slt_table_import` |
| `ckb_` | case à cocher (`<input type="checkbox">`) | `ckb_categorie` |
| `rdo_` | bouton radio (`<input type="radio">`) | `rdo_categorie`, `rdo_` + nom de la catégorie (créé dynamiquement) |

**Règles complémentaires :**

- Le préfixe est suivi d'un underscore puis du nom en snake_case : `btn_enregistrer`, `tab_liste_vhl`, `tag_pup_ville`.
- Un `id` ne contient **jamais d'espace** (un seul identifiant par attribut `id` ; les classes CSS vont dans l'attribut `class`).
- La règle s'applique aussi bien dans le HTML (`id="btn_..."`) que dans le JavaScript (`getElementById('btn_...')`, `querySelector('#btn_...')`, `element.id = "rdo_..."`).
- Les id déjà conformes (`btn_`, `tab_`, `tag_`, `ipt_`, `txa_`, `slt_`, `ckb_`, `rdo_`) ne sont pas modifiés.

&nbsp;

---

## 2. Ordre des parties dans chaque fichier JavaScript

Chaque script JavaScript du dossier `www/` doit être organisé en **6 parties, toujours dans cet ordre précis**, repérées par un bandeau commentaire :

| Ordre | Bandeau | Contenu |
| :---- | :---- | :---- |
| 1 | `// 1. FETCH` | tous les appels `fetch` (réception des données au chargement de la page) |
| 2 | `// 2. LECTEURS D'ÉVÈNEMENT HTML` | mise en place des lecteurs d'évènement HTML (`DOMContentLoaded`, `addEventListener`) |
| 3 | `// 3. GESTION DES INTERVENTIONS UTILISATEUR` | gestion des interventions de l'utilisateur (fonctions appelées lors d'une action : ouvrir/fermer une popup, changer d'onglet, afficher le formulaire correspondant au choix…) |
| 4 | `// 4. CONTRÔLE DES DONNÉES UTILISATEUR` | contrôle des données saisies par l'utilisateur (champs obligatoires, formats, cohérence) |
| 5 | `// 5. ENVOI DES DONNÉES UTILISATEUR` | envoi des données utilisateur au serveur (fonctions contenant les `fetch` en POST) |
| 6 | `// 6. FONCTIONS` | toutes les autres fonctions (mise à jour de l'affichage, helpers…) |

- Une partie peut être vide, mais le bandeau doit être présent pour garder l'ordre visible.
- Ne pas modifier la logique du code lors du réordonnancement : on déplace les blocs tels quels.

&nbsp;

---

## 3. Titre de chaque box

Le titre de chaque `box` du projet doit être un `h2` portant les classes `title is-4 tag_titre_categorie`. La classe commune `tag_titre_categorie` centralise le style dans `www/voiture.css` :

```html
<h2 class="title is-4 tag_titre_categorie">Titre de la box</h2>
```

&nbsp;

---

## 4. Format des dates

Dans les pages HTML, les saisies utilisateur et les réponses JSON, toutes les dates sont affichées au format `JJ/MM/AAAA`. Les conversions sont mutualisées dans `www/dates.js` et `DB/dates.py`.

Le stockage SQLite conserve le format `AAAA-MM-JJ` afin de préserver les tris et les fonctions de date SQL. Les routes Flask convertissent les dates reçues vers ce format de stockage.

&nbsp;

---

## Règles suivantes

*(à compléter au fur et à mesure)*
