# Revue du schéma

La colonne « Avant » décrit l'état du DDL avant la relecture. La colonne « OK / KO »
indique l'état après mes corrections.

| Point de contrôle | Avant | OK / KO | Ce que j'ai corrigé |
|---|---|---|---|
| Chaque table a une clé primaire | OK, mais certaines étaient déclarées inline | OK | J'ai conservé les clés primaires de toutes les tables et je les ai nommées : `pk_users`, `pk_items`, `pk_reservations`, `pk_tags`, `pk_item_tags` et `pk_avis`. |
| Les clés étrangères sont déclarées avec `REFERENCES` | OK | OK | Les clés étrangères existaient déjà. Je les ai regroupées dans des contraintes nommées (`fk_items_owner`, `fk_reservations_item`, `fk_reservations_borrower`, etc.). |
| Les `ON DELETE` sont explicites et cohérents avec le métier | KO : `borrower_id` n'avait pas de `ON DELETE` explicite | OK | J'ai ajouté `ON DELETE RESTRICT` pour conserver l'historique des réservations. Les suppressions des dépendances directes restent en `CASCADE`. |
| La règle « un seul avis par réservation » est garantie par une contrainte `UNIQUE` | OK | OK | La contrainte `UNIQUE` existait déjà. Je l'ai nommée `uq_avis_reservation_id`. |
| La note est bornée par un `CHECK (note BETWEEN 1 AND 5)` | OK | OK | Le `CHECK` existait déjà. Je l'ai nommé `chk_avis_note`. |
| La table de liaison item/tag a une clé primaire composite | OK | OK | `pk_item_tags` garantit déjà l'unicité de la paire `(item_id, tag_id)`. |
| Le libellé de tag est `UNIQUE` | OK | OK | La contrainte existait déjà. Je l'ai conservée sous le nom `uq_tags_label`. |
| Les contraintes sont nommées | KO : plusieurs contraintes étaient inline et anonymes | OK | J'ai donné un nom à toutes les clés primaires, clés étrangères, contraintes `CHECK`, `UNIQUE` et `EXCLUDE`. |
| Des index existent sur les clés étrangères | OK dans la version v2 | OK | Les index existants couvrent `owner_id`, `item_id`, `borrower_id`, `item_tags.item_id`, `item_tags.tag_id` et `avis.reservation_id`. |
| Le non-chevauchement est réellement garanti (contrainte) ou explicitement laissé à l'applicatif | OK | OK | La contrainte `ex_reservations_no_overlap` utilise `EXCLUDE USING GIST` pour interdire les chevauchements de réservations actives d'un même item. |
| Aucun type flottant pour un montant, aucun `TIMESTAMP` sans fuseau | OK | OK | Le DDL utilisait déjà `NUMERIC(10,2)` pour `tarif_jour` et `TIMESTAMPTZ` pour les dates horaires ; je les ai conservés. |

## Choix métier pour les suppressions

La suppression d'un propriétaire ou d'un item supprime ses dépendances directement rattachées. En
revanche, la suppression d'un emprunteur est refusée (`ON DELETE RESTRICT`) afin de ne pas effacer
l'historique des réservations.

## Vérification

Le script [`sql/tests-contraintes.sql`](sql/tests-contraintes.sql) exècute cinq insertions
volontairement invalides. Chaque erreur est capturée et son nom de contrainte est comparé au nom
attendu : `chk_avis_note`, `uq_avis_reservation_id`, `uq_tags_label`,
`fk_avis_reservation` et `ex_reservations_no_overlap`.

## Réponse étape 2 

supprimer un compte ne doit pas effacer l historique des prêts des autres utilisateurs il faudrait garder le refus par defaut sur borrower id (pas de on delete cascade). cependant le refus peut poser un probleme car cela signfie qu un utilisateur ne pourra jamais supprimer son compte (rgpd etc) 

on remarque que pour l etape 4, une fois avoir obtenu une erreur dans la transaction, on ne peut plus continuer les requêtes ni faire de commit sans faire un rollback