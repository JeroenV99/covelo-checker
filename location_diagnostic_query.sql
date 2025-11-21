-- Diagnostische query om te zien waarom locatie NULL is
-- Deze query helpt te begrijpen welke velden gevuld zijn en welke niet

SELECT 
    o.ref_naam AS ComputerName,
    o.asset_id,
    
    -- Check of ref_lokatieid bestaat en wat de waarde is
    o.ref_lokatieid,
    CASE WHEN o.ref_lokatieid IS NULL THEN 'NULL' ELSE 'Heeft waarde' END AS ref_lokatieid_status,
    
    -- Check of ref_lokatie bestaat en wat de waarde is
    o.ref_lokatie,
    CASE WHEN o.ref_lokatie IS NULL OR o.ref_lokatie = '' THEN 'NULL/Leeg' ELSE 'Heeft waarde' END AS ref_lokatie_status,
    
    -- Check of locatie tabel join werkt
    l.unid AS locatie_unid,
    l.naam AS locatie_naam,
    CASE WHEN l.unid IS NULL THEN 'Join faalt (geen match)' ELSE 'Join werkt' END AS locatie_join_status,
    
    -- Test verschillende COALESCE combinaties
    COALESCE(l.naam, o.ref_lokatie, 'ONBEKEND') AS Locatie_test1,
    COALESCE(o.ref_lokatie, l.naam, 'ONBEKEND') AS Locatie_test2,
    COALESCE(l.naam, o.ref_lokatie) AS Locatie_test3,
    
    -- Toon alle velden uit locatie tabel voor debugging
    l.id AS locatie_id,
    l.code AS locatie_code,
    l.naam AS locatie_naam_full,
    
    -- Check of er andere locatie-gerelateerde velden zijn in object tabel
    (SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS 
     WHERE TABLE_NAME = 'object' AND COLUMN_NAME LIKE '%lokatie%' OR COLUMN_NAME LIKE '%location%') AS mogelijke_locatie_velden

FROM 
    [object] o
    LEFT JOIN locatie l ON o.ref_lokatieid = l.unid
WHERE 
    o.type = 'ASSET'
    AND o.ref_naam IS NOT NULL
    -- Filter op eerste 10 voor test
    -- AND o.ref_naam IN (SELECT TOP 10 ref_naam FROM [object] WHERE type = 'ASSET' AND ref_naam IS NOT NULL)
ORDER BY 
    o.ref_naam
