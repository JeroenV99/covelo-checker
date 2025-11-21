-- Query om alle manieren om locatie op te halen te testen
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
    -- Test alle manieren om locatie op te halen:
    l.unid AS Locatie_UNID,
    l.naam AS Locatie_naam_van_tabel,
    o.ref_lokatie AS Locatie_direct_veld,
    o.ref_lokatieid AS Locatie_ID_referentie,
    -- Locatie uit am_value (als deze bestaat)
    (SELECT av.textvalue FROM am_value av 
     INNER JOIN am_field af ON av.fieldid = af.id_auto 
     WHERE av.entityid = o.asset_id AND af.id = 'location') AS Locatie_am_value_location,
    (SELECT av.textvalue FROM am_value av 
     INNER JOIN am_field af ON av.fieldid = af.id_auto 
     WHERE av.entityid = o.asset_id AND af.id = 'locatie') AS Locatie_am_value_locatie,
    (SELECT av.textvalue FROM am_value av 
     INNER JOIN am_field af ON av.fieldid = af.id_auto 
     WHERE av.entityid = o.asset_id AND af.id = 'lokatie') AS Locatie_am_value_lokatie,
    -- Combinatie: probeer alle opties
    COALESCE(
        l.naam, 
        o.ref_lokatie,
        (SELECT av.textvalue FROM am_value av 
         INNER JOIN am_field af ON av.fieldid = af.id_auto 
         WHERE av.entityid = o.asset_id AND af.id = 'location'),
        (SELECT av.textvalue FROM am_value av 
         INNER JOIN am_field af ON av.fieldid = af.id_auto 
         WHERE av.entityid = o.asset_id AND af.id = 'locatie'),
        (SELECT av.textvalue FROM am_value av 
         INNER JOIN am_field af ON av.fieldid = af.id_auto 
         WHERE av.entityid = o.asset_id AND af.id = 'lokatie'),
        CAST(o.ref_lokatieid AS VARCHAR)  -- Als laatste redmiddel, toon het ID
    ) AS Locatie_FINAL
FROM 
    [object] o
    LEFT JOIN locatie l ON o.ref_lokatieid = l.unid
WHERE 
    o.type = 'ASSET'
    AND o.ref_naam IS NOT NULL
