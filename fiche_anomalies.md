# Fiche d'anomalies · Base legacy VéloCité

| ID | Table.colonne | Dimension | Description | Nb | Exemple | Sévérité |
| --- | --- | --- | --- | --- | --- | --- |
| A01 | clients.nom | complétude | Nom du client absent (NULL) | 5 | id 88 : NULL | majeur |
| A02 | clients.prenom | complétude | Prénom du client vide (chaîne vide) | 4 | id 45 : '' | majeur |
| A03 | clients.date_inscription | conformité | Date au format JJ/MM/AAAA au lieu de AAAA-MM-JJ | 40 | id 13 : 28/02/2023 | majeur |
| A04 | clients.date_inscription | conformité | Date au format AAAAMMJJ, sans séparateur | 10 | id 5 : 20180925 | majeur |
| A05 | clients.email | unicité | Même email en double, à la casse près | 15 | id 455 et 499 : agnes.barbe455@free.fr / AGNES.BARBE455@FREE.FR | majeur |
| A06 | clients.email | validité  | Email sans structure minimale x@y.z (@ ou extension manquants) | 12  | id 185 : lucie.guerin185@gmail | majeur |
| A07 | clients.email | validité | Email avec espaces parasites en fin de valeur | 8 | id 9 : raymond.toussaint9@laposte.net (+ espaces) | mineur |
| A08 | clients.telephone | conformité | Téléphone contenant des espaces | 30 | id 28 : 07 57 24 24 14 | mineur |
| A09 | clients.telephone | conformité | Téléphone au format international +33 au lieu de 10 chiffres en 0 | 15 | id 160 : +33648730572 | mineur |
| A10 | velos.type_velo | conformité | Type de vélo hors référentiel (vtc, VAE, elec) | 9 | id 17 : vtc | majeur |
| A11 | clients.id_agence | intégrité | Client rattaché à une agence qui n'existe pas | 7 | id 41 : agence 42 | bloquant |
| A12 | locations.id_client | intégrité | Location rattachée à un client qui n'existe pas | 11 | id 169 : client 994 | bloquant |
| A13 | locations.id_velo | intégrité | Location rattachée à un vélo qui n'existe pas | 6 | id 540 : vélo 532 | bloquant |
| A14 | locations.date_fin | cohérence | Location qui se termine avant d'avoir commencé (date_fin < date_debut) | 8 | id 425 : début 2025-05-29, fin 2025-05-27 | majeur |
| A15 | locations.montant | validité | Montant négatif | 7 | id 1977 : -34.12 | majeur |
| A16 | locations.montant | validité | Montant supérieur à 500 € | 3 | id 2562 : 9999.99 | majeur |
| A17 | locations.montant | complétude | Location terminée (date_fin renseignée) sans montant | 5 | id 1689 : fin 2024-05-10, montant NULL | majeur |
| A18 | locations.date_fin | cohérence | Location jamais clôturée : sans date de fin ni montant, ouverte depuis plus de 50 jours à la date d'extraction | 20 | id ??? : début ???, fin NULL | majeur |
| A18 | locations.date_fin | cohérence | Location jamais clôturée : sans date de fin ni montant, ouverte depuis plus de 50 jours à la date d'extraction | 20 | id 132 : début 2024-01-05, fin NULL | majeur |
| A20 | clients.date_naissance | validité | Date de naissance antérieure à 1900 (âge impossible) | 3 | id 26 : 1875-07-04 | majeur |
| A21 | clients.date_naissance | validité | Date de naissance dans le futur | 3 | id 51 : 2030-01-15 | majeur |
| A22 | velos.numero_serie | unicité | Numéro de série porté par plusieurs vélos | 4 | VC-2018-00188 : vélos id 56 et 188 | majeur |