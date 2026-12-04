# Récupère les résumés des films en français sur TMDB
# On lance ce script une seule fois : il crée data/films_tmdb_fr.csv
import pandas as pd
import requests
from concurrent.futures import ThreadPoolExecutor

cle = input("Colle ta clé TMDB puis Entrée : ").strip()

# Clé courte = clé API, clé longue = jeton de lecture
if len(cle) > 40:
    entetes = {"Authorization": "Bearer " + cle}
    params = {"external_source": "imdb_id", "language": "fr-FR"}
else:
    entetes = {}
    params = {"external_source": "imdb_id", "language": "fr-FR", "api_key": cle}

films = pd.read_csv("data/films_selection.csv")
ids = films["tconst"].tolist()
print(len(ids), "films à traiter")


def resume_fr(tconst):
    # On cherche le film avec son identifiant IMDb
    try:
        r = requests.get("https://api.themoviedb.org/3/find/" + tconst, params=params, headers=entetes, timeout=15)
        if r.status_code == 401:
            return tconst, "CLE_INVALIDE"
        resultats = r.json().get("movie_results", [])
        if resultats and resultats[0].get("overview"):
            return tconst, resultats[0]["overview"]
    except Exception:
        pass
    return tconst, None


# On teste la clé sur un seul film avant de tout lancer
if resume_fr("tt1375666")[1] == "CLE_INVALIDE":
    print("La clé ne marche pas, vérifie-la")
    raise SystemExit

# 10 demandes en même temps pour aller plus vite
with ThreadPoolExecutor(10) as pool:
    lignes = list(pool.map(resume_fr, ids))

resultat = pd.DataFrame(lignes, columns=["tconst", "overview_fr"]).dropna()
resultat.to_csv("data/films_tmdb_fr.csv", index=False)
print(len(resultat), "résumés en français trouvés sur", len(ids))
