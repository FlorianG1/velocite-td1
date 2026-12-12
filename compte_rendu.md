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

## Q3 · Unicité de l'email

Une comparaison stricte (GROUP BY email) ne trouve aucun doublon. En ignorant la casse et les espaces (LOWER(TRIM(email))), 15 adresses apparaissent chacune 2 fois, soit 30 clients concernés.

Dans chaque paire, le nom et le prénom sont identiques et seule la casse de l'email change (ex. agnes.barbe455@free.fr et AGNES.BARBE455@FREE.FR, clients 455 et 499, Agnès Barbe). Il s'agit probablement de la même personne saisie deux fois. Aucun espace parasite n'est en cause.

Une comparaison stricte ne suffit donc pas : il faut normaliser l'email avant de tester l'unicité.

Anomalie : A05 (15 doublons masqués par la casse).

## Q4 · Validité de l'email et du téléphone

Emails. 12 emails n'ont pas la structure minimale x@y.z : certains n'ont pas d'extension (lucie.guerin185@gmail, virginie.lejeune215@free), d'autres pas de @ (catherine.desousa212.free.fr). 8 emails contiennent des espaces parasites en fin de valeur (ex. client 9).

Téléphones. Sur 500 clients, 455 respectent le format attendu (10 chiffres commençant par 0). Les 45 autres se répartissent en 30 numéros avec des espaces (ex. 07 57 24 24 14) et 15 au format international +33... (ex. +33648730572).

Anomalies : A06 (12 emails sans structure valide), A07 (8 emails avec espaces), A08 (30 téléphones avec espaces) et A09 (15 téléphones en +33).

## Q5 · Référentiels

Type de vélo. Valeurs rencontrées : classique (154), electrique (112), cargo (25), vtc (6), VAE (2) et elec (1). Trois valeurs sont hors du référentiel officiel (classique, electrique, cargo) : vtc, VAE et elec, soit 9 vélos. VAE (vélo à assistance électrique) et elec sont des variantes de electrique. vtc n'a pas d'équivalent évident dans le référentiel.

Statut. Trois valeurs : actif (259), maintenance (26), reforme (15). Aucune variante visible.

Mode de paiement. Trois valeurs : CB (1031), abonnement (985), especes (984). Aucune variante visible.

Anomalie : A10 (9 vélos avec un type hors référentiel).

## Q6 · Intégrité référentielle

La base n'a aucune clé étrangère, donc rien n'empêche une référence vers une ligne inexistante. Les 4 relations ont été vérifiées avec un LEFT JOIN :

- clients → agences : 7 clients référencent une agence inexistante (ex. client 41, agence 42).
- velos → agences : 0 orphelin.
- locations → clients : 11 locations référencent un client inexistant (ex. location 169, client 994).
- locations → velos : 6 locations référencent un vélo inexistant (ex. location 540, vélo 532).

Aucune de ces clés n'est NULL : ce sont de vraies références cassées, pas des valeurs manquantes.

Anomalies : A11 (7 clients sans agence valide), A12 (11 locations sans client valide) et A13 (6 locations sans vélo valide).