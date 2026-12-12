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