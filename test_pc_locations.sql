-- Query om ALLE mogelijke manieren te testen om PC locatie op te halen
-- Alle locatie kolommen worden getoond zodat je kunt zien welke data bevatten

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
    
    -- === ALLE MOGELIJKE LOCATIE VELDEN TESTEN ===
    
    -- Test 1: Direct uit object tabel
    o.ref_lokatie AS Test1_DirectLokatie,
    o.ref_lokatieid AS Test2_LokatieID,
    
    -- Test 2: Via JOIN met locatie tabel op ID
    l.naam AS Test3_LocatieNaam_ViaID,
    l.unid AS Test4_LocatieUNID,
    
    -- Test 3: Via JOIN met locatie tabel op naam (als ref_lokatie een naam bevat)
    l2.naam AS Test5_LocatieNaam_ViaRefLokatie,
    l2.unid AS Test6_LocatieUNID_ViaRefLokatie,
    
    -- Test 4: Locatie uit am_value custom fields (verschillende mogelijke field IDs)
    (SELECT av.textvalue FROM am_value av 
     INNER JOIN am_field af ON av.fieldid = af.id_auto 
     WHERE av.entityid = o.asset_id AND af.id = 'location') AS Test7_Location_Field,
    
    (SELECT av.textvalue FROM am_value av 
     INNER JOIN am_field af ON av.fieldid = af.id_auto 
     WHERE av.entityid = o.asset_id AND af.id = 'locatie') AS Test8_Locatie_Field,
    
    (SELECT av.textvalue FROM am_value av 
     INNER JOIN am_field af ON av.fieldid = af.id_auto 
     WHERE av.entityid = o.asset_id AND af.id = 'site') AS Test9_Site_Field,
    
    (SELECT av.textvalue FROM am_value av 
     INNER JOIN am_field af ON av.fieldid = af.id_auto 
     WHERE av.entityid = o.asset_id AND af.id = 'office') AS Test10_Office_Field,
    
    (SELECT av.textvalue FROM am_value av 
     INNER JOIN am_field af ON av.fieldid = af.id_auto 
     WHERE av.entityid = o.asset_id AND af.id = 'building') AS Test11_Building_Field,
    
    (SELECT av.textvalue FROM am_value av 
     INNER JOIN am_field af ON av.fieldid = af.id_auto 
     WHERE av.entityid = o.asset_id AND af.id LIKE '%location%') AS Test12_AnyLocationField,
    
    (SELECT av.textvalue FROM am_value av 
     INNER JOIN am_field af ON av.fieldid = af.id_auto 
     WHERE av.entityid = o.asset_id AND af.id LIKE '%locatie%') AS Test13_AnyLocatieField,
    
    -- Test 5: Andere mogelijke object velden
    o.ref_vestigingsid AS Test14_VestigingsID,
    o.ref_vestiging AS Test15_Vestiging,
    o.ref_afdelingid AS Test16_AfdelingID,
    o.ref_afdeling AS Test17_Afdeling,
    
    -- Test 6: COALESCE van meerdere bronnen (beste optie als je hebt gevonden welke werkt)
    COALESCE(
        l.naam,                    -- Eerste voorkeur: locatie tabel via ID
        o.ref_lokatie,             -- Tweede voorkeur: direct veld
        l2.naam,                   -- Derde voorkeur: locatie tabel via naam
        (SELECT av.textvalue FROM am_value av 
         INNER JOIN am_field af ON av.fieldid = af.id_auto 
         WHERE av.entityid = o.asset_id AND af.id = 'location'),
        o.ref_vestiging,           -- Als fallback: vestiging
        'Onbekend'                 -- Laatste fallback
    ) AS BestGuess_Locatie
    
FROM 
    [object] o
    
    -- JOIN op locatie ID
    LEFT JOIN locatie l ON o.ref_lokatieid = l.unid
    
    -- JOIN op locatie naam (voor het geval ref_lokatie een naam bevat in plaats van ID)
    LEFT JOIN locatie l2 ON o.ref_lokatie = l2.naam
    
WHERE 
    o.type = 'ASSET'
    AND o.ref_naam IS NOT NULL
    
ORDER BY 
    o.ref_naam;
