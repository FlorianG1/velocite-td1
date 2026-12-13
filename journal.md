# Journal TD 1 · Qualité VéloCité

## Mise en place
- Docker Desktop installé (Windows 11 Pro), environnements lancés avec `docker compose up -d`. Services : source MySQL, cible PostgreSQL, Adminer.
- Problèmes rencontrés :
  - activation d'Hyper-V bloquée ;
  - `wsl --install` lancé par erreur : entrée « Linux » dans l'Explorateur, espace disque consommé ;
  - environnement virtuel créé au mauvais endroit (`C:\Windows\System32`), puis refait dans `velocite-kit` ;
  - activation du venv refusée par PowerShell (stratégie d'exécution), réglée avec `Set-ExecutionPolicy -Scope Process Bypass`.
- Git installé, dépôt initialisé dans `velocite-kit`. Un dépôt créé par erreur dans `C:\Users\PC` a été supprimé.

## Partie 0
- Source MySQL : agences 8, clients 500, velos 300, locations 3000.
- Cible PostgreSQL : schéma présent (agence, client, velo, location, rejet_migration), toutes les tables vides.

## Partie 1 · Profilage
- Q1 : 5 noms NULL (A01), 4 prénoms vides (A02). Autres colonnes complètes.
- Q2 : dates d'inscription en 3 formats (450 AAAA-MM-JJ, 40 JJ/MM/AAAA, 10 AAAAMMJJ) → A03, A04.
- Q3 : aucun doublon d'email en comparaison stricte, mais 15 doublons à la casse près (30 clients, même nom et prénom) → A05. Erreur MySQL 1055 (only_full_group_by) corrigée avec une jointure sur sous-requête.
- Q4 : 12 emails invalides (A06), 8 avec espaces (A07). Téléphones : 30 avec espaces (A08), 15 en +33 (A09), 455 conformes.
- Q5 : 9 vélos avec un type hors référentiel (vtc 6, VAE 2, elec 1) → A10. statut et mode_paiement : 3 valeurs cohérentes chacun, pas d'anomalie.
- Q6 : orphelins : clients→agences 7 (A11), locations→clients 11 (A12), locations→velos 6 (A13), velos→agences 0. Aucune clé étrangère NULL.
- Q7 : dates au format homogène (19 caractères). 8 locations finissent avant de commencer (A14). Montants : 7 négatifs (A15), 3 supérieurs à 500 dont un maximum à 9999.99 (A16).
- Q8 : 20 locations sans fin ni montant, démarrées entre 2024-01-05 et 2025-11-10, alors que la dernière location de la base date du 2025-12-30 : jamais clôturées → A18. 5 locations terminées sans montant → A17.
- Q9 : 10 noms mal encodés (UTF-8 lu comme Latin-1, ex. FrÃ©dÃ©rique) → A19. Seul le champ nom est touché.
- Q10 : 3 naissances avant 1900 (A20), 3 naissances dans le futur (A21), 4 numéros de série en double (A22). Erreur de copier-coller (mot « sql » collé dans une requête) corrigée.
- Bilan : 22 anomalies (A01 à A22), les 6 dimensions couvertes.

## Partie 2 · Automatisation
- 2.1 : script lancé avec les 2 règles fournies sur la base legacy. CLI_NOM_MANQUANT = 5 (A01), LOC_CLIENT_ORPHELIN = 11 (A12). Code retour = 1 (règles en échec). Rapport généré dans reports/rapport_qualite.md.
- 2.2 : 16 règles écrites, 18 avec les règles fournies, couvrant les 6 dimensions.
  - Premier lancement en erreur (code retour 2) : un tiret mal indenté dans le YAML (4 espaces au lieu de 2), corrigé.
  - Au lancement suivant, seules 14 règles apparaissaient, car les 4 dernières n'avaient pas été collées. Corrigé, vérifié par un comptage YAML (18).
- 2.3.1 : les 18 règles renvoient exactement les nombres de la fiche (A01 à A22), aucun écart. Code retour = 1.
- 2.3.2 : test de faute de frappe (SELEC au lieu de SELECT dans CLI_EMAIL_INVALIDE) : ligne [ERREUR] avec le message MySQL (1064), les autres règles s'exécutent, le rapport est écrit, code retour = 2 (contre 1 pour des règles en échec). Faute corrigée, code retour revenu à 1.
- 2.3.3 : lecture du schéma cible.
  - LOC_CLIENT_ORPHELIN (bloquant) : rejetée par la clé étrangère de location.id_client.
  - CLI_NOM_ENCODAGE (mineur) : acceptée sans erreur, la donnée reste fausse.
  - Constat sur Q8 : la contrainte ck_location_montant rejetterait les 5 locations terminées sans montant, mais accepterait les 20 locations non clôturées. Texte de Q8 corrigé dans le compte rendu.

## Partie 3 · Données synthétiques
- Génération de 50 clients synthétiques (Faker) plus 18 cas aux limites, avec une graine fixe, dans data/clients_synthetiques.csv et data/synthetique.db (SQLite).
- Règles exécutées sur la table clients uniquement (10 règles) : rapport écrit dans reports/rapport_synthetique.md, code retour 1.
- 6 cas aux limites détectés : nom vide, nom en espaces seuls, email sans @, téléphone trop long, agence 0 et agence -1.
- 8 cas sans anomalie qui passent à raison : nom de 100 caractères, accents et caractères spéciaux, emoji, apostrophe, tentative d'injection SQL, email en majuscules, date de naissance 1900-01-01 et 29/02/2000.
- 4 anomalies réelles non détectées : nom de 101 caractères, email NULL, date de naissance 2003-02-30, date d'inscription dans le futur.
- Constat : NULL NOT LIKE '...' vaut NULL, donc une règle de validité ne compte pas les NULL, il faut une règle de complétude séparée.
- Constat : un contrôle de format ne vérifie pas le sens d'une date (2003-02-30), et SQLite ne contrôle pas la longueur d'un VARCHAR, contrairement à MySQL et PostgreSQL.
- Tests à poursuivre : règles pour l'email manquant, la longueur du nom, les dates inexistantes et la date d'inscription future.