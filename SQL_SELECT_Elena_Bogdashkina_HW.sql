-- =========================================
-- SQL SELECT Homework
-- Elena Bogdashkina
-- =========================================


-- =========================================
-- Part 1
-- =========================================

-- =========================================
-- Task 1
-- =========================================

-- Condition:
-- The marketing team needs a list of animation movies between 2017 and 2019 
-- with rental rate more than 1, sorted alphabetically

-- Assumptions:
-- 1) Animation = category.name = 'Animation'
-- 2) release_year is in film table
-- 3) rental_rate > 1

-- =============
-- JOIN solution
-- ==============
SELECT f.title
FROM public.film f
JOIN public.film_category fc ON f.film_id = fc.film_id
JOIN public.category c ON fc.category_id = c.category_id
WHERE c.name = 'Animation'
  AND f.release_year BETWEEN 2017 AND 2019
  AND f.rental_rate > 1
ORDER BY f.title ASC;

-- =====================
-- Subquery solution
-- =====================
SELECT f.title
FROM public.film f
WHERE f.film_id IN (
    SELECT fc.film_id
    FROM public.film_category fc
    JOIN public.category c ON fc.category_id = c.category_id
    WHERE c.name = 'Animation'
)
AND f.release_year BETWEEN 2017 AND 2019
AND f.rental_rate > 1
ORDER BY f.title ASC;

-- =====================
-- CTE solution
-- =====================
WITH animation_films AS (
    SELECT f.film_id, f.title, f.release_year, f.rental_rate
    FROM public.film f
    JOIN public.film_category fc ON f.film_id = fc.film_id
    JOIN public.category c ON fc.category_id = c.category_id
    WHERE c.name = 'Animation'
)
SELECT title
FROM animation_films
WHERE release_year BETWEEN 2017 AND 2019
  AND rental_rate > 1
ORDER BY title ASC;

-- =====================
-- Comparison
-- =====================

-- JOIN:
-- + Fast and straightforward
-- + Easy for simple joins
-- - Can become complex with many tables

-- Subquery:
-- + Good for filtering logic
-- + Sometimes more readable
-- - Can be less efficient

-- CTE:
-- + Best readability for complex queries
-- + Reusable logic
-- - Can be less performant in some cases

-- Production choice:
-- I would use JOIN for this task because it is simple and efficient.

-- =========================================
-- Task 2
-- =========================================

-- Condition:
-- Calculate the revenue earned by each rental store after March 2017
-- (since April). Include columns: address + address2 as one column, revenue

-- Assumptions:
-- 1) payment_date is used to filter time
-- 2) staff works in one store at a time
-- 3) revenue = SUM(payment.amount)


-- =====================
-- JOIN solution
-- =====================
SELECT 
    a.address || ' ' || COALESCE(a.address2, '') AS full_address,
    SUM(p.amount) AS revenue
FROM public.payment p
JOIN public.staff s ON p.staff_id = s.staff_id
JOIN public.store st ON s.store_id = st.store_id
JOIN public.address a ON st.address_id = a.address_id
WHERE p.payment_date >= '2017-04-01'
GROUP BY full_address
ORDER BY revenue DESC;

-- =====================
-- Subquery solution
-- =====================
SELECT
    a.address || ' ' || COALESCE(a.address2, '') AS full_address,
    (
        SELECT SUM(p.amount)
        FROM public.payment p
        INNER JOIN public.staff s
            ON p.staff_id = s.staff_id
        WHERE s.store_id = st.store_id
          AND p.payment_date >= '2017-04-01'
    ) AS revenue
FROM public.store st
INNER JOIN public.address a
    ON st.address_id = a.address_id
WHERE (
    SELECT SUM(p.amount)
    FROM public.payment p
    INNER JOIN public.staff s
        ON p.staff_id = s.staff_id
    WHERE s.store_id = st.store_id
      AND p.payment_date >= '2017-04-01'
) IS NOT NULL
ORDER BY revenue DESC;


-- =====================
-- CTE solution
-- =====================
WITH store_revenue AS (
    SELECT
        s.store_id,
        SUM(p.amount) AS revenue
    FROM public.payment p
    INNER JOIN public.staff s
        ON p.staff_id = s.staff_id
    WHERE p.payment_date >= '2017-04-01'
    GROUP BY s.store_id
)
SELECT
    a.address || ' ' || COALESCE(a.address2, '') AS full_address,
    sr.revenue
FROM store_revenue sr
INNER JOIN public.store st
    ON sr.store_id = st.store_id
INNER JOIN public.address a
    ON st.address_id = a.address_id
ORDER BY sr.revenue DESC;

--=====================
The provided schema does not contain historical staff-store assignment data.
Therefore, I interpreted “last store” as the store associated with the employee’s latest payment in 2017.
--=====================

-- =====================
-- Comparison
-- =====================

-- JOIN:
-- + Straightforward and efficient for this task
-- + Easy to aggregate and join related tables
-- - Can become less readable if query grows

-- Subquery:
-- + Keeps store-level logic separated
-- + Can be intuitive when calculating one metric per entity
-- - Repeats the same subquery twice
-- - Usually less efficient
-- - Harder to maintain

-- CTE:
-- + Good readability
-- + Splits calculation and presentation into separate steps
-- + Easier to extend if more metrics are added later
-- - Slightly longer than JOIN for simple cases

-- Production choice:
-- I would use the CTE or JOIN solution in production.
-- For this task, I would prefer the CTE solution because it separates
-- revenue calculation from address formatting and is easier to maintain.


-- =====================
-- JOIN solution
-- =====================
SELECT
    a.first_name,
    a.last_name,
    COUNT(f.film_id) AS number_of_movies
FROM public.actor a
INNER JOIN public.film_actor fa
    ON a.actor_id = fa.actor_id
INNER JOIN public.film f
    ON fa.film_id = f.film_id
WHERE f.release_year >= 2015
GROUP BY a.actor_id, a.first_name, a.last_name
ORDER BY number_of_movies DESC, a.last_name ASC, a.first_name ASC
LIMIT 5;

-- =====================
-- Subquery solution
-- =====================
SELECT
    a.first_name,
    a.last_name,
    (
        SELECT COUNT(fa.film_id)
        FROM public.film_actor fa
        INNER JOIN public.film f
            ON fa.film_id = f.film_id
        WHERE fa.actor_id = a.actor_id
          AND f.release_year >= 2015
    ) AS number_of_movies
FROM public.actor a
WHERE (
    SELECT COUNT(fa.film_id)
    FROM public.film_actor fa
    INNER JOIN public.film f
        ON fa.film_id = f.film_id
    WHERE fa.actor_id = a.actor_id
      AND f.release_year >= 2015
) > 0
ORDER BY number_of_movies DESC, a.last_name ASC, a.first_name ASC
LIMIT 5;

-- =====================
-- CTE solution
-- =====================
WITH actor_movie_counts AS (
    SELECT
        fa.actor_id,
        COUNT(f.film_id) AS number_of_movies
    FROM public.film_actor fa
    INNER JOIN public.film f
        ON fa.film_id = f.film_id
    WHERE f.release_year >= 2015
    GROUP BY fa.actor_id
)
SELECT
    a.first_name,
    a.last_name,
    amc.number_of_movies
FROM actor_movie_counts amc
INNER JOIN public.actor a
    ON amc.actor_id = a.actor_id
ORDER BY amc.number_of_movies DESC, a.last_name ASC, a.first_name ASC
LIMIT 5;

-- =====================
-- Comparison
-- =====================

-- JOIN:
-- + Straightforward and efficient
-- + Easy to understand for classic many-to-many relationships
-- - Can become longer when business logic grows

-- Subquery:
-- + Separates counting logic per actor
-- + Can be intuitive conceptually
-- - Repeats the same subquery
-- - Usually less efficient
-- - Harder to maintain

-- CTE:
-- + Best readability
-- + Clearly separates aggregation from final output
-- + Easy to extend later
-- - Slightly longer for a simple case

-- Production choice:
-- I would use the CTE solution in production because it is clear,
-- maintainable, and separates aggregation logic from presentation.

-- =========================================
-- Task 4
-- =========================================

-- Condition:
-- Show number of Drama, Travel, Documentary films per year
-- Include columns: release_year, number_of_drama_movies,
-- number_of_travel_movies, number_of_documentary_movies
-- Sort by release_year DESC

-- Assumptions:
-- 1) Genre is stored in public.category.name
-- 2) Films are linked through public.film_category
-- 3) release_year is from public.film


-- =====================
-- JOIN solution
-- =====================
SELECT
    f.release_year,

    COUNT(CASE WHEN c.name = 'Drama' THEN 1 END) AS number_of_drama_movies,
    COUNT(CASE WHEN c.name = 'Travel' THEN 1 END) AS number_of_travel_movies,
    COUNT(CASE WHEN c.name = 'Documentary' THEN 1 END) AS number_of_documentary_movies

FROM public.film f
JOIN public.film_category fc
    ON f.film_id = fc.film_id
JOIN public.category c
    ON fc.category_id = c.category_id

GROUP BY f.release_year
ORDER BY f.release_year DESC;

-- =====================
-- Subquery solution
-- =====================
SELECT
    y.release_year,

    (
        SELECT COUNT(*)
        FROM public.film f
        INNER JOIN public.film_category fc
            ON f.film_id = fc.film_id
        INNER JOIN public.category c
            ON fc.category_id = c.category_id
        WHERE f.release_year = y.release_year
          AND c.name = 'Drama'
    ) AS number_of_drama_movies,

    (
        SELECT COUNT(*)
        FROM public.film f
        INNER JOIN public.film_category fc
            ON f.film_id = fc.film_id
        INNER JOIN public.category c
            ON fc.category_id = c.category_id
        WHERE f.release_year = y.release_year
          AND c.name = 'Travel'
    ) AS number_of_travel_movies,

    (
        SELECT COUNT(*)
        FROM public.film f
        INNER JOIN public.film_category fc
            ON f.film_id = fc.film_id
        INNER JOIN public.category c
            ON fc.category_id = c.category_id
        WHERE f.release_year = y.release_year
          AND c.name = 'Documentary'
    ) AS number_of_documentary_movies

FROM (
    SELECT DISTINCT public.film.release_year
    FROM public.film
) y
ORDER BY y.release_year DESC;

-- =====================
-- CTE solution
-- =====================
WITH yearly_category_counts AS (
    SELECT
        f.release_year,
        c.name AS category_name,
        COUNT(*) AS movie_count
    FROM public.film f
    INNER JOIN public.film_category fc
        ON f.film_id = fc.film_id
    INNER JOIN public.category c
        ON fc.category_id = c.category_id
    WHERE c.name IN ('Drama', 'Travel', 'Documentary')
    GROUP BY f.release_year, c.name
)
SELECT
    ycc.release_year,
    SUM(CASE WHEN ycc.category_name = 'Drama' THEN ycc.movie_count ELSE 0 END) AS number_of_drama_movies,
    SUM(CASE WHEN ycc.category_name = 'Travel' THEN ycc.movie_count ELSE 0 END) AS number_of_travel_movies,
    SUM(CASE WHEN ycc.category_name = 'Documentary' THEN ycc.movie_count ELSE 0 END) AS number_of_documentary_movies
FROM yearly_category_counts ycc
GROUP BY ycc.release_year
ORDER BY ycc.release_year DESC;

-- =====================
-- Comparison
-- =====================

-- JOIN:
-- + Compact and efficient
-- + Easy to aggregate by year with CASE expressions
-- + Good fit for reporting queries
-- - Can become harder to read if many categories are added

-- Subquery:
-- + Logic is explicit for each category
-- + Easy to understand conceptually
-- - Repeats similar logic multiple times
-- - Less efficient and less maintainable

-- CTE:
-- + Separates counting step from final presentation
-- + Easier to extend for additional categories
-- + Good readability
-- - Slightly longer than the JOIN solution for this task

-- Production choice:
-- I would use the JOIN solution in production for this task because
-- it is compact, efficient, and easy to understand for a fixed set of categories.




-- =========================================
-- Part 2
-- =========================================
-- =========================================
-- Task 1
-- =========================================

-- Condition:
-- Show which three employees generated the most revenue in 2017

-- Assumptions:
-- 1) Employee revenue is calculated as SUM(public.payment.amount) in 2017.
-- 2) Only public.payment.payment_date is used for time filtering, as required.
-- 3) Since the schema does not store staff transfer history between stores,
--    the "last store" is interpreted as the store linked to the employee's latest payment in 2017.
-- 4) If a staff member processed the payment, the payment is assigned to the same store where the staff worked at that moment.
-- 5) Schema name is public.

-- =====================
-- JOIN solution
-- =====================
SELECT
    s.staff_id,
    s.first_name,
    s.last_name,
    st.store_id,
    a.address || ' ' || COALESCE(a.address2, '') AS full_address,
    SUM(p.amount) AS total_revenue
FROM public.payment p
INNER JOIN public.staff s
    ON p.staff_id = s.staff_id
INNER JOIN public.store st
    ON s.store_id = st.store_id
INNER JOIN public.address a
    ON st.address_id = a.address_id
WHERE p.payment_date >= '2017-01-01'
  AND p.payment_date < '2018-01-01'
GROUP BY
    s.staff_id,
    s.first_name,
    s.last_name,
    st.store_id,
    a.address,
    a.address2
ORDER BY total_revenue DESC, s.last_name ASC, s.first_name ASC
LIMIT 3;

-- =====================
-- Subquery solution
-- =====================
SELECT
    s.staff_id,
    s.first_name,
    s.last_name,
    (
        SELECT st.store_id
        FROM public.payment p2
        INNER JOIN public.staff s2
            ON p2.staff_id = s2.staff_id
        INNER JOIN public.store st
            ON s2.store_id = st.store_id
        WHERE p2.staff_id = s.staff_id
          AND p2.payment_date >= '2017-01-01'
          AND p2.payment_date < '2018-01-01'
        ORDER BY p2.payment_date DESC
        LIMIT 1
    ) AS last_store_id,
    (
        SELECT a.address || ' ' || COALESCE(a.address2, '')
        FROM public.payment p3
        INNER JOIN public.staff s3
            ON p3.staff_id = s3.staff_id
        INNER JOIN public.store st2
            ON s3.store_id = st2.store_id
        INNER JOIN public.address a
            ON st2.address_id = a.address_id
        WHERE p3.staff_id = s.staff_id
          AND p3.payment_date >= '2017-01-01'
          AND p3.payment_date < '2018-01-01'
        ORDER BY p3.payment_date DESC
        LIMIT 1
    ) AS full_address,
    (
        SELECT SUM(p4.amount)
        FROM public.payment p4
        WHERE p4.staff_id = s.staff_id
          AND p4.payment_date >= '2017-01-01'
          AND p4.payment_date < '2018-01-01'
    ) AS total_revenue
FROM public.staff s
WHERE (
    SELECT SUM(p5.amount)
    FROM public.payment p5
    WHERE p5.staff_id = s.staff_id
      AND p5.payment_date >= '2017-01-01'
      AND p5.payment_date < '2018-01-01'
) IS NOT NULL
ORDER BY total_revenue DESC, s.last_name ASC, s.first_name ASC
LIMIT 3;

-- =====================
-- CTE solution
-- =====================
WITH staff_revenue AS (
    SELECT
        p.staff_id,
        SUM(p.amount) AS total_revenue
    FROM public.payment p
    WHERE p.payment_date >= '2017-01-01'
      AND p.payment_date < '2018-01-01'
    GROUP BY p.staff_id
),
latest_payment_per_staff AS (
    SELECT
        p.staff_id,
        MAX(p.payment_date) AS latest_payment_date
    FROM public.payment p
    WHERE p.payment_date >= '2017-01-01'
      AND p.payment_date < '2018-01-01'
    GROUP BY p.staff_id
),
staff_last_store AS (
    SELECT
        lps.staff_id,
        s.store_id
    FROM latest_payment_per_staff lps
    INNER JOIN public.payment p
        ON lps.staff_id = p.staff_id
       AND lps.latest_payment_date = p.payment_date
    INNER JOIN public.staff s
        ON p.staff_id = s.staff_id
)
SELECT
    s.staff_id,
    s.first_name,
    s.last_name,
    sls.store_id,
    a.address || ' ' || COALESCE(a.address2, '') AS full_address,
    sr.total_revenue
FROM staff_revenue sr
INNER JOIN public.staff s
    ON sr.staff_id = s.staff_id
INNER JOIN staff_last_store sls
    ON sr.staff_id = sls.staff_id
INNER JOIN public.store st
    ON sls.store_id = st.store_id
INNER JOIN public.address a
    ON st.address_id = a.address_id
ORDER BY sr.total_revenue DESC, s.last_name ASC, s.first_name ASC
LIMIT 3;


-- =====================
-- Comparison
-- =====================

-- JOIN:
-- + Simple and compact
-- + Efficient for straightforward aggregation
-- - Relies on current public.staff.store_id
-- - Does not model "last store" explicitly

-- Subquery:
-- + Captures "last store" logic more explicitly
-- + Easy to explain step by step
-- - Repeats similar logic several times
-- - Less maintainable and potentially less efficient

-- CTE:
-- + Best readability for this task
-- + Separates revenue calculation and last-store logic
-- + Easier to maintain and explain during review
-- - Longer than the JOIN solution

-- Production choice:
-- I would use the CTE solution in production because it clearly separates
-- the business logic into steps and is easier to maintain and explain.

-- =========================================
-- Task 2
-- =========================================

-- Condition:
-- Show top-5 most rented movies and expected audience age

-- Assumptions:
-- 1) Number of rentals is COUNT(public.rental.rental_id)
-- 2) Movies are linked via public.inventory
-- 3) Expected age is derived from public.film.rating
-- 4) Schema name is public


-- =====================
-- JOIN solution
-- =====================
SELECT
    f.title,
    COUNT(r.rental_id) AS number_of_rentals,

    CASE
        WHEN f.rating = 'G' THEN 'all ages'
        WHEN f.rating = 'PG' THEN '10+'
        WHEN f.rating = 'PG-13' THEN '13+'
        WHEN f.rating = 'R' THEN '17+'
        WHEN f.rating = 'NC-17' THEN '18+'
        ELSE 'unknown'
    END AS expected_age

FROM public.film f
INNER JOIN public.inventory i
    ON f.film_id = i.film_id
INNER JOIN public.rental r
    ON i.inventory_id = r.inventory_id

GROUP BY f.film_id, f.title, f.rating
ORDER BY number_of_rentals DESC, f.title ASC
LIMIT 5;

-- =====================
-- Subquery solution
-- =====================
SELECT
    f.title,

    (
        SELECT COUNT(r.rental_id)
        FROM public.inventory i
        INNER JOIN public.rental r
            ON i.inventory_id = r.inventory_id
        WHERE i.film_id = f.film_id
    ) AS number_of_rentals,

    CASE
        WHEN f.rating = 'G' THEN 'all ages'
        WHEN f.rating = 'PG' THEN '10+'
        WHEN f.rating = 'PG-13' THEN '13+'
        WHEN f.rating = 'R' THEN '17+'
        WHEN f.rating = 'NC-17' THEN '18+'
        ELSE 'unknown'
    END AS expected_age

FROM public.film f
WHERE (
    SELECT COUNT(r2.rental_id)
    FROM public.inventory i2
    INNER JOIN public.rental r2
        ON i2.inventory_id = r2.inventory_id
    WHERE i2.film_id = f.film_id
) > 0
ORDER BY number_of_rentals DESC, f.title ASC
LIMIT 5;


-- =====================
-- CTE solution
-- =====================
WITH rental_counts AS (
    SELECT
        i.film_id,
        COUNT(r.rental_id) AS number_of_rentals
    FROM public.inventory i
    INNER JOIN public.rental r
        ON i.inventory_id = r.inventory_id
    GROUP BY i.film_id
)
SELECT
    f.title,
    rc.number_of_rentals,

    CASE
        WHEN f.rating = 'G' THEN 'all ages'
        WHEN f.rating = 'PG' THEN '10+'
        WHEN f.rating = 'PG-13' THEN '13+'
        WHEN f.rating = 'R' THEN '17+'
        WHEN f.rating = 'NC-17' THEN '18+'
        ELSE 'unknown'
    END AS expected_age

FROM rental_counts rc
INNER JOIN public.film f
    ON rc.film_id = f.film_id
ORDER BY rc.number_of_rentals DESC, f.title ASC
LIMIT 5;

-- =====================
-- Comparison
-- =====================

-- JOIN:
-- + Most efficient and straightforward
-- + Easy aggregation
-- - Can be less structured for complex logic

-- Subquery:
-- + Separates counting logic per film
-- + Conceptually clear
-- - Repeats logic
-- - Less efficient
-- - Harder to maintain

-- CTE:
-- + Best readability
-- + Separates aggregation and final selection
-- + Easy to extend
-- - Slightly longer

-- Production choice:
-- I would use the CTE solution in production because it clearly
-- separates rental counting logic and improves readability.


-- =========================================
-- Part 3
-- =========================================
-- =========================================
-- Task 1- V1
-- =========================================
-- Condition:
-- Find actors with the longest inactivity period
-- (gap between latest release_year and current year)

-- Assumptions:
-- 1) Latest activity is determined by MAX(public.film.release_year)
-- 2) Current year is taken from CURRENT_DATE
-- 3) Schema name is public

-- =====================
-- JOIN solution
-- =====================
SELECT
    a.first_name,
    a.last_name,
    MAX(f.release_year) AS last_film_year,
    EXTRACT(YEAR FROM CURRENT_DATE) - MAX(f.release_year) AS inactivity_years
FROM public.actor a
JOIN public.film_actor fa
    ON a.actor_id = fa.actor_id
JOIN public.film f
    ON fa.film_id = f.film_id
GROUP BY a.actor_id, a.first_name, a.last_name
ORDER BY inactivity_years DESC;

-- =====================
-- Subquery solution
-- =====================
SELECT
    a.first_name,
    a.last_name,
    (
        SELECT MAX(f.release_year)
        FROM public.film_actor fa
        INNER JOIN public.film f
            ON fa.film_id = f.film_id
        WHERE fa.actor_id = a.actor_id
    ) AS last_film_year,
    CAST(EXTRACT(YEAR FROM CURRENT_DATE) AS INTEGER) -
    (
        SELECT MAX(f.release_year)
        FROM public.film_actor fa
        INNER JOIN public.film f
            ON fa.film_id = f.film_id
        WHERE fa.actor_id = a.actor_id
    ) AS inactivity_years
FROM public.actor a
WHERE (
    SELECT MAX(f.release_year)
    FROM public.film_actor fa
    INNER JOIN public.film f
        ON fa.film_id = f.film_id
    WHERE fa.actor_id = a.actor_id
) IS NOT NULL
ORDER BY inactivity_years DESC, a.last_name ASC, a.first_name ASC;

-- =====================
-- CTE solution
-- =====================
WITH actor_last_film AS (
    SELECT
        fa.actor_id,
        MAX(f.release_year) AS last_film_year
    FROM public.film_actor fa
    INNER JOIN public.film f
        ON fa.film_id = f.film_id
    GROUP BY fa.actor_id
)
SELECT
    a.first_name,
    a.last_name,
    alf.last_film_year,
    CAST(EXTRACT(YEAR FROM CURRENT_DATE) AS INTEGER) - alf.last_film_year AS inactivity_years
FROM actor_last_film alf
INNER JOIN public.actor a
    ON alf.actor_id = a.actor_id
ORDER BY inactivity_years DESC, a.last_name ASC, a.first_name ASC;

-- =========================================
-- Task 2-V2
-- =========================================

-- Condition:
-- Find actors/actresses who didn't act for a longer period of time than the others.
-- V2: gaps between sequential films per each actor

-- Assumptions:
-- 1) Sequential films are interpreted as sequential unique release years per actor.
-- 2) If an actor has multiple films in the same year, that year is counted once for gap calculation.
-- 3) Schema name is public.


-- =====================
-- JOIN solution
-- =====================
WITH actor_years AS (
    SELECT DISTINCT
        fa.actor_id,
        f.release_year
    FROM public.film_actor fa
    INNER JOIN public.film f
        ON fa.film_id = f.film_id
)
SELECT
    a.first_name,
    a.last_name,
    ay1.release_year AS current_film_year,
    MIN(ay2.release_year) AS next_film_year,
    MIN(ay2.release_year) - ay1.release_year AS gap_years
FROM actor_years ay1
INNER JOIN actor_years ay2
    ON ay1.actor_id = ay2.actor_id
   AND ay2.release_year > ay1.release_year
INNER JOIN public.actor a
    ON ay1.actor_id = a.actor_id
GROUP BY
    a.actor_id,
    a.first_name,
    a.last_name,
    ay1.release_year
ORDER BY gap_years DESC, a.last_name ASC, a.first_name ASC;

-- =====================
-- Subquery solution
-- =====================
SELECT
    a.first_name,
    a.last_name,
    ay.release_year AS current_film_year,
    (
        SELECT MIN(f2.release_year)
        FROM public.film_actor fa2
        INNER JOIN public.film f2
            ON fa2.film_id = f2.film_id
        WHERE fa2.actor_id = ay.actor_id
          AND f2.release_year > ay.release_year
    ) AS next_film_year,
    (
        SELECT MIN(f2.release_year)
        FROM public.film_actor fa2
        INNER JOIN public.film f2
            ON fa2.film_id = f2.film_id
        WHERE fa2.actor_id = ay.actor_id
          AND f2.release_year > ay.release_year
    ) - ay.release_year AS gap_years
FROM (
    SELECT DISTINCT
        fa.actor_id,
        f.release_year
    FROM public.film_actor fa
    INNER JOIN public.film f
        ON fa.film_id = f.film_id
) ay
INNER JOIN public.actor a
    ON ay.actor_id = a.actor_id
WHERE (
    SELECT MIN(f2.release_year)
    FROM public.film_actor fa2
    INNER JOIN public.film f2
        ON fa2.film_id = f2.film_id
    WHERE fa2.actor_id = ay.actor_id
      AND f2.release_year > ay.release_year
) IS NOT NULL
ORDER BY gap_years DESC, a.last_name ASC, a.first_name ASC;

-- =====================
-- CTE solution
-- =====================
WITH actor_years AS (
    SELECT DISTINCT
        fa.actor_id,
        f.release_year
    FROM public.film_actor fa
    INNER JOIN public.film f
        ON fa.film_id = f.film_id
),
next_years AS (
    SELECT
        ay1.actor_id,
        ay1.release_year AS current_film_year,
        MIN(ay2.release_year) AS next_film_year
    FROM actor_years ay1
    INNER JOIN actor_years ay2
        ON ay1.actor_id = ay2.actor_id
       AND ay2.release_year > ay1.release_year
    GROUP BY ay1.actor_id, ay1.release_year
)
SELECT
    a.first_name,
    a.last_name,
    ny.current_film_year,
    ny.next_film_year,
    ny.next_film_year - ny.current_film_year AS gap_years
FROM next_years ny
INNER JOIN public.actor a
    ON ny.actor_id = a.actor_id
ORDER BY gap_years DESC, a.last_name ASC, a.first_name ASC;

-- =====================
-- Comparison
-- =====================

-- JOIN:
-- + Solves the problem without window functions
-- + Can be efficient
-- - Harder to read
-- - More difficult to maintain for complex logic

-- Subquery:
-- + Conceptually easy to explain
-- + Shows how the next sequential year is found
-- - Repeats the same logic multiple times
-- - Less efficient and less maintainable

-- CTE:
-- + Best readability
-- + Separates unique actor years and next-year logic into steps
-- + Easier to explain during review
-- - Slightly longer than other approaches

-- Production choice:
-- I would use the CTE solution in production because it makes the logic
-- of finding sequential gaps much clearer and easier to maintain.

-- Note:
-- Window functions are not used because they are explicitly forbidden by task requirements.
-- Therefore, sequential gaps are calculated using standard SQL constructs only.
