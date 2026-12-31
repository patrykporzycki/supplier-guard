USE LAB_MDM;
GO

DROP VIEW IF EXISTS dbo.v_ZmianaBezWniosku;
GO

CREATE VIEW dbo.v_ZmianaBezWniosku AS
SELECT r.DostawcaId, d.Nazwa, r.IBAN AS AktywnyIBAN, z.NowyIBAN AS OstatnioZatwierdzony
FROM dbo.Rachunek AS r
JOIN dbo.Dostawca AS d ON d.Id = r.DostawcaId
CROSS APPLY (SELECT TOP 1 zr.NowyIBAN FROM dbo.ZmianaRachunku AS zr
             WHERE zr.DostawcaId = r.DostawcaId
             ORDER BY zr.DataZatwierdzenia DESC, zr.Id DESC) AS z
WHERE r.CzyAktywny = 1 AND z.NowyIBAN <> r.IBAN;
GO

SELECT * FROM dbo.v_ZmianaBezWniosku;
