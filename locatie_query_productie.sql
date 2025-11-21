-- Productie query met alle locatie methoden getest in COALESCE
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
    -- Locatie: Test alle mogelijke methoden via COALESCE
    COALESCE(
        -- Methode 1: Via locatie tabel (standaard join)
        l.naam,
        -- Methode 2: Direct uit object tabel
        o.ref_lokatie,
        -- Methode 3: Via am_value custom fields (verschillende mogelijke field IDs)
        (SELECT av.textvalue FROM am_value av 
         INNER JOIN am_field af ON av.fieldid = af.id_auto 
         WHERE av.entityid = o.asset_id AND af.id = 'location'),
        (SELECT av.textvalue FROM am_value av 
         INNER JOIN am_field af ON av.fieldid = af.id_auto 
         WHERE av.entityid = o.asset_id AND af.id = 'lokatie'),
        (SELECT av.textvalue FROM am_value av 
         INNER JOIN am_field af ON av.fieldid = af.id_auto 
         WHERE av.entityid = o.asset_id AND af.id = 'locatie'),
        -- Methode 4: Via alternatieve join (als ref_lokatie een naam match is)
        l2.naam,
        -- Methode 5: Via parent object locatie
        lp.naam,
        op.ref_lokatie,
        -- Fallback: Toon tenminste het ID als er geen naam is
        CAST(o.ref_lokatieid AS VARCHAR),
        'Onbekend'
    ) AS Locatie
FROM 
    [object] o
    -- Standaard join met locatie tabel via ref_lokatieid
    LEFT JOIN locatie l ON o.ref_lokatieid = l.unid
    -- Alternatieve join: probeer locatie te vinden via ref_lokatie naam
    LEFT JOIN locatie l2 ON o.ref_lokatie = l2.naam
    -- Parent object join (als object een parent heeft die locatie heeft)
    LEFT JOIN [object] op ON o.ref_parentid = op.unid
    LEFT JOIN locatie lp ON op.ref_lokatieid = lp.unid
WHERE 
    o.type = 'ASSET'
    AND o.ref_naam IS NOT NULL
