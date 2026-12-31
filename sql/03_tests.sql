USE LAB_MDM;
GO

SET NOCOUNT ON;
DECLARE @Wyniki TABLE (Test NVARCHAR(200) NOT NULL, Wynik NVARCHAR(10) NOT NULL);
BEGIN TRANSACTION;

INSERT INTO @Wyniki
SELECT N'fn_IbanOK: poprawny polski IBAN',
       CASE WHEN dbo.fn_IbanOK(N'PL61 1090 1014 0000 0712 1981 2874') = 1 THEN 'PASS' ELSE 'FAIL' END;
INSERT INTO @Wyniki
SELECT N'fn_IbanOK: błędna suma kontrolna',
       CASE WHEN dbo.fn_IbanOK(N'PL62 1090 1014 0000 0712 1981 2874') = 0 THEN 'PASS' ELSE 'FAIL' END;
INSERT INTO @Wyniki
SELECT N'fn_IbanOK: poprawny zagraniczny IBAN (DE)',
       CASE WHEN dbo.fn_IbanOK(N'DE89 3704 0044 0532 0130 00') = 1 THEN 'PASS' ELSE 'FAIL' END;

BEGIN TRY
    INSERT INTO dbo.Rachunek (DostawcaId, IBAN, DataOd, CzyAktywny)
    VALUES (1, 'PL61109010140000071219812874', '2026-12-31', 1);
    INSERT INTO @Wyniki VALUES (N'Jeden aktywny rachunek na dostawcę', 'FAIL');
END TRY
BEGIN CATCH
    INSERT INTO @Wyniki VALUES (N'Jeden aktywny rachunek na dostawcę', 'PASS');
END CATCH;

INSERT INTO dbo.ZmianaRachunku (DostawcaID, NowyIBAN, NumerWniosku, ZatwierdzilLogin, BlokadaPlatnosciDo)
SELECT 1, IBAN, N'TEST-0001', N'test', '2027-01-07'
FROM dbo.Rachunek WHERE DostawcaId = 1 AND CzyAktywny = 1;

INSERT INTO @Wyniki
SELECT N'Widok: brak wpisu, gdy zmiana przeszła przez wniosek',
       CASE WHEN NOT EXISTS (SELECT 1 FROM dbo.v_ZmianaBezWniosku WHERE DostawcaId = 1) THEN 'PASS' ELSE 'FAIL' END;

UPDATE dbo.Rachunek SET IBAN = 'PL27114020040000300201355387'
WHERE DostawcaId = 1 AND CzyAktywny = 1;

INSERT INTO @Wyniki
SELECT N'Widok: wpis, gdy IBAN zmieniono bez wniosku',
       CASE WHEN EXISTS (SELECT 1 FROM dbo.v_ZmianaBezWniosku WHERE DostawcaId = 1) THEN 'PASS' ELSE 'FAIL' END;

ROLLBACK TRANSACTION;

SELECT Test, Wynik FROM @Wyniki;
SELECT COUNT(*) AS Nieudane FROM @Wyniki WHERE Wynik <> 'PASS';
GO
