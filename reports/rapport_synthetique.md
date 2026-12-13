# Rapport de qualité des données

- Base : `sqlite:///data/synthetique.db`
- Date : 2026-12-13 11:40
- Règles exécutées : 10 | OK : 6 | KO : 4 | Erreurs : 0

| Statut | Règle | Table | Dimension | Sévérité | Anomalies | Description |
|---|---|---|---|---|---:|---|
| KO | CLI_NOM_MANQUANT | clients | complétude | majeur | 2 | Nom du client absent (NULL ou vide) |
| OK | CLI_PRENOM_MANQUANT | clients | complétude | majeur | 0 | Prénom du client absent (NULL ou vide) |
| OK | CLI_EMAIL_DOUBLON | clients | unicité | majeur | 0 | Même adresse email utilisée par plusieurs clients, à la casse et aux espaces près |
| KO | CLI_EMAIL_INVALIDE | clients | validité | majeur | 1 | Email sans structure minimale x@y.z, le client ne peut pas être contacté |
| OK | CLI_NAISSANCE_IMPOSSIBLE | clients | validité | majeur | 0 | Date de naissance avant 1900 ou postérieure à la date d'extraction (30/12/2025) |
| KO | CLI_AGENCE_ORPHELIN | clients | intégrité | bloquant | 2 | Client rattaché à une agence inexistante |
| OK | CLI_DATE_INSCRIPTION_FORMAT | clients | conformité | majeur | 0 | Date d'inscription qui n'est pas au format AAAA-MM-JJ |
| OK | CLI_NOM_ENCODAGE | clients | conformité | mineur | 0 | Nom contenant des caractères mal encodés (UTF-8 lu comme Latin-1) |
| OK | CLI_EMAIL_ESPACES | clients | conformité | mineur | 0 | Email avec des espaces parasites avant ou après l'adresse |
| KO | CLI_TELEPHONE_FORMAT | clients | conformité | mineur | 1 | Téléphone qui n'est pas composé de 10 chiffres commençant par 0 |
