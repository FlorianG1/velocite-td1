-- Q0 : volumes des tables
-- Source : agences = 8, clients = 500, velos = 300, locations = 3000
-- Cible : agence, client, velo, location, rejet_migration = 0 ligne chacune

SELECT 'agences' t, COUNT(*) nb FROM agences
UNION ALL SELECT 'clients', COUNT(*) FROM clients
UNION ALL SELECT 'velos', COUNT(*) FROM velos
UNION ALL SELECT 'locations', COUNT(*) FROM locations;

-- =====================================================
-- Q1 : complétude des clients (500 lignes)
-- =====================================================
SELECT
  SUM(nom IS NULL) AS nom_null,                 SUM(nom = '') AS nom_vide,
  SUM(prenom IS NULL) AS prenom_null,           SUM(prenom = '') AS prenom_vide,
  SUM(email IS NULL) AS email_null,             SUM(email = '') AS email_vide,
  SUM(telephone IS NULL) AS tel_null,           SUM(telephone = '') AS tel_vide,
  SUM(date_naissance IS NULL) AS naiss_null,    SUM(date_naissance = '') AS naiss_vide,
  SUM(date_inscription IS NULL) AS insc_null,   SUM(date_inscription = '') AS insc_vide,
  SUM(id_agence IS NULL) AS agence_null
FROM clients;
-- Résultat : nom_null = 5, prenom_vide = 4, toutes les autres colonnes = 0

SELECT id_client, nom, prenom FROM clients WHERE nom IS NULL LIMIT 3;
-- Exemple A01 : id_client = 88 (nom NULL) ; aussi 246 et 250

SELECT id_client, nom, prenom FROM clients WHERE prenom = '' LIMIT 3;
-- Exemple A02 : id_client = 45 (prénom vide) ; aussi 270 et 344

-- =====================================================
-- Q2 : format des dates d'inscription (500 lignes)
-- =====================================================
SELECT LENGTH(date_inscription) AS longueur, COUNT(*) AS nb
FROM clients
GROUP BY LENGTH(date_inscription);
-- Résultat : longueur 10 = 490, longueur 8 = 10

SELECT CASE
  WHEN date_inscription LIKE '____-__-__' THEN 'AAAA-MM-JJ'
  WHEN date_inscription LIKE '__/__/____' THEN 'JJ/MM/AAAA'
  WHEN date_inscription LIKE '__-__-____' THEN 'JJ-MM-AAAA'
  WHEN date_inscription LIKE '____/__/__' THEN 'AAAA/MM/JJ'
  WHEN date_inscription IS NULL THEN 'NULL'
  ELSE 'autre' END AS format_date,
  COUNT(*) AS nb
FROM clients
GROUP BY 1
ORDER BY nb DESC;
-- Résultat : AAAA-MM-JJ = 450, JJ/MM/AAAA = 40, autre = 10

SELECT id_client, date_inscription FROM clients
WHERE date_inscription NOT LIKE '____-__-__' LIMIT 10;
-- Exemple A03 : id_client = 13 (28/02/2023) ; aussi 18 et 21
-- Exemple A04 : id_client = 5 (20180925) ; aussi 35

SELECT COUNT(*) FROM clients WHERE date_inscription LIKE '________';
-- Résultat obtenu : 10

-- =====================================================
-- Q3 : unicité de l'email (500 clients)
-- =====================================================
-- Comparaison stricte
SELECT email, COUNT(*) AS nb
FROM clients
GROUP BY email
HAVING COUNT(*) > 1;
-- Résultat : aucun doublon (0)

-- Comparaison sans casse ni espaces
SELECT LOWER(TRIM(email)) AS email_normalise, COUNT(*) AS nb
FROM clients
GROUP BY LOWER(TRIM(email))
HAVING COUNT(*) > 1;
-- Résultat : 15 emails en double, chacun présent 2 fois (30 clients)

-- Clients concernés (version qui passe avec only_full_group_by)
SELECT c.id_client, c.nom, c.prenom, c.email
FROM clients c
JOIN (
  SELECT LOWER(TRIM(email)) AS e
  FROM clients
  GROUP BY e
  HAVING COUNT(*) > 1
) d ON LOWER(TRIM(c.email)) = d.e
ORDER BY d.e, c.id_client;
-- Résultat : 30 lignes, par paires de même nom et prénom, emails en minuscules/MAJUSCULES
-- Exemple A05 : id_client = 455 (agnes.barbe455@free.fr) et 499 (AGNES.BARBE455@FREE.FR)

-- Cause : casse ou espaces ?
SELECT SUM(LENGTH(email) <> LENGTH(TRIM(email))) AS avec_espaces, COUNT(*) AS total
FROM clients
WHERE LOWER(TRIM(email)) IN (
  SELECT e FROM (
    SELECT LOWER(TRIM(email)) AS e FROM clients GROUP BY e HAVING COUNT(*) > 1
  ) d
);
-- Résultat : avec_espaces = 0 sur 30 (seule la casse diffère)

-- =====================================================
-- Q4 : validité de l'email et du téléphone (500 clients)
-- =====================================================
-- Emails sans structure minimale x@y.z
SELECT COUNT(*) AS nb_emails_invalides
FROM clients
WHERE email NOT LIKE '%_@_%._%';
-- Résultat : 12

SELECT id_client, email
FROM clients
WHERE email NOT LIKE '%_@_%._%'
LIMIT 3;
-- Exemples A06 : id 185 (lucie.guerin185@gmail), 212 (catherine.desousa212.free.fr), 215 (virginie.lejeune215@free)

-- Emails avec espaces parasites
SELECT COUNT(*) AS nb_emails_espaces
FROM clients
WHERE LENGTH(email) <> LENGTH(TRIM(email));
-- Résultat : 8

SELECT id_client, CONCAT('[', email, ']') AS email_entre_crochets
FROM clients
WHERE LENGTH(email) <> LENGTH(TRIM(email))
LIMIT 3;
-- Exemples A07 : id 9, 44, 107 (espaces en fin de valeur)

-- Formats de téléphone (attendu : 10 chiffres commençant par 0)
SELECT CASE
  WHEN telephone REGEXP '^0[0-9]{9}$' THEN 'OK : 10 chiffres'
  WHEN telephone LIKE '+33%' THEN 'commence par +33'
  WHEN telephone LIKE '% %' THEN 'contient des espaces'
  WHEN telephone LIKE '%.%' THEN 'contient des points'
  WHEN telephone LIKE '%-%' THEN 'contient des tirets'
  WHEN LENGTH(telephone) <> 10 THEN 'longueur différente de 10'
  ELSE 'autre' END AS format_tel,
  COUNT(*) AS nb
FROM clients
GROUP BY 1
ORDER BY nb DESC;
-- Résultat : OK = 455, avec espaces = 30, +33 = 15

SELECT id_client, telephone
FROM clients
WHERE telephone NOT REGEXP '^0[0-9]{9}$'
ORDER BY LENGTH(telephone), telephone
LIMIT 15;
-- Exemples A09 : id 160 (+33648730572), 4 (+33648982372), 233 (+33657594462)

SELECT id_client, telephone
FROM clients
WHERE telephone LIKE '% %'
LIMIT 3;
-- Exemple A08 : id 28 (07 57 24 24 14) ; aussi 47 et 74

-- =====================================================
-- Q5 : référentiels (velos.type_velo, velos.statut, locations.mode_paiement)
-- =====================================================
SELECT type_velo, COUNT(*) AS nb
FROM velos
GROUP BY type_velo
ORDER BY nb DESC;
-- Résultat : classique 154, electrique 112, cargo 25, vtc 6, VAE 2, elec 1

SELECT statut, COUNT(*) AS nb
FROM velos
GROUP BY statut
ORDER BY nb DESC;
-- Résultat : actif 259, maintenance 26, reforme 15 (3 valeurs, pas d'anomalie visible)

SELECT mode_paiement, COUNT(*) AS nb
FROM locations
GROUP BY mode_paiement
ORDER BY nb DESC;
-- Résultat : CB 1031, abonnement 985, especes 984 (3 valeurs, pas d'anomalie visible)

SELECT COUNT(*) AS nb_hors_referentiel
FROM velos
WHERE type_velo IS NULL
   OR type_velo NOT IN ('classique', 'electrique', 'cargo');
-- Résultat : 9 (vtc 6, VAE 2, elec 1)

SELECT id_velo, type_velo
FROM velos
WHERE type_velo IS NULL
   OR type_velo NOT IN ('classique', 'electrique', 'cargo')
LIMIT 5;
-- Exemple A10 : id 17 (vtc) ; aussi 35 (VAE), 63 (vtc), 83 (elec), 107 (vtc)

-- =====================================================
-- Q6 : intégrité référentielle (aucune clé étrangère dans la base)
-- =====================================================
-- clients -> agences
SELECT COUNT(*) AS nb_orphelins
FROM clients c
LEFT JOIN agences a ON a.id_agence = c.id_agence
WHERE c.id_agence IS NOT NULL AND a.id_agence IS NULL;
-- Résultat : 7

-- velos -> agences
SELECT COUNT(*) AS nb_orphelins
FROM velos v
LEFT JOIN agences a ON a.id_agence = v.id_agence
WHERE v.id_agence IS NOT NULL AND a.id_agence IS NULL;
-- Résultat : 0

-- locations -> clients
SELECT COUNT(*) AS nb_orphelins
FROM locations l
LEFT JOIN clients c ON c.id_client = l.id_client
WHERE l.id_client IS NOT NULL AND c.id_client IS NULL;
-- Résultat : 11

-- locations -> velos
SELECT COUNT(*) AS nb_orphelins
FROM locations l
LEFT JOIN velos v ON v.id_velo = l.id_velo
WHERE l.id_velo IS NOT NULL AND v.id_velo IS NULL;
-- Résultat : 6

-- Exemples
SELECT id_client, nom, id_agence FROM clients c
WHERE id_agence IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM agences a WHERE a.id_agence = c.id_agence)
LIMIT 3;
-- Exemple A11 : id_client = 41 (id_agence = 42) ; aussi 46 (42) et 159 (99)

SELECT l.id_location, l.id_client
FROM locations l
LEFT JOIN clients c ON c.id_client = l.id_client
WHERE l.id_client IS NOT NULL AND c.id_client IS NULL
LIMIT 3;
-- Exemple A12 : id_location = 169 (id_client = 994) ; aussi 455 (930) et 900 (978)

SELECT l.id_location, l.id_velo
FROM locations l
LEFT JOIN velos v ON v.id_velo = l.id_velo
WHERE l.id_velo IS NOT NULL AND v.id_velo IS NULL
LIMIT 3;
-- Exemple A13 : id_location = 540 (id_velo = 532) ; aussi 823 (542) et 886 (569)

-- Clés étrangères NULL
SELECT SUM(id_client IS NULL) AS loc_client_null, SUM(id_velo IS NULL) AS loc_velo_null
FROM locations;
-- Résultat : 0 et 0
SELECT SUM(id_agence IS NULL) AS velo_agence_null FROM velos;
-- Résultat : 0

-- =====================================================
-- Q7 : cohérence et validité des locations (3000 lignes)
-- =====================================================
SELECT id_location, date_debut, date_fin
FROM locations
LIMIT 10;
-- Résultat : dates au format AAAA-MM-JJ hh:mm:ss

SELECT LENGTH(date_debut) AS longueur_debut, LENGTH(date_fin) AS longueur_fin, COUNT(*) AS nb
FROM locations
GROUP BY 1, 2
ORDER BY nb DESC;
-- Résultat : 19/19 = 2980, 19/NULL = 20 (format homogène, la comparaison de texte est fiable)

SELECT COUNT(*) AS nb_fin_avant_debut
FROM locations
WHERE date_fin IS NOT NULL AND date_fin < date_debut;
-- Résultat : 8

SELECT id_location, date_debut, date_fin
FROM locations
WHERE date_fin IS NOT NULL AND date_fin < date_debut
LIMIT 3;
-- Exemple A14 : id 425 (début 2025-05-29 08:30:00, fin 2025-05-27 10:30:00) ; aussi 1238 et 1572

SELECT MIN(montant) AS minimum, MAX(montant) AS maximum, ROUND(AVG(montant), 2) AS moyenne
FROM locations;
-- Résultat : min = -34.12, max = 9999.99, moyenne = 25.86

SELECT SUM(montant < 0) AS nb_negatifs,
       SUM(montant > 500) AS nb_sup_500
FROM locations;
-- Résultat : 7 négatifs, 3 supérieurs à 500

SELECT id_location, montant
FROM locations
WHERE montant < 0 OR montant > 500
ORDER BY montant
LIMIT 6;
-- Exemple A15 : id 1977 (-34.12) ; aussi 2024 (-26.76) et 1536 (-12.46)

SELECT id_location, montant
FROM

-- =====================================================
-- Q8 : locations sans date de fin
-- =====================================================
SELECT COUNT(*) AS nb_sans_fin
FROM locations
WHERE date_fin IS NULL;
-- Résultat : 20

SELECT COUNT(*) AS nb_sans_fin_sans_montant
FROM locations
WHERE date_fin IS NULL AND montant IS NULL;
-- Résultat : 20 (toutes les locations sans fin n'ont pas non plus de montant)

SELECT COUNT(*) AS nb_terminees_sans_montant
FROM locations
WHERE date_fin IS NOT NULL AND montant IS NULL;
-- Résultat : 5

SELECT id_location, date_debut, date_fin, montant
FROM locations
WHERE date_fin IS NOT NULL AND montant IS NULL
LIMIT 3;
-- Exemple A17 : id 1689 (2024-05-10 11:15 -> 16:32, montant NULL) ; aussi 1836 et 2541

SELECT MIN(date_debut) AS plus_ancienne, MAX(date_debut) AS plus_recente
FROM locations
WHERE date_fin IS NULL;
-- Résultat : 2024-01-05 13:15:00 -> 2025-11-10 13:45:00

SELECT MAX(date_debut) AS derniere_location FROM locations;
-- Résultat : 2025-12-30 18:30:00 (date approximative de l'extraction)

SELECT id_location, date_debut FROM locations
WHERE date_fin IS NULL ORDER BY date_debut LIMIT 3;
-- Exemple A18 : id 132 (début 2024-01-05 13:15:00, fin NULL) ; aussi 2348 et 273

-- =====================================================
-- Q9 : encodage des noms de clients
-- =====================================================
SELECT id_client, nom, prenom
FROM clients
WHERE nom LIKE '%Ã%' OR prenom LIKE '%Ã%'
LIMIT 10;
-- Résultat : 10 lignes, seul le nom est touché (ex. FrÃ©dÃ©rique, NoÃ«l, LefÃ¨vre)
-- Exemple A19 : id 27 (FrÃ©dÃ©rique), aussi 125 (BÃ©rÃ©nice) et 161 (NoÃ«l)

SELECT COUNT(*) AS nb_clients_mal_encodes
FROM clients
WHERE nom LIKE '%Ã%' OR prenom LIKE '%Ã%';
-- Résultat : 10

-- =====================================================
-- Q10 : vraisemblance
-- =====================================================
SELECT CASE
  WHEN date_naissance LIKE '____-__-__' THEN 'AAAA-MM-JJ'
  WHEN date_naissance LIKE '__/__/____' THEN 'JJ/MM/AAAA'
  WHEN date_naissance IS NULL THEN 'NULL'
  ELSE 'autre' END AS format_date, COUNT(*) AS nb
FROM clients
GROUP BY 1;
-- Résultat : AAAA-MM-JJ = 500 (format homogène, comparaisons de texte fiables)

SELECT COUNT(*) AS nb_avant_1900
FROM clients
WHERE date_naissance < '1900-01-01';
-- Résultat : 3

SELECT COUNT(*) AS nb_moins_de_16_ans
FROM clients
WHERE date_naissance > '2009-12-30';
-- Résultat : 3 (ce sont toutes des dates dans le futur)

SELECT id_client, date_naissance
FROM clients
WHERE date_naissance < '1900-01-01' OR date_naissance > '2009-12-30'
ORDER BY date_naissance
LIMIT 6;
-- Exemple A20 : id 26 (1875-07-04) ; aussi 188 (1890-03-12) et 192 (1899-12-31)
-- Exemple A21 : id 51 (2030-01-15) ; aussi 221 (2031-06-01) et 236 (2045-02-28)

SELECT numero_serie, COUNT(*) AS nb
FROM velos
GROUP BY numero_serie
HAVING COUNT(*) > 1;
-- Résultat : 4 numéros en double (VC-2018-00188, VC-2018-00090, VC-2022-00200, VC-2022-00137), 2 vélos chacun

SELECT SUM(numero_serie IS NULL) AS serie_null FROM velos;
-- Résultat : 0

-- Exemple A22 : VC-2018-00188 porté par les vélos id 56 et 188
-- Autres doublons : VC-2018-00090 (90, 214), VC-2022-00137 (137, 207), VC-2022-00200 (106, 200)