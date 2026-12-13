# Rapport de qualité des données

- Base : `mysql+pymysql://velocite:***@localhost:3307/velocite_legacy`
- Date : 2026-12-13 11:28
- Règles exécutées : 18 | OK : 0 | KO : 18 | Erreurs : 0

| Statut | Règle | Table | Dimension | Sévérité | Anomalies | Description |
|---|---|---|---|---|---:|---|
| KO | CLI_NOM_MANQUANT | clients | complétude | majeur | 5 | Nom du client absent (NULL ou vide) |
| KO | LOC_CLIENT_ORPHELIN | locations | intégrité | bloquant | 11 | Location rattachée à un client inexistant |
| KO | CLI_PRENOM_MANQUANT | clients | complétude | majeur | 4 | Prénom du client absent (NULL ou vide) |
| KO | LOC_TERMINEE_SANS_MONTANT | locations | complétude | majeur | 5 | Location terminée (date de fin renseignée) mais jamais facturée |
| KO | CLI_EMAIL_DOUBLON | clients | unicité | majeur | 15 | Même adresse email utilisée par plusieurs clients, à la casse et aux espaces près |
| KO | VEL_SERIE_DOUBLON | velos | unicité | majeur | 4 | Numéro de série porté par plusieurs vélos |
| KO | CLI_EMAIL_INVALIDE | clients | validité | majeur | 12 | Email sans structure minimale x@y.z, le client ne peut pas être contacté |
| KO | LOC_MONTANT_ABERRANT | locations | validité | majeur | 10 | Montant de location négatif ou supérieur à 500 euros |
| KO | CLI_NAISSANCE_IMPOSSIBLE | clients | validité | majeur | 6 | Date de naissance avant 1900 ou postérieure à la date d'extraction (30/12/2025) |
| KO | LOC_FIN_AVANT_DEBUT | locations | cohérence | majeur | 8 | Location qui se termine avant d'avoir commencé |
| KO | LOC_NON_CLOTUREE | locations | cohérence | majeur | 20 | Location sans date de fin ni montant alors que la base s'arrête au 30/12/2025 |
| KO | CLI_AGENCE_ORPHELIN | clients | intégrité | bloquant | 7 | Client rattaché à une agence inexistante |
| KO | LOC_VELO_ORPHELIN | locations | intégrité | bloquant | 6 | Location rattachée à un vélo inexistant |
| KO | CLI_DATE_INSCRIPTION_FORMAT | clients | conformité | majeur | 50 | Date d'inscription qui n'est pas au format AAAA-MM-JJ |
| KO | VEL_TYPE_HORS_REFERENTIEL | velos | conformité | majeur | 9 | Type de vélo différent de classique, electrique ou cargo |
| KO | CLI_NOM_ENCODAGE | clients | conformité | mineur | 10 | Nom contenant des caractères mal encodés (UTF-8 lu comme Latin-1) |
| KO | CLI_EMAIL_ESPACES | clients | conformité | mineur | 8 | Email avec des espaces parasites avant ou après l'adresse |
| KO | CLI_TELEPHONE_FORMAT | clients | conformité | mineur | 45 | Téléphone qui n'est pas composé de 10 chiffres commençant par 0 |
