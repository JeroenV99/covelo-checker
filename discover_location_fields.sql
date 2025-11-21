-- Query om te ontdekken welke locatie-gerelateerde velden er bestaan in de database
-- Dit helpt te begrijpen waarom locatie NULL is

-- 1. Check welke kolommen in object tabel locatie-gerelateerd zijn
SELECT 
    'object tabel kolommen' AS bron,
    COLUMN_NAME AS veld_naam,
    DATA_TYPE AS data_type,
    IS_NULLABLE AS nullable
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'object'
AND (COLUMN_NAME LIKE '%lokatie%' OR COLUMN_NAME LIKE '%location%' OR COLUMN_NAME LIKE '%loc%')
ORDER BY COLUMN_NAME;

-- 2. Check welke kolommen in locatie tabel bestaan
SELECT 
    'locatie tabel kolommen' AS bron,
    COLUMN_NAME AS veld_naam,
    DATA_TYPE AS data_type,
    IS_NULLABLE AS nullable
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'locatie'
ORDER BY COLUMN_NAME;

-- 3. Check welke am_field IDs mogelijk locatie bevatten
SELECT DISTINCT
    'am_field locatie velden' AS bron,
    af.id AS field_id,
    af.naam AS field_naam,
    af.type AS field_type
FROM am_field af
WHERE af.id LIKE '%location%' 
   OR af.id LIKE '%lokatie%' 
   OR af.naam LIKE '%locatie%' 
   OR af.naam LIKE '%location%'
ORDER BY af.id;

-- 4. Check of er matches zijn tussen object.ref_lokatieid en locatie.unid
SELECT 
    'Join test' AS bron,
    COUNT(*) AS totaal_objecten,
    COUNT(o.ref_lokatieid) AS objecten_met_ref_lokatieid,
    COUNT(l.unid) AS succesvolle_joins,
    COUNT(*) - COUNT(l.unid) AS mislukte_joins
FROM [object] o
LEFT JOIN locatie l ON o.ref_lokatieid = l.unid
WHERE o.type = 'ASSET' AND o.ref_naam IS NOT NULL;

-- 5. Toon voorbeeld data van objecten met en zonder locatie
SELECT TOP 10
    'Voorbeeld data' AS bron,
    o.ref_naam AS computer_naam,
    o.ref_lokatieid,
    o.ref_lokatie,
    l.unid AS locatie_unid,
    l.naam AS locatie_naam,
    CASE 
        WHEN l.unid IS NOT NULL THEN 'Join werkt'
        WHEN o.ref_lokatie IS NOT NULL AND o.ref_lokatie != '' THEN 'Alleen ref_lokatie'
        ELSE 'Geen locatie gevonden'
    END AS locatie_status
FROM [object] o
LEFT JOIN locatie l ON o.ref_lokatieid = l.unid
WHERE o.type = 'ASSET' AND o.ref_naam IS NOT NULL
ORDER BY o.ref_naam;
