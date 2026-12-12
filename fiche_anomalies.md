# Fiche d'anomalies · Base legacy VéloCité

| ID | Table.colonne | Dimension | Description | Nb | Exemple | Sévérité |
| --- | --- | --- | --- | --- | --- | --- |
| A01 | clients.nom | complétude | Nom du client absent (NULL) | 5 | id 88 : NULL | majeur |
| A02 | clients.prenom | complétude | Prénom du client vide (chaîne vide) | 4 | id 45 : '' | majeur |
| A03 | clients.date_inscription | conformité | Date au format JJ/MM/AAAA au lieu de AAAA-MM-JJ | 40 | id 13 : 28/02/2023 | majeur |
| A04 | clients.date_inscription | conformité | Date au format AAAAMMJJ, sans séparateur | 10 | id 5 : 20180925 | majeur |
| A05 | clients.email | unicité | Même email en double, à la casse près | 15 | id 455 et 499 : agnes.barbe455@free.fr / AGNES.BARBE455@FREE.FR | majeur |
| A06 | | | | | | |
| A07 | | | | | | |
| A08 | | | | | | |
| A09 | | | | | | |
| A10 | | | | | | |
| A11 | | | | | | |
| A12 | | | | | | |
| A13 | | | | | | |
| A14 | | | | | | |
| A15 | | | | | | |