SET QUOTED_IDENTIFIER ON;
GO

USE MASTER;
GO

IF DB_ID(N'LAB_MDM') IS NULL CREATE DATABASE LAB_MDM;
GO

USE LAB_MDM;
GO

DROP TABLE	IF EXISTS dbo.ZmianaRachunku;
DROP TABLE	IF EXISTS dbo.Rachunek;
DROP TABLE	IF EXISTS dbo.Dostawca;
DROP VIEW	IF EXISTS dbo.v_WebconDostawca;
DROP FUNCTION IF EXISTS dbo.fn_IbanOK;
GO

CREATE TABLE dbo.Dostawca (
	Id	INT IDENTITY(1,1) PRIMARY KEY,
	NIP	VARCHAR(20)	NOT NULL,
	Nazwa	NVARCHAR(200) NOT NULL,
	Telefon	VARCHAR(30) NOT NULL,
	DataZmianyTelefonu DATE NULL
);

CREATE TABLE dbo.Rachunek (
	Id	INT IDENTITY(1,1) PRIMARY KEY,
	DostawcaId	INT	NOT NULL REFERENCES dbo.Dostawca(Id),
	IBAN	VARCHAR(34)	NOT NULL,
	DataOd	DATE	NOT NULL,
	CzyAktywny BIT	NOT NULL DEFAULT 1
);

CREATE UNIQUE INDEX JedenAktywny 
On dbo.Rachunek (DostawcaID) 
WHERE CzyAktywny = 1;

CREATE TABLE dbo.ZmianaRachunku (
	Id	INT IDENTITY(1,1) PRIMARY KEY,
	DostawcaID	INT	NOT NULL REFERENCES dbo.Dostawca(ID),
	NowyIBAN	VARCHAR(34) NOT NULL,
	NumerWniosku	NVARCHAR(100)	NOT NULL,
	ZatwierdzilLogin	NVARCHAR(200)	NOT NULL,
	DataZatwierdzenia	DATETIME2	NOT NULL DEFAULT SYSDATETIME(),
	BlokadaPlatnosciDo	DATE	NOT NULL
);
GO

INSERT INTO dbo.Dostawca (NIP, Nazwa, Telefon, DataZmianyTelefonu) VALUES
('5260181596', N'Wertor Surowce sp. z o.o.',    '22 100 00 01', '2025-03-10'),
('1860913901', N'Veltra Opakowania S.A.',       '22 100 00 02', '2024-11-05'),
('6281948218', N'Kestrel Logistyka sp. z o.o.', '22 100 00 03', '2026-01-15'),
('7574911868', N'Orvia Usługi sp. z o.o.',      '22 100 00 08', DATEADD(DAY, -3, GETDATE()));
GO

INSERT INTO dbo.Rachunek (DostawcaId, IBAN, DataOd) VALUES
(1, 'PL16555979711471049746507529', '2024-01-01'),
(2, 'PL46170342366712768426846563', '2024-01-01'),
(3, 'PL66212233079244026859952890', '2024-01-01'),
(4, 'PL78786666176031372159010928', '2024-01-01');
GO

CREATE VIEW dbo.v_WebconDostawca AS 
SELECT d.Id, d.Nazwa, d.NIP, d.Telefon, r.IBAN as AktywnyIBAN
FROM dbo.Dostawca AS d
LEFT JOIN dbo.Rachunek AS r ON r.DostawcaID = d.Id AND r.CzyAktywny = 1;
GO

CREATE FUNCTION dbo.fn_IbanOK (@iban NVARCHAR(100)) RETURNS BIT
AS
BEGIN
    DECLARE @s NVARCHAR(100) = UPPER(REPLACE(ISNULL(@iban, N''), N' ', N''));
    IF LEN(@s) < 15 OR LEN(@s) > 34 RETURN 0;
    IF @s COLLATE Latin1_General_BIN2 LIKE N'%[^A-Z0-9]%' RETURN 0;
    IF @s COLLATE Latin1_General_BIN2 NOT LIKE N'[A-Z][A-Z][0-9][0-9]%' RETURN 0;
    IF LEFT(@s, 2) = N'PL' AND LEN(@s) <> 28 RETURN 0;
    DECLARE @r NVARCHAR(100) = SUBSTRING(@s, 5, 100) + LEFT(@s, 4);
    DECLARE @i INT = 1, @reszta BIGINT = 0, @c NCHAR(1);
    WHILE @i <= LEN(@r)
    BEGIN
        SET @c = SUBSTRING(@r, @i, 1);
        IF @c COLLATE Latin1_General_BIN2 LIKE N'[0-9]'
            SET @reszta = (@reszta * 10 + CAST(@c AS INT)) % 97;
        ELSE
            SET @reszta = (@reszta * 100 + (UNICODE(@c) - 55)) % 97;
        SET @i += 1;
    END;
    RETURN CASE WHEN @reszta = 1 THEN 1 ELSE 0 END;
END;
GO

DECLARE @konto SYSNAME, @sql NVARCHAR(MAX);
DECLARE k CURSOR LOCAL FOR SELECT v FROM (VALUES (N'LAB\pool.bps'), (N'LAB\svc.bps')) AS t(v);
OPEN k; FETCH NEXT FROM k INTO @konto;
WHILE @@FETCH_STATUS = 0
BEGIN
    IF SUSER_ID(@konto) IS NULL
        PRINT N'Pominięto (brak loginu w SQL Server): ' + @konto;
    ELSE
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE sid = SUSER_SID(@konto))
        BEGIN
            SET @sql = N'CREATE USER ' + QUOTENAME(@konto) + N' FOR LOGIN ' + QUOTENAME(@konto);
            EXEC (@sql);
        END;
        IF USER_ID(@konto) IS NOT NULL
        BEGIN
            SET @sql = N'GRANT SELECT ON dbo.v_WebconDostawca TO ' + QUOTENAME(@konto)
                     + N'; GRANT SELECT ON dbo.Dostawca TO ' + QUOTENAME(@konto)
                     + N'; GRANT SELECT, INSERT, UPDATE ON dbo.Rachunek TO ' + QUOTENAME(@konto)
                     + N'; GRANT SELECT, INSERT ON dbo.ZmianaRachunku TO ' + QUOTENAME(@konto)
                     + N'; GRANT EXECUTE ON dbo.fn_IbanOK TO ' + QUOTENAME(@konto);
            EXEC (@sql);
            PRINT N'Uprawnienia nadane: ' + @konto;
        END;
    END;
    FETCH NEXT FROM k INTO @konto;
END;
GO

SELECT * FROM dbo.v_WebconDostawca ORDER BY Nazwa;
SELECT dbo.fn_IbanOK(N'PL61 1090 1014 0000 0712 1981 2874') AS poprawny,
       dbo.fn_IbanOK(N'PL62 1090 1014 0000 0712 1981 2874') AS bledny,
       dbo.fn_IbanOK(N'DE89 3704 0044 0532 0130 00') AS zagraniczny;