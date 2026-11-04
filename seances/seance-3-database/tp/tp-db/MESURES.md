# Mesures de performances et Indexation 

## Recherche par titre exact (`titre = 'Item de test 123456'`)

* **Sans index :**
  * Type de nœud : `Seq Scan`
  * Execution Time : `71.030 ms`
* **Avec index (`idx_items_titre`) :**
  * Type de nœud : `Index Scan`
  * Execution Time : `0.385 ms`
* **Facteur d'accélération :** environ 184x plus rapide.

## Cas spécifiques 

### (a) Joker en tête (`LIKE '%123456'`)
* **Résultat :** `Seq Scan` (~ 37 ms).
* **Explication :** Un index B-tree étant trié par le début des chaînes de caractères, PostgreSQL ne peut pas cibler un sous-ensemble de l'arbre quand le préfixe est inconnu et doit effectuer un parcours séquentiel (`Seq Scan`).

### (b) Filtre sur booléen (`disponible`)
* **Résultat :** Pour disponible = true, `Seq Scan` environ 59 ms 
Pour disponible = false, Index scan environ 0.181 ms 
* **Explication :** PostgreSQL utilise l'index uniquement pour la valeur très minoritaire (disponible = FALSE), car lorsque la condition renvoie presque la totalité des lignes (TRUE), un parcours séquentiel reste plus rapide qu'un passage par l'index.

### (c) Joker en fin (`LIKE 'Item de test 123%'`)

* **Résultat :** Index scan environ 44 ms 
* **Explication :** Oui, l'index B-tree est utilisé (Index Scan) car le début de la chaîne est connu, ce qui permet au planificateur de borner précisément la recherche dans la plage correspondante de l'arbre.


