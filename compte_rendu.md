# TD 1 · Qualité de la base VéloCité

## Q0 · Volumes des tables
La cible ne contient aucune donnée. Son schéma est déjà créé (tables agence, client, velo, location et rejet_migration), mais toutes les tables sont vides : elle est prête à recevoir la migration.

## Q1 · Complétude des clients
Sur les 500 clients, 5 noms sont NULL et 4 prénoms sont des chaînes vides. Les autres colonnes (email, telephone, date_naissance, date_inscription, id_agence) sont complètes.

NULL et vide ne sont pas la même chose : NULL signifie qu'aucune valeur n'est enregistrée, alors que '' est une valeur saisie mais vide. IS NULL ne détecte pas '' et inversement, donc un contrôle doit tester les deux cas.

Anomalies : A01 (nom NULL, 5 clients, ex. id 88) et A02 (prénom vide, 4 clients, ex. id 45).

## Q2 · Format des dates d'inscription

Les 500 dates sont stockées en texte et suivent trois formats : 450 en AAAA-MM-JJ, 40 en JJ/MM/AAAA (ex. 28/02/2023) et 10 en AAAAMMJJ sans séparateur (ex. 20180925).

Une longueur de 10 caractères ne suffit pas pour conclure : les 490 valeurs de 10 caractères mélangent AAAA-MM-JJ (450) et JJ/MM/AAAA (40). Seul un motif LIKE permet de distinguer les formats.

Anomalies : A03 (JJ/MM/AAAA, 40 clients, ex. id 13) et A04 (AAAAMMJJ, 10 clients, ex. id 5).