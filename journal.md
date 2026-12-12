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