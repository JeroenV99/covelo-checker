-- Eenvoudige verbeterde versie van de originele query
-- Test verschillende manieren om locatie op te halen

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
    
    -- LOCATIE: Test alle mogelijke combinaties
    -- Methode 1: Probeer eerst locatie tabel, dan ref_lokatie, dan am_value
    COALESCE(
        NULLIF(l.naam, ''),                      -- Van locatie tabel (NULL als leeg)
        NULLIF(o.ref_lokatie, ''),               -- Direct van object tabel (NULL als leeg)
        (SELECT TOP 1 NULLIF(av.textvalue, '') FROM am_value av 
         INNER JOIN am_field af ON av.fieldid = af.id_auto 
         WHERE av.entityid = o.asset_id 
         AND (af.id IN ('location', 'lokatie') OR af.id LIKE '%location%' OR af.id LIKE '%lokatie%')
         AND av.textvalue IS NOT NULL 
         AND av.textvalue != '')                 -- Van am_value custom fields
    ) AS Locatie

FROM 
    [object] o
    LEFT JOIN locatie l ON o.ref_lokatieid = l.unid
WHERE 
    o.type = 'ASSET'
    AND o.ref_naam IS NOT NULL
ORDER BY 
    o.ref_naam
