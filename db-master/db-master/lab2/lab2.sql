/* Lab2, Anton Olsson (antol256) and Erik Lidberg (erlid709)*/
/*1. List all employees, i.e., all tuples in the jbemployee relation.*/
SELECT *
FROM jbemployee;

/*10	Ross, Stanley	15908	199	1927	1945
11	Ross, Stuart	12067		1931	1932
13	Edwards, Peter	9000	199	1928	1958
26	Thompson, Bob	13000	199	1930	1970
32	Smythe, Carol	9050	199	1929	1967
33	Hayes, Evelyn	10100	199	1931	1963
35	Evans, Michael	5000	32	1952	1974
37	Raveen, Lemont	11985	26	1950	1974
55	James, Mary	12000	199	1920	1969
98	Williams, Judy	9000	199	1935	1969
129	Thomas, Tom	10000	199	1941	1962
157	Jones, Tim	12000	199	1940	1960
199	Bullock, J.D.	27000		1920	1920
215	Collins, Joanne	7000	10	1950	1971
430	Brunet, Paul C.	17674	129	1938	1959
843	Schmidt, Herman	11204	26	1936	1956
994	Iwano, Masahiro	15641	129	1944	1970
1110	Smith, Paul	6000	33	1952	1973
1330	Onstad, Richard	8779	13	1952	1971
1523	Zugnoni, Arthur A.	19868	129	1928	1949
1639	Choy, Wanda	11160	55	1947	1970
2398	Wallace, Maggie J.	7880	26	1940	1959
4901	Bailey, Chas M.	8377	32	1956	1975
5119	Bono, Sonny	13621	55	1939	1963
5219	Schwarz, Jason B.	13374	33	1944	1959 */

/*2. List the name of all departments in alphabetical order. Note: by "name" we mean the name attribute in the jbdept relation.*/
SELECT name
FROM jbdept
ORDER BY name;

/*Bargain
Book
Candy
Children's
Children's
Furniture
Giftwrap
Jewelry
Junior Miss
Junior's
Linens
Major Appliances
Men's
Sportswear
Stationary
Toys
Women's
Women's
Women's */

/*3. What parts are not in store? Not that such parts have the value 0 (zero) for the qoh attribute (qoh = quantity on hand).*/
SELECT name, qoh
FROM jbparts
WHERE qoh=0;

/*card reader	0
card punch	0
paper tape reader	0
paper tape punch	0
*/

/*4. List all employees who have a salary between 900 (included) and 10000 (included)?*/
SELECT name, salary
FROM jbemployee
WHERE salary>=9000 AND salary<=10000;
/*Edwards, Peter	9000
Smythe, Carol	9050
Williams, Judy	9000
Thomas, Tom	10000
*/

/*5. List all employees together with the age they had when they started working? Hint: use the startyear attribute and calculate age in the SELECT clause.*/
SELECT name, (startyear-birthyear)
FROM jbemployee;

/*Ross, Stanley	18
Ross, Stuart	1
Edwards, Peter	30
Thompson, Bob	40
Smythe, Carol	38
Hayes, Evelyn	32
Evans, Michael	22
Raveen, Lemont	24
James, Mary	49
Williams, Judy	34
Thomas, Tom	21
Jones, Tim	20
Bullock, J.D.	0
Collins, Joanne	21
Brunet, Paul C.	21
Schmidt, Herman	20
Iwano, Masahiro	26
Smith, Paul	21
Onstad, Richard	19
Zugnoni, Arthur A.	21
Choy, Wanda	23
Wallace, Maggie J.	19
Bailey, Chas M.	19
Bono, Sonny	24
Schwarz, Jason B.	15
*/

/*6. List all employees who have a last name ending with "son".*/
SELECT name
FROM jbemployee
WHERE name LIKE "%son,%";

/*'Thompson, Bob'*/

/*7. Which items (note items, not parts) have been delivered by a supplier
called Fisher-Price? Formulate this query by using a subquery in the WHERE clause.*/
SELECT name
FROM jbitem
WHERE supplier IN (SELECT id FROM jbsupplier WHERE name="Fisher-Price");

/*'Maze'
'Squeeze Ball'
'The \'Feel\' Book'*/

/*8. Formulate the same query as above, but without a subquery. * */
SELECT I.name
FROM jbitem AS I, jbsupplier AS S
WHERE I.supplier = S.id AND S.name ="Fisher-Price";

/*Maze
The 'Feel' Book
Squeeze Ball*/

/*9. List all cities that have suppliers located in them. Formulate this query
using a subquery in the WHERE clause*/
SELECT name
FROM jbcity
WHERE id IN (SELECT city from jbsupplier);

/*Amherst
Boston
New York
White Plains
Hickville
Atlanta
Madison
Paxton
Dallas
Denver
Salt Lake City
Los Angeles
San Diego
San Francisco
Seattle */

/*10. What is the name and the color of the parts that are heavier than a card
reader? Formulate this query using a subquery in the WHERE clause.
(The query must not contain the weight of the card reader as a constant;
instead, the weight has to be retrieved within the query.)*/
SELECT name, color
FROM jbparts
WHERE weight> (SELECT weight FROM jbparts WHERE name="card reader");

/*disk drive	black
tape drive	black
line printer	yellow
card punch	gray*/

/*11. Formulate the same query as above, but without a subquery. Again, the
query must not contain the weight of the card reader as a constant.*/
SELECT B.name, B.color
FROM jbparts A, jbparts B
WHERE A.name = "card reader" AND A.weight < B.weight;

/*disk drive	black
tape drive	black
line printer	yellow
card punch	gray*/

/*12. What is the average weight of all black parts? */
#We assume this is taking one of each item dividing by number of individual items involved. So x+y+z+e/4
#But if it takes quantity into account it is AVG(weight*qoh)
SELECT AVG(weight)
FROM jbparts
WHERE color="black";

/*13. For every supplier in Massachusetts (“Mass”), retrieve the name and the
total weight of all parts that the supplier has delivered? Do not forget to
take the quantity of delivered parts into account. Note that one row
should be returned for each supplier.*/
SELECT B.name,SUM(S.quan*P.weight)
FROM jbsupply S, jbparts P, jbsupplier B, jbcity C
WHERE C.state ="Mass" AND C.id=B.city AND S.supplier = B.id AND S.part = P.id
GROUP BY B.name;

/*DEC			3120
Fisher-Price	1135000*/

/*14. Create a new relation with the same attributes as the jbitems relation by
using the CREATE TABLE command where you define every attribute
explicitly (i.e., not as a copy of another table). Then, populate this new
relation with all items that cost less than the average price for all items.
Remember to define the primary key and foreign keys in your table*/
DROP TABLE IF EXISTS tablex CASCADE; #För inlämningen ska denna droppas
CREATE TABLE tablex(
     id INT, name VARCHAR(50), dept INT, price INT, qoh INT UNSIGNED, supplier INT,
     CONSTRAINT pk_tablex PRIMARY KEY(id),
     CONSTRAINT fk_tablex_dept FOREIGN KEY (dept) REFERENCES jbdept(id),
     CONSTRAINT fk_tablex_supplier FOREIGN KEY (supplier) REFERENCES jbsupplier(id)
     );
     INSERT INTO tablex (
        SELECT * FROM jbitem WHERE price < (SELECT AVG(price) FROM jbitem)
    );
     SELECT * FROM tablex;
     
/*11	Wash Cloth	1	75	575	213
19	Bellbottoms	43	450	600	33
21	ABC Blocks	1	198	405	125
23	1 lb Box	10	215	100	42
25	2 lb Box, Mix	10	450	75	42
26	Earrings	14	1000	20	199
43	Maze	49	325	200	89
106	Clock Book	49	198	150	125
107	The 'Feel' Book	35	225	225	89
118	Towels, Bath	26	250	1000	213
119	Squeeze Ball	49	250	400	89
120	Twin Sheet	26	800	750	213
165	Jean	65	825	500	33
258	Shirt	58	650	1200	33 */

/*15. Create a view that contains the items that cost less than the average
price for items. */
DROP VIEW IF EXISTS viewx CASCADE; #För inlämningen ska denna droppas
CREATE VIEW viewx AS
SELECT *
FROM jbitem
WHERE price <(SELECT AVG(price) FROM jbitem);
SELECT * FROM viewx;

/*11	Wash Cloth	1	75	575	213
19	Bellbottoms	43	450	600	33
21	ABC Blocks	1	198	405	125
23	1 lb Box	10	215	100	42
25	2 lb Box, Mix	10	450	75	42
26	Earrings	14	1000	20	199
43	Maze	49	325	200	89
106	Clock Book	49	198	150	125
107	The 'Feel' Book	35	225	225	89
118	Towels, Bath	26	250	1000	213
119	Squeeze Ball	49	250	400	89
120	Twin Sheet	26	800	750	213
165	Jean	65	825	500	33
258	Shirt	58	650	1200	33*/

/* 16. What is the difference between a table and a view? One is static and the
other is dynamic. Which is which and what do we mean by static
respectively dynamic?*/
#A table is static because it has assigned memory space that is stored constantly until changed.
#A view is just a saved select statement. A view doesnt store data but derive data from selected table(s), a view is therefore dynamic.
#So it does not store a seperate copy of the data and uses less space than a table.
#The data of a view can not be modified, a new view must be made. A table can easily be modified and stores data.

/* 17. Create a view that calculates the total cost of each debit, by considering
price and quantity of each bought item. (To be used for charging
customer accounts). The view should contain the sale identifier (debit)
and the total cost. In the query that defines the view, capture the join
condition in the WHERE clause (i.e., do not capture the join in thex
FROM clause by using keywords inner join, right join or left join). */
DROP VIEW IF EXISTS viewy CASCADE; 
CREATE VIEW viewy AS
SELECT S.debit, sum(I.price*S.quantity)
FROM jbsale AS S,jbitem AS I
WHERE S.item = I.id
GROUP BY S.debit;
SELECT * FROM viewy;

/* 100593	21500
100582	20000
100594	988500
100586	29700
100581	250000
100581	600000
100586	543750
100592	780000*/

/*18. Do the same as in the previous point, but now capture the join conditions
in the FROM clause by using only left, right or inner joins. Hence, the
WHERE clause must not contain any join condition in this case. Motivate
why you use type of join you do (left, right or inner), and why this is the
correct one (in contrast to the other types of joins).*/
DROP VIEW IF EXISTS viewb CASCADE; 
CREATE VIEW viewb AS
SELECT debit, sum(price*quantity)
FROM jbsale
INNER JOIN jbitem ON jbitem.id=jbsale.item
GROUP BY debit;
SELECT * FROM viewb;

#Right and left joins might result in NULL rows which is why inner join is the correct choice.
/*100593	21500
100582	20000
100594	988500
100586	29700
100581	250000
100581	600000
100586	543750
100592	780000*/

/*19. Oh no! An earthquake!
a) Remove all suppliers in Los Angeles from the jbsupplier table. This
will not work right away. Instead, you will receive an error with error
code 23000 which you will have to solve by deleting some otherrelated tuples. 
However, do not delete more tuples from other tables
than necessary, and do not change the structure of the tables (i.e.,
do not remove foreign keys). Also, you are only allowed to use “Los
Angeles” as a constant in your queries, not “199” or “900”.*/

DELETE FROM jbsale
WHERE item IN(
	SELECT id FROM jbitem WHERE supplier IN(
		SELECT id FROM jbsupplier WHERE city = (SELECT id FROM jbcity WHERE name = "Los Angeles")));
#Remove the row from jbitem now as we cleared the use of its primary key as foreign keys in last step.
#Remove row if it matches supplier id with Los angeles.
DELETE FROM tablex
WHERE supplier IN(
	SELECT id FROM jbsupplier WHERE city = (SELECT id FROM jbcity WHERE name = "Los Angeles"));
#Remove row if it matches supplier id with Los angeles.
DELETE FROM jbitem
WHERE supplier IN (SELECT id FROM jbsupplier WHERE city = (SELECT id FROM jbcity WHERE name = "Los Angeles"));
#Now when no other tables are dependant on the primary key of jbsupplier we can remove all suppliers
#that have an id that matches with the id of any supplier reciding in los angeles.
DELETE FROM jbsupplier
WHERE city = (SELECT id FROM jbcity WHERE name = "Los Angeles");
#b) Explain what you did and why. EXPLAINED IN STEPS ABOVE
#We start by deleting from jbsale and tablex as their primary keys are used as foreign keys in other tables.
#Once that is done we can remove entries from the other tables to complete the assignment.
#The steps are commented above in more detail.

/*20. An employee has tried to find out which suppliers have delivered items
that have been sold. To this end, the employee has created a view and
a query that lists the number of items sold from a supplier.*/
DROP VIEW IF EXISTS jbsale_supply CASCADE; 

CREATE VIEW jbsale_supply(supplier, item, quantity) AS
SELECT jbsupplier.name, jbitem.name, jbsale.quantity
FROM jbsupplier, jbitem LEFT JOIN jbsale ON jbsale.item = jbitem.id
WHERE jbsupplier.id = jbitem.supplier;
SELECT supplier, sum(quantity)  AS sum FROM jbsale_supply
GROUP BY supplier;

/*Cannon	6
Fisher-Price	NULL
Levi-Strauss	1
Playskool	2
White Stag	4
Whitman's	2*/
