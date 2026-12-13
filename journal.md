# Journal TD 1 · Qualité VéloCité

## Mise en place
- Docker Desktop installé (Windows 11 Pro), environnements lancés avec `docker compose up -d`.
- Problèmes rencontrés : activation d'Hyper-V bloquée.
- Git installé, dépôt initialisé dans `velocite-kit`.

## Partie 0
- Source MySQL : agences 8, clients 500, velos 300, locations 3000.
- Cible PostgreSQL : schéma présent (agence, client, velo, location, rejet_migration), toutes les tables vides.

## Partie 1
- Q1 : 5 noms NULL (A01), 4 prénoms vides (A02). Autres colonnes complètes.

- Q2 : dates d'inscription en 3 formats (450 AAAA-MM-JJ, 40 JJ/MM/AAAA, 10 AAAAMMJJ) → A03, A04.

- Q3 : emails uniques en comparaison stricte, mais 15 doublons à la casse près (30 clients, même nom/prénom) → A05. Erreur MySQL 1055 (only_full_group_by) corrigée avec une jointure sur sous-requête.

- Q4 : 12 emails invalides (A06), 8 avec espaces (A07) ; téléphones : 30 avec espaces (A08), 15 en +33 (A09), 455 conformes.

- Q5 : 9 vélos avec un type hors référentiel (vtc 6, VAE 2, elec 1) → A10. statut et mode_paiement : 3 valeurs cohérentes chacun, pas d'anomalie.

- Q6 : orphelins : clients→agences 7 (A11), locations→clients 11 (A12), locations→velos 6 (A13), velos→agences 0. Aucune clé étrangère NULL.

- Q7 : dates homogènes (19 caractères) ; 8 locations finissent avant de commencer (A14) ; montants : 7 négatifs (A15), 3 supérieurs à 500 dont un max à 9999.99 (A16).

- Q8 : 20 locations sans fin ni montant, démarrées entre 2024-01-05 et 2025-11-10 alors que la dernière location de la base date du 2025-12-30 : jamais clôturées → A18. 5 locations terminées sans montant → A17.

- Q9 : 10 noms mal encodés (mojibake UTF-8 lu en Latin-1, ex. FrÃ©dÃ©rique) → A19. Seul le champ nom est touché.

- Q10 : 3 naissances avant 1900 (A20), 3 naissances dans le futur (A21), 4 numéros de série en double (A22). Erreur de copier-coller (mot « sql » collé dans une requête) corrigée.

- Partie 2.1 : script lancé sur la base legacy. CLI_NOM_MANQUANT = 5 (A01), LOC_CLIENT_ORPHELIN = 11 (A12). Code retour = 1 (règles KO). Rapport généré dans reports/rapport_qualite.md.

- Partie 2.2 : 12 règles écrites (14 au total). Erreur YAML au premier lancement (code retour 2) : un tiret mal indenté (4 espaces au lieu de 2), corrigée.

- Partie 2.3 : 18 règles vérifiées sans écart avec la fiche (22 anomalies couvertes). Test de faute de frappe (SELEC) : ligne [ERREUR] pour la règle, les autres s'exécutent, code retour 2 (contre 1 pour des règles KO). Faute corrigée, code retour revenu à 1.