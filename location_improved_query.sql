-- Verbeterde query die alle mogelijke manieren test om locatie op te halen
-- Probeert verschillende bronnen en fallbacks

SELECT 
    o.ref_naam AS ComputerName,
    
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
    
    -- LOCATIE: Probeer alle mogelijke bronnen met COALESCE
    -- Prioriteit: 1) locatie.naam, 2) object.ref_lokatie, 3) am_value location fields, 4) asset.ref_lokatie, 5) 'Onbekend'
    COALESCE(
        l.naam,                                    -- Van locatie tabel
        o.ref_lokatie,                            -- Direct van object tabel
        (SELECT TOP 1 av.textvalue FROM am_value av 
         INNER JOIN am_field af ON av.fieldid = af.id_auto 
         WHERE av.entityid = o.asset_id 
         AND (af.id = 'location' OR af.id = 'lokatie' OR af.id LIKE '%location%' OR af.id LIKE '%lokatie%')
         AND av.textvalue IS NOT NULL 
         AND av.textvalue != ''),                -- Van am_value custom fields
        a.ref_lokatie,                            -- Van asset tabel (als die bestaat)
        'Onbekend'                                -- Fallback
    ) AS Locatie,
    
    -- Extra debug kolom om te zien welke bron gebruikt is (optioneel, kan verwijderd worden)
    CASE 
        WHEN l.naam IS NOT NULL THEN 'locatie_tabel'
        WHEN o.ref_lokatie IS NOT NULL AND o.ref_lokatie != '' THEN 'object_ref_lokatie'
        WHEN (SELECT COUNT(*) FROM am_value av 
              INNER JOIN am_field af ON av.fieldid = af.id_auto 
              WHERE av.entityid = o.asset_id 
              AND (af.id = 'location' OR af.id = 'lokatie' OR af.id LIKE '%location%' OR af.id LIKE '%lokatie%')
              AND av.textvalue IS NOT NULL 
              AND av.textvalue != '') > 0 THEN 'am_value'
        WHEN a.ref_lokatie IS NOT NULL THEN 'asset_tabel'
        ELSE 'onbekend'
    END AS Locatie_bron

FROM 
    [object] o
    LEFT JOIN locatie l ON o.ref_lokatieid = l.unid
    LEFT JOIN asset a ON o.asset_id = a.unid
WHERE 
    o.type = 'ASSET'
    AND o.ref_naam IS NOT NULL
ORDER BY 
    o.ref_naam
