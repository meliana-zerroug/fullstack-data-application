-- requete 1
SELECT * 
FROM items 
WHERE disponible = TRUE AND tarif_jour < 10 
ORDER BY tarif_jour ASC; 

/*
-- resultats 
 id | owner_id |     titre     |       description       | tarif_jour | disponible |          created_at           
----+----------+---------------+-------------------------+------------+------------+-------------------------------
  2 |        1 | Perceuse      | Avec jeu de mèches      |       5.00 | t          | 2026-11-03 17:18:07.239491+00
  1 |        1 | Vélo de ville | Cadre alu, panier avant |       8.50 | t          | 2026-11-03 17:18:07.239491+00

*/

-- requete 2 
SELECT * 
FROM items 
WHERE titre ILIKE '%velo%'; 


/*
-- resultats
 id | owner_id | titre | description | tarif_jour | disponible | created_at 
----+----------+-------+-------------+------------+------------+------------
-- on obtient rien car dans la requête il n'y a pas d'accent sur le e de velo
*/

-- requete 3 
SELECT items.titre, users.display_name
FROM items 
JOIN users ON users.id = items.owner_id; 

/*
--resultats 
     titre      | display_name 
----------------+--------------
 Vélo de ville  | Alice
 Perceuse       | Alice
 Tente 2 places | Bob
 Appareil photo | Bob

*/ 


 --requête 4 

 SELECT 
    items.id, 
    items.titre, 
    COUNT(reservations.id) AS nombre_reservations
FROM items
LEFT JOIN reservations ON items.id = reservations.item_id
GROUP BY items.id, items.titre;

/*
resultats 

 id |     titre      | nombre_reservations 
----+----------------+---------------------
  3 | Tente 2 places |                   1
  4 | Appareil photo |                   1
  2 | Perceuse       |                   0
  1 | Vélo de ville  |                   1

*/

--requête 5 

SELECT 
    users.display_name,
    COUNT(items.id) AS nombre_items,
    ROUND(AVG(items.tarif_jour), 2) AS tarif_moyen
FROM users
JOIN items ON users.id = items.owner_id
GROUP BY users.id, users.display_name; 

/*
Résultats 

 display_name | nombre_items | tarif_moyen 
--------------+--------------+-------------
 Bob          |            2 |       16.00
 Alice        |            2 |        6.75

 */

 --requête 6 

 SELECT 
    items.titre,
    users.display_name AS nom_emprunteur,
    reservations.date_debut,
    reservations.statut
FROM reservations
JOIN items ON reservations.item_id = items.id
JOIN users ON reservations.borrower_id = users.id
WHERE reservations.statut = 'active'
  AND reservations.date_debut > '2026-09-01';

/* 
résultats 

     titre      | nom_emprunteur | date_debut | statut 
----------------+----------------+------------+--------
 Tente 2 places | Alice          | 2026-09-10 | active
 Appareil photo | Chloé          | 2026-09-15 | active

*/ 

-- requête 7 

SELECT titre, tarif_jour 
FROM items 
ORDER BY tarif_jour DESC 
LIMIT 2
OFFSET 1; 

/*
resultats 

     titre      | tarif_jour 
----------------+------------
 Tente 2 places |      12.00
 Vélo de ville  |       8.50

 */ 

 -- requête 8 

 SELECT 
    reservations.id AS reservation_id,
    items.titre,
    items.tarif_jour,
    (reservations.date_fin - reservations.date_debut) AS nombre_jours,
    (reservations.date_fin - reservations.date_debut) * items.tarif_jour AS ca_potentiel
FROM reservations
JOIN items ON reservations.item_id = items.id
WHERE reservations.statut = 'active';

/* 
resultats 

 reservation_id |     titre      | tarif_jour | nombre_jours | ca_potentiel 
----------------+----------------+------------+--------------+--------------
              2 | Tente 2 places |      12.00 |            2 |        24.00
              3 | Appareil photo |      20.00 |            5 |       100.00

*/ 
