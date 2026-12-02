# Projet 2 · (Team Maniak - Cinémaniak)

Projet de groupe de la Wild Code School, réalisé par Pierre, Clémence, Sébastien, Jordan et Noah.

Nous répondons à un appel à projets du CNC pour ouvrir un cinéma à Angers. Notre public, ce sont les étudiants et les jeunes de 18 à 30 ans. Notre catalogue rassemble des films cultes sortis depuis 1970, en action, aventure, science-fiction, thriller, horreur, guerre et comédie.

Pour aider nos spectateurs à choisir, nous construisons un **moteur de recommandation** : à partir d'un film qu'ils aiment, il leur propose des films qui lui ressemblent.

## Nos données

Nous utilisons deux sources publiques :

- **IMDb** : les fiches des films (titre, année, durée, genres), les notes, les titres dans chaque pays, les réalisateurs et les acteurs. Nos notebooks lisent ces fichiers directement en ligne.
- **TMDB** : la langue originale, les affiches et les mots-clés des films. Le lien entre les deux bases se fait par l'identifiant IMDb.

## Les notebooks

Ils sont à lancer dans cet ordre : chacun repart du fichier enregistré par le précédent.

### 1. preparation_donnees : sélectionner les films

Nous partons de tous les titres IMDb (presque 13 millions) et nous appliquons nos critères un par un, comme un entonnoir :

- des films de cinéma, sortis depuis 1970, d'au moins une heure, sans films pour adultes ;
- des films connus : au moins 10 000 votes, ou 2 000 pour les films en langue originale française ;
- des films bien notés : 6/10 ou plus, sauf les films vus par plus de 100 000 personnes ;
- des films d'au moins un de nos 7 genres, sauf les incontournables (plus de 500 000 votes).

Nous obtenons **7 310 films**, dont 97 % se retrouvent dans TMDB.

Résultats : `data/films_filtres.csv` (les films) et `data/bilan_filtres.csv` (le nombre de films restants après chaque filtre).

### 2. titres_francais : afficher les films en français

Nous ajoutons à chaque film son titre français (fichier IMDb `title.akas`), sa langue originale et son affiche (TMDB). Nous gardons les films qui ont un titre français, ou une affiche et une langue originale anglaise : le titre original reste alors compréhensible.

Nous obtenons **6 942 films**. Résultat : `data/films_selection.csv`.

### 3. moteur_recommandation : construire le moteur

Nous transformons chaque film en une ligne de nombres, puis nous cherchons ses plus proches voisins (algorithme des k plus proches voisins, distance cosinus). Nous avons construit le moteur version par version, en le testant à chaque étape sur huit films connus (Alien, Taxi, Toy Story, La Communauté de l'anneau, Matrix, Intouchables, Amélie, Mission Cléopâtre).

Le moteur retenu combine plusieurs blocs, chacun avec son poids :

| Bloc | Contenu | Poids |
|---|---|---|
| Genres | les 21 genres IMDb, codés 0 ou 1 | 0,7 |
| Chiffres | année, note et popularité (logarithme des votes), ramenées entre 0 et 1 | 0,7 |
| Durée | testée puis écartée : elle changeait peu les résultats | 0 |
| Mots-clés | mots-clés TMDB, pondérés par TF-IDF (un mot rare compte plus qu'un mot fréquent) | 1 |
| Langue | langue originale du film | 0,8 |
| Réalisateurs | réalisateurs, pondérés par TF-IDF | 0,4 |
| Acteurs | les 4 premières têtes d'affiche, pondérées par TF-IDF | 0,7 |

Le poids indique l'importance de chaque bloc dans la comparaison : plus il est élevé, plus deux films qui se ressemblent sur ce bloc seront considérés comme proches. Nous avons réglé ces poids à la main, en testant plusieurs valeurs sur nos huit films tests.

Résultat : `data/films_prepares.csv`, le catalogue prêt pour le moteur.

### 4. moteur_recommandation_corrigé : version relue

Le même notebook, avec quelques corrections : textes mis à jour, même nombre de voisins pour tous les modèles, et le film de départ toujours retiré de ses propres recommandations.

## Pour lancer les notebooks chez nous

Nous clonons le dépôt puis nous ouvrons le dossier dans VS Code. Dans le terminal, nous tapons ces lignes une par une :

    python -m venv .venv
    source .venv/Scripts/activate
    pip install pandas numpy scikit-learn jupyter

Le fichier TMDB est trop lourd pour GitHub. Nous récupérons `TMDB_movie_dataset_v11.csv` sur le Drive de la formatrice et nous le rangeons dans le dossier `data`.

Attention : les fichiers IMDb sont mis à jour chaque jour. D'une exécution à l'autre, les nombres de films peuvent donc légèrement changer.

## Contenu du dépôt

    data/         les fichiers CSV produits par les notebooks
    notebooks/    les quatre notebooks décrits plus haut

L'application Streamlit et le script `reco.py`, qui reprennent le moteur retenu, sont sur la branche `main`.
