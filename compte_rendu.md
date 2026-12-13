# Compte rendu · TD 1 · Qualité de la base VéloCité

## Partie 0 · Mise en place

### Q0 · Volumes des tables

Base source (MySQL `velocite_legacy`) :

| Table | Lignes |
| --- | --- |
| agences | 8 |
| clients | 500 |
| velos | 300 |
| locations | 3000 |

La cible ne contient aucune donnée. Son schéma est déjà créé (tables agence, client, velo, location et rejet_migration), mais toutes les tables sont vides : elle est prête à recevoir la migration.

## Partie 1 · Profilage de la base legacy

### Q1 · Complétude des clients

Sur les 500 clients, 5 noms sont NULL et 4 prénoms sont des chaînes vides. Les autres colonnes (email, telephone, date_naissance, date_inscription, id_agence) sont complètes.

NULL et vide ne sont pas la même chose : NULL signifie qu'aucune valeur n'est enregistrée, alors que '' est une valeur saisie mais vide. IS NULL ne détecte pas '' et inversement, donc un contrôle doit tester les deux cas.

Anomalies : A01 (nom NULL, 5 clients, ex. id 88) et A02 (prénom vide, 4 clients, ex. id 45).

### Q2 · Format des dates d'inscription

Les 500 dates sont stockées en texte et suivent trois formats : 450 en AAAA-MM-JJ, 40 en JJ/MM/AAAA (ex. 28/02/2023) et 10 en AAAAMMJJ sans séparateur (ex. 20180925).

Une longueur de 10 caractères ne suffit pas pour conclure : les 490 valeurs de 10 caractères mélangent AAAA-MM-JJ (450) et JJ/MM/AAAA (40). Seul un motif LIKE permet de distinguer les formats.

Anomalies : A03 (JJ/MM/AAAA, 40 clients, ex. id 13) et A04 (AAAAMMJJ, 10 clients, ex. id 5).

### Q3 · Unicité de l'email

Une comparaison stricte (GROUP BY email) ne trouve aucun doublon. En ignorant la casse et les espaces (LOWER(TRIM(email))), 15 adresses apparaissent chacune 2 fois, soit 30 clients concernés.

Dans chaque paire, le nom et le prénom sont identiques et seule la casse de l'email change (ex. agnes.barbe455@free.fr et AGNES.BARBE455@FREE.FR, clients 455 et 499, Agnès Barbe). Il s'agit probablement de la même personne saisie deux fois. Aucun espace parasite n'est en cause.

Une comparaison stricte ne suffit donc pas : il faut normaliser l'email avant de tester l'unicité.

Anomalie : A05 (15 doublons masqués par la casse).

### Q4 · Validité de l'email et du téléphone

Emails. 12 emails n'ont pas la structure minimale x@y.z : certains n'ont pas d'extension (lucie.guerin185@gmail, virginie.lejeune215@free), d'autres pas de @ (catherine.desousa212.free.fr). 8 emails contiennent des espaces parasites en fin de valeur (ex. client 9).

Téléphones. Sur 500 clients, 455 respectent le format attendu (10 chiffres commençant par 0). Les 45 autres se répartissent en 30 numéros avec des espaces (ex. 07 57 24 24 14) et 15 au format international +33... (ex. +33648730572).

Anomalies : A06 (12 emails sans structure valide), A07 (8 emails avec espaces), A08 (30 téléphones avec espaces) et A09 (15 téléphones en +33).

### Q5 · Référentiels

Type de vélo. Valeurs rencontrées : classique (154), electrique (112), cargo (25), vtc (6), VAE (2) et elec (1). Trois valeurs sont hors du référentiel officiel (classique, electrique, cargo) : vtc, VAE et elec, soit 9 vélos. VAE (vélo à assistance électrique) et elec sont des variantes de electrique. vtc n'a pas d'équivalent évident dans le référentiel.

Statut. Trois valeurs : actif (259), maintenance (26), reforme (15). Aucune variante visible.

Mode de paiement. Trois valeurs : CB (1031), abonnement (985), especes (984). Aucune variante visible.

Anomalie : A10 (9 vélos avec un type hors référentiel).

### Q6 · Intégrité référentielle

La base n'a aucune clé étrangère, donc rien n'empêche une référence vers une ligne inexistante. Les 4 relations ont été vérifiées avec un LEFT JOIN :

- clients vers agences : 7 clients référencent une agence inexistante (ex. client 41, agence 42).
- velos vers agences : 0 orphelin.
- locations vers clients : 11 locations référencent un client inexistant (ex. location 169, client 994).
- locations vers velos : 6 locations référencent un vélo inexistant (ex. location 540, vélo 532).

Aucune de ces clés n'est NULL : ce sont de vraies références cassées, pas des valeurs manquantes.

Anomalies : A11 (7 clients sans agence valide), A12 (11 locations sans client valide) et A13 (6 locations sans vélo valide).

### Q7 · Cohérence et validité des locations

Cohérence des dates. Les dates de début et de fin ont toutes le même format (AAAA-MM-JJ hh:mm:ss), la comparaison est donc fiable. 8 locations se terminent avant d'avoir commencé (ex. location 425 : début le 29/05/2025, fin le 27/05/2025).

Montants. Le minimum est -34.12 €, le maximum 9999.99 € et la moyenne 25.86 €. Ces valeurs sont suspectes : un montant de location ne peut pas être négatif, et 9999.99 ressemble à une valeur saisie par défaut, qui tire la moyenne vers le haut. On compte 7 montants négatifs (ex. location 1977 : -34.12) et 3 montants supérieurs à 500 € (ex. location 2562 : 9999.99, puis 4800.00 et 1250.00).

Anomalies : A14 (8 locations avec une fin avant le début), A15 (7 montants négatifs) et A16 (3 montants supérieurs à 500 €).

### Q8 · Locations sans date de fin

20 locations n'ont pas de date de fin, et ces 20 locations n'ont pas non plus de montant. Ce cas serait normal pour une location en cours, où la fin et le montant sont renseignés à la restitution du vélo. Mais la dernière location de la base date du 30/12/2025 (date approximative de l'extraction), la plus récente des 20 a démarré le 10/11/2025 et la plus ancienne le 05/01/2024. Aucune n'est donc vraisemblablement en cours : ce sont des locations jamais clôturées.

Par ailleurs, 5 locations ont une date de fin mais pas de montant (ex. location 1689, terminée le 10/05/2024). C'est aussi une anomalie, car la location est terminée et devrait avoir été facturée.

Pour la migration : la cible accepte une location sans date de fin ni montant, car date_fin et montant y sont nullables et la contrainte ck_location_montant n'impose un montant que si la date de fin est renseignée. Les 20 locations jamais clôturées passeraient donc la migration, mais resteraient fausses : il faut les clôturer ou les signaler. Les 5 locations terminées sans montant violeraient ck_location_montant et seraient rejetées : elles doivent être corrigées avant la migration.

Anomalies : A17 (5 locations terminées sans montant) et A18 (20 locations jamais clôturées).

### Q9 · Encodage

10 noms de clients contiennent des séquences étranges comme Ã© (ex. client 27 : FrÃ©dÃ©rique au lieu de Frédérique, client 161 : NoÃ«l au lieu de Noël). Seul le champ nom est concerné, les prénoms sont corrects.

Ces séquences viennent d'un texte encodé en UTF-8 puis relu comme du Latin-1 (mojibake) : un caractère accentué occupe 2 octets en UTF-8, et chacun est affiché comme un caractère distinct. Cela se produit typiquement lors d'un import CSV avec le mauvais encodage.

Anomalie : A19 (10 clients avec un nom mal encodé).

### Q10 · Vraisemblance

Dates de naissance. Les 500 dates sont au format AAAA-MM-JJ. 3 clients sont nés avant 1900 (ex. client 26 : 1875-07-04, soit plus de 150 ans). 3 autres ont une date de naissance dans le futur par rapport à l'extraction du 30/12/2025 (ex. client 51 : 2030-01-15, client 236 : 2045-02-28) : ces dates sont impossibles. Aucun client n'a une date plausible correspondant à un âge inférieur à 16 ans.

Numéros de série. Ils ne sont pas uniques : 4 numéros apparaissent chacun sur 2 vélos (ex. VC-2018-00188, porté par les vélos 56 et 188), soit 8 vélos concernés. Aucun n'est NULL. Un numéro de série devrait identifier un vélo de façon unique.

Anomalies : A20 (3 naissances avant 1900), A21 (3 naissances dans le futur) et A22 (4 numéros de série en double).

## Partie 2 · Automatisation des contrôles

### 2.1 · Règles fournies

Le script exécute les 2 règles fournies sur la base legacy : CLI_NOM_MANQUANT (majeur) trouve 5 anomalies et LOC_CLIENT_ORPHELIN (bloquant) en trouve 11. Ces nombres correspondent à A01 et A12 de la fiche d'anomalies. Le code retour vaut 1 : au moins une règle est en échec, dont une bloquante. Ce code non nul permet d'arrêter automatiquement une migration à blanc tant que la qualité n'est pas satisfaisante.

### 2.2 · Règles de qualité

16 règles ont été ajoutées à rules/regles_qualite.yml (18 avec les 2 règles fournies), couvrant les 6 dimensions : complétude (CLI_NOM_MANQUANT, CLI_PRENOM_MANQUANT, LOC_TERMINEE_SANS_MONTANT), unicité (CLI_EMAIL_DOUBLON, VEL_SERIE_DOUBLON), validité (CLI_EMAIL_INVALIDE, LOC_MONTANT_ABERRANT, CLI_NAISSANCE_IMPOSSIBLE), cohérence (LOC_FIN_AVANT_DEBUT, LOC_NON_CLOTUREE), intégrité (LOC_CLIENT_ORPHELIN, CLI_AGENCE_ORPHELIN, LOC_VELO_ORPHELIN) et conformité (CLI_DATE_INSCRIPTION_FORMAT, VEL_TYPE_HORS_REFERENTIEL, CLI_NOM_ENCODAGE, CLI_EMAIL_ESPACES, CLI_TELEPHONE_FORMAT). Les requêtes n'utilisent que du SQL portable (LIKE, TRIM, LOWER, LENGTH, jointures), compatible MySQL et SQLite. Les 22 anomalies de la fiche sont couvertes.

Sévérités :

- Bloquant (CLI_AGENCE_ORPHELIN, LOC_VELO_ORPHELIN, LOC_CLIENT_ORPHELIN) : une référence vers une ligne inexistante casse le lien entre les tables. Avec des clés étrangères dans la cible, ces lignes seraient rejetées.
- Majeur (doublons, emails invalides, dates et montants aberrants, formats de date, noms et prénoms manquants) : la donnée est fausse ou inexploitable et fausse les statistiques, le contact client ou la facturation, mais elle ne casse pas la structure.
- Mineur (CLI_NOM_ENCODAGE, CLI_EMAIL_ESPACES, CLI_TELEPHONE_FORMAT) : la donnée reste lisible et récupérable par un nettoyage simple (TRIM, retrait des espaces, remplacement de +33 par 0, conversion d'encodage).

### 2.3 · Vérification

2.3.1 Comparaison avec la fiche. Les 18 règles renvoient exactement les nombres de la fiche d'anomalies : CLI_NOM_MANQUANT = 5 (A01), CLI_PRENOM_MANQUANT = 4 (A02), CLI_DATE_INSCRIPTION_FORMAT = 50 (A03 + A04), CLI_EMAIL_DOUBLON = 15 (A05), CLI_EMAIL_INVALIDE = 12 (A06), CLI_EMAIL_ESPACES = 8 (A07), CLI_TELEPHONE_FORMAT = 45 (A08 + A09), VEL_TYPE_HORS_REFERENTIEL = 9 (A10), CLI_AGENCE_ORPHELIN = 7 (A11), LOC_CLIENT_ORPHELIN = 11 (A12), LOC_VELO_ORPHELIN = 6 (A13), LOC_FIN_AVANT_DEBUT = 8 (A14), LOC_MONTANT_ABERRANT = 10 (A15 + A16), LOC_TERMINEE_SANS_MONTANT = 5 (A17), LOC_NON_CLOTUREE = 20 (A18), CLI_NOM_ENCODAGE = 10 (A19), CLI_NAISSANCE_IMPOSSIBLE = 6 (A20 + A21) et VEL_SERIE_DOUBLON = 4 (A22). Aucun écart entre les règles et la fiche. Le code retour est 1, car des règles sont en échec.

2.3.2 Faute de frappe. En remplaçant SELECT par SELEC dans la règle CLI_EMAIL_INVALIDE, le script affiche [ERREUR] pour cette règle, avec le message de MySQL (erreur de syntaxe 1064) et aucun nombre. Les autres règles s'exécutent normalement et le rapport est quand même écrit. Le code retour vaut 2, contre 1 quand les règles sont simplement en échec : le script distingue une anomalie de données (1) d'une erreur technique (2). Le code 2 est aussi apparu avec un fichier YAML invalide (tiret mal indenté). Après correction de la faute, le code retour est revenu à 1.

2.3.3 Justification de deux sévérités.

LOC_CLIENT_ORPHELIN (bloquant). Dans la cible, location.id_client est déclaré NOT NULL REFERENCES client (id_client), c'est-à-dire une clé étrangère. Les 11 locations qui pointent vers un client inexistant violeraient cette contrainte : l'insertion serait refusée et ces lignes devraient être tracées dans rejet_migration. On perdrait donc 11 locations, et avec elles du chiffre d'affaires et de l'historique, sans moyen de les rattacher à un client. Comme la perte est certaine et que la donnée n'est pas récupérable sans décision métier (retrouver le client, ou abandonner la location), la sévérité est bloquante.

CLI_NOM_ENCODAGE (mineur). Dans la cible, client.nom est un VARCHAR(100) NOT NULL avec seulement un contrôle de non-vacuité (btrim(nom) <> ''). Un nom comme FrÃ©dÃ©rique est un texte non vide : les 10 lignes seraient acceptées sans erreur et migrées avec leurs caractères erronés. Rien ne bloque la migration et l'identité du client reste lisible. La donnée se corrige par une conversion d'encodage (UTF-8 lu comme Latin-1). Le risque est surtout silencieux, car aucune contrainte ne signalerait le problème, mais la gravité est faible, donc mineur.

## Partie 3 · Données synthétiques et cas aux limites

### 3.1 · Détection des cas aux limites

Les 50 clients nominaux ne déclenchent aucune règle. Les 18 cas aux limites (lignes 51 à 68) se répartissent ainsi :

| Cas | Ligne | Règle | Résultat |
| --- | --- | --- | --- |
| nom_vide | 57 | CLI_NOM_MANQUANT | détecté |
| nom_espaces_seuls | 58 | CLI_NOM_MANQUANT (grâce au TRIM) | détecté |
| email_sans_arobase | 60 | CLI_EMAIL_INVALIDE | détecté |
| telephone_trop_long | 66 | CLI_TELEPHONE_FORMAT | détecté |
| agence_zero | 67 | CLI_AGENCE_ORPHELIN | détecté |
| agence_negative | 68 | CLI_AGENCE_ORPHELIN | détecté |
| nom_longueur_max_100 | 51 | aucune | passe, à raison : 100 caractères est valide |
| nom_unicode | 53 | aucune | passe, à raison : accents et caractères spéciaux valides, pas de faux positif sur CLI_NOM_ENCODAGE |
| nom_emoji | 54 | aucune | passe, à raison : texte valide |
| nom_apostrophe | 55 | aucune | passe, à raison : l'apostrophe ne perturbe pas les requêtes |
| nom_injection_sql | 56 | aucune | passe, à raison : les règles sont des requêtes fixes, la chaîne n'est jamais exécutée |
| email_majuscules | 61 | aucune | passe, à raison : email valide, et aucun doublon dans ce jeu pour tester la casse |
| date_naissance_borne_1900 | 62 | CLI_NAISSANCE_IMPOSSIBLE | passe, à raison : 1900-01-01 est la borne incluse |
| date_naissance_bissextile | 63 | CLI_NAISSANCE_IMPOSSIBLE | passe, à raison : le 29/02/2000 existe |
| nom_trop_long_101 | 52 | aucune | passe à travers : aucune règle ne contrôle la longueur |
| email_null | 59 | aucune | passe à travers : NULL NOT LIKE ... vaut NULL, donc CLI_EMAIL_INVALIDE ne le compte pas |
| date_naissance_impossible | 64 | aucune | passe à travers : 2003-02-30 est entre les bornes et au bon format |
| date_inscription_future | 65 | aucune | passe à travers : le format est bon, aucune règle ne compare à la date d'extraction |

Les règles actuelles détectent donc les anomalies de forme (valeur absente, format, structure, référence), mais pas celles de sens (date inexistante, date future) ni de longueur, et elles ne couvrent pas l'email NULL.

### 3.2 · La date 2003-02-30

Elle respecte le format AAAA-MM-JJ, mais ce jour n'existe pas : février n'a jamais 30 jours. Un contrôle de format (LIKE '____-__-__') ne regarde que la forme, pas le sens. Une telle date serait refusée par la cible, dont la colonne est de type DATE : l'insertion échouerait.

Pour la détecter, une règle doit vérifier la validité du calendrier : jour supérieur au nombre de jours du mois (février au-delà du 29, avril, juin, septembre et novembre au-delà du 30). En SQL portable, cela donne une règle qui compte les lignes où le mois vaut 02 et le jour est supérieur à 29, ou le mois vaut 04, 06, 09 ou 11 et le jour vaut 31. Le cas du 29 février d'une année non bissextile demande en plus de tester l'année.

### 3.3 · Nom de 101 caractères

SQLite ne tient pas compte de la longueur déclarée d'un VARCHAR(100) : il accepte n'importe quelle longueur, d'où l'absence d'erreur. MySQL, en mode strict (le mode par défaut de MySQL 8), refuserait l'insertion avec l'erreur « Data too long for column » ; en mode non strict, il tronquerait le texte avec un simple avertissement. La cible PostgreSQL refuserait aussi la valeur (« value too long for type character varying(100) »).

On en conclut que SQLite est pratique pour tester les règles, mais qu'il masque des erreurs qui apparaîtraient en production : l'environnement de test doit utiliser le même moteur que la source ou la cible pour que le comportement soit réaliste.

### 3.4 · Graine fixe

Une graine fixe (--seed) rend la génération reproductible : à chaque exécution, Faker produit exactement les mêmes 50 clients. Les résultats des règles sont donc comparables d'une exécution à l'autre, un échec peut être rejoué et analysé, et chacun obtient les mêmes données dans un binôme. Sans graine, les valeurs changeraient à chaque génération et on ne pourrait pas distinguer un défaut d'une règle d'un simple changement de données.