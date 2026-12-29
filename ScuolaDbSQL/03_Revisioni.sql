/*
PROGETTO ScuolaDbSQL — query di revisione

Le query seguenti leggono i metadati del database per controllare tabelle, colonne, tipi, vincoli e relazioni. Non modificano lo schema e non inseriscono dati.
*/

USE ScuolaDbSQL;
GO

/*
INFORMATION_SCHEMA.TABLES espone i metadati delle tabelle accessibili nel database corrente. TABLE_TYPE = 'BASE TABLE' esclude le viste; ORDER BY rende l'elenco più leggibile.
*/

SELECT
    TABLE_NAME AS NomeTabella,
    TABLE_TYPE AS TipoTabella
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;
GO

/*
INFORMATION_SCHEMA.COLUMNS restituisce una riga per colonna. Il filtro TABLE_NAME limita il risultato a Iscrizioni; IS_NULLABLE indica se la colonna ammette NULL. La colonna CHARACTER_MAXIMUM_LENGTH non è selezionata in questa query.
*/

SELECT TABLE_NAME AS NomeTabella,
       COLUMN_NAME AS NomeColonna,
       DATA_TYPE AS TipoDato,

       IS_NULLABLE AS AccettaNull
from INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Iscrizioni'

/*
TABLE_CONSTRAINTS elenca i vincoli associati alla tabella filtrata. Serve a verificare nomi e categorie di PRIMARY KEY, FOREIGN KEY, UNIQUE e CHECK.
*/

SELECT
    TABLE_NAME AS NomeTabella,
    CONSTRAINT_NAME AS NomeVincolo,
    CONSTRAINT_TYPE AS TipoVincolo
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
WHERE TABLE_NAME = 'Studenti'

/*
Questa query usa i metadati referenziali per mostrare, per ogni FOREIGN KEY, la tabella e la colonna figlia e la colonna chiave della tabella padre.
*/

SELECT
    fk.TABLE_NAME AS TabellaFiglia,
    fk.COLUMN_NAME AS ColonnaChiaveEsterna,
    pk.TABLE_NAME AS TabellaPadre,
    pk.COLUMN_NAME AS ColonnaChiavePrimaria
FROM INFORMATION_SCHEMA.REFERENTIAL_CONSTRAINTS AS rc
JOIN INFORMATION_SCHEMA.KEY_COLUMN_USAGE AS fk
    ON rc.CONSTRAINT_NAME = fk.CONSTRAINT_NAME
JOIN INFORMATION_SCHEMA.KEY_COLUMN_USAGE AS pk
    ON rc.UNIQUE_CONSTRAINT_NAME = pk.CONSTRAINT_NAME

/*
sys.foreign_keys offre una vista sintetica delle FOREIGN KEY: nome, tabella che contiene la chiave esterna e tabella referenziata. Qui non vengono mostrate le colonne coinvolte.
*/

SELECT
    fk.name AS NomeForeignKey,
    OBJECT_NAME(fk.parent_object_id) AS TabellaFiglia,
    OBJECT_NAME(fk.referenced_object_id) AS TabellaPadre
FROM sys.foreign_keys AS fk
ORDER BY TabellaFiglia;
GO

/*
COUNT(COLUMN_NAME) conta le colonne per ogni tabella; GROUP BY TABLE_NAME produce una riga di riepilogo per tabella.
*/

SELECT
    TABLE_NAME AS NomeTabella,
    COUNT(COLUMN_NAME) AS NumeroColonne
FROM INFORMATION_SCHEMA.COLUMNS
GROUP BY TABLE_NAME

/*
Con lo stesso conteggio, WHERE limita il riepilogo alla sola tabella Studenti.
*/

SELECT
    TABLE_NAME AS NomeTabella,
    COUNT(COLUMN_NAME) AS NumeroColonne
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Studenti'
GROUP BY TABLE_NAME

/*
COUNT(TABLE_NAME) restituisce il numero di tabelle elencate nei metadati. La query considera gli oggetti visibili in INFORMATION_SCHEMA.TABLES nel database corrente.
*/

SELECT
    COUNT(TABLE_NAME) AS NumeroTabelle
FROM INFORMATION_SCHEMA.TABLES

