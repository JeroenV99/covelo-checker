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
    -- Test alle mogelijke locatie velden - METHODE 1: Via locatie tabel met ref_lokatieid
    l.naam AS Locatie_Methode1_locatie_tabel_naam,
    l.unid AS Locatie_Methode1_unid,
    o.ref_lokatieid AS Locatie_Methode1_ref_lokatieid,
    -- METHODE 2: Direct uit object tabel
    o.ref_lokatie AS Locatie_Methode2_ref_lokatie,
    -- METHODE 3: Via am_value (custom field voor locatie)
    (SELECT av.textvalue FROM am_value av 
     INNER JOIN am_field af ON av.fieldid = af.id_auto 
     WHERE av.entityid = o.asset_id AND af.id = 'location') AS Locatie_Methode3_am_value_location,
    (SELECT av.textvalue FROM am_value av 
     INNER JOIN am_field af ON av.fieldid = af.id_auto 
     WHERE av.entityid = o.asset_id AND af.id = 'lokatie') AS Locatie_Methode3_am_value_lokatie,
    (SELECT av.textvalue FROM am_value av 
     INNER JOIN am_field af ON av.fieldid = af.id_auto 
     WHERE av.entityid = o.asset_id AND af.id = 'locatie') AS Locatie_Methode3_am_value_locatie,
    -- METHODE 4: Via andere mogelijke joins (als er andere relaties zijn)
    l2.naam AS Locatie_Methode4_alternatieve_join,
    -- METHODE 5: Via parent/child relaties
    op.ref_lokatie AS Locatie_Methode5_parent_ref_lokatie,
    lp.naam AS Locatie_Methode5_parent_locatie_naam,
    -- FINALE RESULTATEN: Test verschillende COALESCE combinaties
    COALESCE(l.naam, o.ref_lokatie) AS Locatie_FINAL_standaard,
    COALESCE(
        l.naam, 
        o.ref_lokatie,
        (SELECT av.textvalue FROM am_value av 
         INNER JOIN am_field af ON av.fieldid = af.id_auto 
         WHERE av.entityid = o.asset_id AND af.id = 'location'),
        (SELECT av.textvalue FROM am_value av 
         INNER JOIN am_field af ON av.fieldid = af.id_auto 
         WHERE av.entityid = o.asset_id AND af.id = 'lokatie'),
        (SELECT av.textvalue FROM am_value av 
         INNER JOIN am_field af ON av.fieldid = af.id_auto 
         WHERE av.entityid = o.asset_id AND af.id = 'locatie'),
        lp.naam,
        op.ref_lokatie
    ) AS Locatie_FINAL_alle_methoden
FROM 
    [object] o
    -- Standaard join met locatie tabel
    LEFT JOIN locatie l ON o.ref_lokatieid = l.unid
    -- Alternatieve join (als er andere relaties zijn)
    LEFT JOIN locatie l2 ON o.ref_lokatie = l2.naam
    -- Parent object join (als object een parent heeft)
    LEFT JOIN [object] op ON o.ref_parentid = op.unid
    LEFT JOIN locatie lp ON op.ref_lokatieid = lp.unid
WHERE 
    o.type = 'ASSET'
    AND o.ref_naam IS NOT NULL
