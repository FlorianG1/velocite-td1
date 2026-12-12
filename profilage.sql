-- Q0 : volumes des tables
-- Source : agences = 8, clients = 500, velos = 300, locations = 3000
-- Cible : agence, client, velo, location, rejet_migration = 0 ligne chacune

SELECT 'agences' t, COUNT(*) nb FROM agences
UNION ALL SELECT 'clients', COUNT(*) FROM clients
UNION ALL SELECT 'velos', COUNT(*) FROM velos
UNION ALL SELECT 'locations', COUNT(*) FROM locations;