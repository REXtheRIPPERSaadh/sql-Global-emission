use energydb2;

-- What is the total emission per country for the most recent year available?
SELECT country, SUM(emission) AS total_emission
FROM emission_3
WHERE year = (SELECT MAX(year) FROM emission_3)
GROUP BY country
ORDER BY total_emission DESC;

-- What are the top 5 countries by GDP in the most recent year?
SELECT Country, year, Value AS GDP
FROM gdp_3
WHERE year = (SELECT MAX(year) FROM gdp_3)
ORDER BY GDP DESC
LIMIT 5;

-- Compare energy production and consumption by country and year. 
SELECT 
    p.country,
    p.year,
    p.energy,
    c.consumption,
    p.production
FROM production_3 AS p
JOIN consum_3 AS c
    ON p.country = c.country
   AND p.year = c.year
   AND p.energy = c.energy
ORDER BY p.production DESC;

-- Which energy types contribute most to emissions across all countries?
SELECT 
    `energy_type`,
    SUM(emission) AS total_emission
FROM emission_3
GROUP BY `energy_type`
ORDER BY total_emission DESC;

-- How have global emissions changed year over year?
SELECT 
    year,
    SUM(emission) AS total_emission
FROM emission_3
GROUP BY year
ORDER BY year ASC;


-- What is the trend in GDP for each country over the given years?
SELECT Country,year,value AS gdp
FROM gdp_3
ORDER BY gdp desc,year;


-- How has population growth affected total emissions in each country?
SELECT 
    p.countries,
    p.year,
    SUM(e.emission) AS total_emission,
    p.value AS population
FROM population_3 p
JOIN emission_3 e
    ON p.countries = e.country
   AND p.year = e.year
GROUP BY p.countries, p.year, p.value
ORDER BY p.countries, p.year;

-- Has energy consumption increased or decreased over the years for major economies?
SELECT 
    me.country,
    c.year,
    SUM(c.consumption) AS total_consumption
FROM consumption AS c
JOIN (
    SELECT 
        country,
        SUM(value) AS total_gdp
    FROM gdp_3
    GROUP BY country
    ORDER BY total_gdp DESC
    LIMIT 5
) AS me
ON c.country = me.country
GROUP BY c.year, me.country
ORDER BY c.year DESC, me.country;

-- What is the average yearly change in emissions per capita for each country?
WITH emissionchanges AS (
    SELECT 
        country,
        year,
        `per_capita_emission`,
        LAG(`per_capita_emission`) OVER (
            PARTITION BY country 
            ORDER BY year
        ) AS pre_year_emission
    FROM emission_3
)
SELECT 
    country,
    ROUND(AVG(`per_capita_emission` - pre_year_emission), 2) 
        AS avg_year_percapita_change
FROM emissionchanges
WHERE pre_year_emission IS NOT NULL
GROUP BY country
ORDER BY avg_year_percapita_change DESC;

-- What is the emission-to-GDP ratio for each country by year?
SELECT 
    e.country,
    e.year,
    ROUND(SUM(e.emission) / SUM(g.value), 4) AS emission_gdp_ratio
FROM emission_3 e
JOIN gdp_3 g
    ON e.country = g.country
   AND e.year = g.year
GROUP BY e.country, e.year
ORDER BY e.country, e.year;

-- What is the energy consumption per capita for each country over the last decade?
WITH recent_years AS (
    SELECT MAX(year) AS max_year 
    FROM consum_3
),
consumption_data AS (
    SELECT 
        c.country, 
        c.year, 
        c.consumption, 
        p.value AS population
    FROM consum_3 c
    JOIN population_3 p
        ON c.country = p.countries 
       AND c.year = p.year
    WHERE c.year >= (SELECT max_year - 9 FROM recent_years)
)
SELECT 
    country,
    year,
    ROUND(SUM(consumption) / SUM(population), 4) AS consumption_per_capita
FROM consumption_data
GROUP BY country, year
ORDER BY consumption_per_capita DESC;

-- How does energy production per capita vary across countries?
SELECT 
    p.countries,
    ROUND(SUM(p1.production) / SUM(p.value), 4) AS production_percapita
FROM population_3 AS p
JOIN production_3 AS p1
    ON p.countries = p1.country
   AND p.year = p1.year
GROUP BY p.countries
ORDER BY production_percapita DESC;

-- Which countries have the highest energy consumption relative to GDP?
SELECT 
    c.country,
    ROUND(SUM(c.consumption) / SUM(g.value), 4) AS relative_consumption_for_gdp
FROM consum_3 c
JOIN gdp_3 g
    ON c.country = g.country
   AND c.year = g.year
GROUP BY c.country
ORDER BY relative_consumption_for_gdp DESC;

-- What are the top 10 countries by population and how do their emissions compare?
SELECT 
    p.countries,
    SUM(p.value) AS total_population,
    SUM(e.emission) AS total_emission
FROM population_3 p
JOIN emission_3 e
    ON p.countries = e.country
   AND p.year = e.year
GROUP BY p.countries
ORDER BY total_population DESC
LIMIT 10;
 -- What is the global share (%) of emissions by country?
WITH total_emission_percountry AS (
    SELECT country, SUM(emission) AS total_emission
    FROM emission_3
    GROUP BY country
)
SELECT country,
       ROUND(total_emission * 100.0 / 
            (SELECT SUM(emission) FROM emission_3), 2) AS share
FROM total_emission_percountry
ORDER BY share DESC;
-- What is the global average GDP, emission, and population by year?
SELECT 
    p.year,
    AVG(p.value) AS avg_population,
    AVG(e.emission) AS avg_emission,
    AVG(g.value) AS avg_gdp
FROM population_3 p
JOIN emission_3 e 
    ON p.countries = e.country 
   AND p.year = e.year
JOIN gdp_3 g
    ON p.countries = g.country 
   AND p.year = g.year
GROUP BY p.year
ORDER BY p.year;
