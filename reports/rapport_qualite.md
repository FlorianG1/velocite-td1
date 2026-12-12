# Rapport de qualité des données

- Base : `mysql+pymysql://velocite:***@localhost:3307/velocite_legacy`
- Date : 2026-12-12 22:29
- Règles exécutées : 2 | OK : 0 | KO : 2 | Erreurs : 0

| Statut | Règle | Table | Dimension | Sévérité | Anomalies | Description |
|---|---|---|---|---|---:|---|
| KO | CLI_NOM_MANQUANT | clients | complétude | majeur | 5 | Nom du client absent (NULL ou vide) |
| KO | LOC_CLIENT_ORPHELIN | locations | intégrité | bloquant | 11 | Location rattachée à un client inexistant |
