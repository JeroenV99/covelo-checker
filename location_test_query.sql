-- Test query om alle manieren te testen om de locatie van PC's op te halen
-- Deze query test alle mogelijke locatievelden en joins

SELECT 
    o.ref_naam AS ComputerName,
    o.asset_id,
    o.unid AS object_unid,
    
    -- Aankoopdatum uit am_value
    (SELECT av.textvalue FROM am_value av 
     INNER JOIN am_field af ON av.fieldid = af.id_auto 
     WHERE av.entityid = o.asset_id AND af.id = 'purchase-date') AS Aankoopdatum,
    
    -- Afschrijftermijn uit am_value
    (SELECT av.textvalue FROM am_value av 
     INNER JOIN am_field af ON av.fieldid = af.id_auto 
     WHERE av.entityid = o.asset_id AND af.id = 'depreciation') AS Afschrijftermijn,
    
    -- PC model uit am_value
    (SELECT av.textvalue FROM am_value av 
     INNER JOIN am_field af ON av.fieldid = af.id_auto 
     WHERE av.entityid = o.asset_id AND af.id = 'personal-computer_type') AS PCmodel,
    
    CASE 
        WHEN o.ref_archiefredenid IS NOT NULL THEN 'Ja'
        ELSE 'Nee'
    END AS Archived,
    
    -- TEST ALLE MOGELIJKE LOCATIEVELDEN:
    
    -- 1. Locatie uit locatie tabel via LEFT JOIN (huidige methode)
    l.unid AS locatie_unid,
    l.naam AS Locatie_van_locatie_tabel,
    l.id AS locatie_id,
    l.code AS locatie_code,
    
    -- 2. Locatie direct uit object tabel
    o.ref_lokatie AS Locatie_van_object_ref_lokatie,
    o.ref_lokatieid AS object_ref_lokatieid,
    
    -- 3. COALESCE zoals in originele query
    COALESCE(l.naam, o.ref_lokatie) AS Locatie_COALESCE,
    
    -- 4. Test alle mogelijke velden uit object tabel die locatie kunnen bevatten
    o.ref_lokatieid AS ref_lokatieid,
    o.ref_lokatie AS ref_lokatie,
    
    -- 5. Test of er andere joins nodig zijn (bijv. via asset tabel)
    -- Mogelijk is er een asset tabel die ook locatie info heeft
    a.unid AS asset_unid,
    a.ref_lokatie AS asset_ref_lokatie,
    a.ref_lokatieid AS asset_ref_lokatieid,
    
    -- 6. Test locatie uit am_value (custom fields)
    (SELECT av.textvalue FROM am_value av 
     INNER JOIN am_field af ON av.fieldid = af.id_auto 
     WHERE av.entityid = o.asset_id AND af.id = 'location') AS Locatie_van_am_value_location,
    
    (SELECT av.textvalue FROM am_value av 
     INNER JOIN am_field af ON av.fieldid = af.id_auto 
     WHERE av.entityid = o.asset_id AND af.id = 'lokatie') AS Locatie_van_am_value_lokatie,
    
    -- 7. Test alle am_value velden die mogelijk locatie bevatten
    (SELECT STRING_AGG(af.id + ': ' + av.textvalue, '; ') 
     FROM am_value av 
     INNER JOIN am_field af ON av.fieldid = af.id_auto 
     WHERE av.entityid = o.asset_id 
     AND (af.id LIKE '%location%' OR af.id LIKE '%lokatie%' OR af.naam LIKE '%locatie%' OR af.naam LIKE '%location%')) AS Alle_locatie_am_values,
    
    -- 8. Debug info: toon alle relevante IDs
    o.ref_lokatieid AS debug_ref_lokatieid,
    l.unid AS debug_locatie_unid,
    CASE WHEN o.ref_lokatieid IS NULL THEN 'ref_lokatieid is NULL' 
         WHEN l.unid IS NULL THEN 'locatie join faalt' 
         ELSE 'join OK' END AS debug_join_status

FROM 
    [object] o
    LEFT JOIN locatie l ON o.ref_lokatieid = l.unid
    LEFT JOIN asset a ON o.asset_id = a.unid
WHERE 
    o.type = 'ASSET'
    AND o.ref_naam IS NOT NULL
ORDER BY 
    o.ref_naam
