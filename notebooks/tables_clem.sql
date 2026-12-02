### création des tables de faits, dimensions et ponts
CREATE TABLE fact_films (
	tconst VARCHAR(15) PRIMARY KEY,
    start_year INT,
    budget BIGINT,
    revenue BIGINT,
    runtime INT,
    popularity DOUBLE,
    average_rating FLOAT,
    num_votes BIGINT,
    vote_average FLOAT,
    vote_count INT,
    INDEX idx_year (start_year)
);

CREATE TABLE dim_films (
	tconst VARCHAR(15) PRIMARY KEY,
    title VARCHAR(500),
    primary_title VARCHAR(500),
    original_title VARCHAR(500),
    original_language VARCHAR(10),
    keywords TEXT
);

CREATE TABLE dim_temps (
	annee INT PRIMARY KEY,
    decennie VARCHAR(20)
);

CREATE TABLE bridge_film_genre (
	tconst VARCHAR(15),
    genre VARCHAR(50),
    PRIMARY KEY (tconst, genre),
    INDEX idx_genre (genre)
);

CREATE TABLE dim_genres (
	genre VARCHAR(50) PRIMARY KEY
);

CREATE TABLE dim_intervenants (
	nconst VARCHAR(15) PRIMARY KEY,
    primary_name VARCHAR(255),
    known_for_titles TEXT
);

CREATE TABLE bridge_film_intervenant (
	tconst VARCHAR(15),
    nconst VARCHAR(15),
    category VARCHAR(50),
    PRIMARY KEY (tconst, nconst, category),
    INDEX idx_nconst (nconst)
);

### Remplissage des tables

INSERT INTO fact_films
SELECT DISTINCT
	tconst,
    cast(startYear AS SIGNED),
    nullif(cast(budget AS SIGNED), 0),
    nullif(cast(revenue AS SIGNED), 0),
    nullif(cast(runtime AS SIGNED), 0),
    popularity,
    averageRating AS average_rating,
    numVotes AS num_votes,
    vote_average,
    cast(vote_count AS SIGNED)
FROM donnees_films
WHERE tconst IS NOT NULL;

INSERT INTO dim_films
SELECT DISTINCT
	tconst,
    title,
    primaryTitle AS primary_title,
    original_title,
    original_language,
    keywords
FROM donnees_films
WHERE tconst IS NOT NULL;

INSERT INTO dim_temps
SELECT DISTINCT
	start_year AS annee,
    concat(floor(start_year / 10) * 10, 's') AS decennie
FROM fact_films
WHERE start_year IS NOT NULL
ORDER BY annee;

INSERT INTO bridge_film_genre (tconst, genre)
SELECT DISTINCT
	tconst,
    trim(j.genre) AS genre
FROM donnees_films f
JOIN JSON_TABLE(
	concat('["', REPLACE(f.genres, ',', '","'), '"]'),
    '$[*]' COLUMNS (genre VARCHAR(50) PATH '$')
) j
WHERE f.genres IS NOT NULL AND f.genres <> '';

INSERT INTO dim_genres
SELECT DISTINCT genre
FROM bridge_film_genre
ORDER BY genre;

INSERT INTO dim_intervenants
SELECT
	nconst,
    max(primaryName) AS primary_name,
    max(knownForTitles) AS known_for_titles
FROM donnees_intervenants
WHERE nconst IS NOT NULL
GROUP BY nconst;

INSERT INTO bridge_film_intervenant
SELECT DISTINCT
	i.tconst,
    i.nconst,
    i.category
FROM donnees_intervenants i
INNER JOIN fact_films f ON i.tconst = f.tconst
WHERE i.nconst IS NOT NULL;