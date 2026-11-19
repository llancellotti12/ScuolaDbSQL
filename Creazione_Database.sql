--Prima lezione
-- questo è un commento
/*
Questo è 
un commento
più lungo
*/
--cmd + SHIFT + E per eseguire
-- 'Servono per scrivere un messaggio di testo'
-- AS serve per scegliere il nome alla colonna dei query results
-- Per commentare cmd + SHIFT + 7 (cmd + /)
SELECT 'Ciao, questa è una prova' As MESSAGE;
-- SELECT 'Ciao, questa è una prova' 
SELECT 10+5 AS Somma;
SELECT 10.0/3 AS [Divisione tra interi];
/*

I TIPI DI DATI IN SQL SERVER:

1) INT                              | intero (da 1 a 100 milioni)
2) DECIMAL(10,2)                    | decimali (10 cifre di cui 2 decimali PUNTO, 1590.35)
3) NVARCHAR, VARCHAR                | testo (meglio VARCHAR(50), fino a 50 caratteri) APICI
4) DATE                             | solo data '20261110' APICI
5) DATETIME                         | data + ora APICI
6) BIT                              | booleano = (0/1) Vero/Falso
7) CHAR()                            | un solo carattere (M/F)

*/ 
-- prove
-- CAST serve  convertire un valore da un tipo ad un altro. CAST (valore AS tipo)
SELECT CAST(28.5 AS INT) AS Età,
CAST(1590.87 AS DECIMAL(5,1)) AS Stipendio,
CAST('Liliana' AS VARCHAR(50)) AS Nome,
CAST('20261110' AS DATE) AS [Data di oggi],
CAST('2026-11-10T14:30:00' AS DATETIME) AS [Data e ora di oggi],
CAST(1 AS BIT) AS [Attivo];

-- CREAZIONE DI UN DATABASE chiamata ScuolaDb
CREATE DATABASE ScuolaDb;

-- USARE IL DATABASE
USE ScuolaDb;

-- SINTASSI DI CREAZIONE TABELLE
/* CREAZIONE DI UNA TABELLA

CREATE TABLE <nome_tabella> (

<nome1> tipo1,
<nome2> tipo2
);

PRIMARY KEY         | identifica univocamente (UNIQUE)  e ogni riga non può essere (NOT NULL)
NOT NULL            | il campo deve essere compilato
UNIQUE              | Unico
IDENTITY(1,1)       | parte da uno e si incrementa di uno
DEFAULT 1           | se non si specifica si inserisce '1'

*/

CREATE TABLE Studenti(
StudenteId INT PRIMARY KEY NOT NULL IDENTITY(1,1),
Nome NVARCHAR(50) NOT NULL,
Cognome NVARCHAR(50) NOT NULL,
[Data di nascita] DATE NOT NULL,
Email NVARCHAR(100) UNIQUE NULL,
Telefono NVARCHAR(20) UNIQUE NULL,
[Codice Fiscale] CHAR(16) UNIQUE NOT NULL,
Attivo BIT DEFAULT 1
);

---modificare un nome di un campo in una tabella
EXEC sp_rename 'Studenti.IdStudent', 'StudenteId';


-- per visualizzare tutta (*) la tabella
-- SELECT * FROM <nome_tabella>;

SELECT * FROM Studenti;


-- creazione tabella Corsi

CREATE TABLE [Corsi](

CorsoId INT PRIMARY KEY IDENTITY(1,1),
[Nome Corso] NVARCHAR(250) NOT NULL UNIQUE,
Descrizione NVARCHAR(100),
Crediti INT,
[Durata in ore] INT NOT NULL,

);

SELECT * FROM Corsi;

-- creazione tabella dei Docenti

CREATE TABLE Docenti(

DocenteId INT PRIMARY KEY IDENTITY(1,1),
Nome NVARCHAR(50) NOT NULL,
Cognome NVARCHAR(50) NOT NULL,
Email NVARCHAR(100) UNIQUE NOT NULL,
Telefono NVARCHAR(20) UNIQUE,
Specializzazione NVARCHAR(100),
[Codice Fiscale] CHAR(16) UNIQUE

);

SELECT * FROM Docenti;

-- creazione tabella delle Aule;

CREATE TABLE Aule(
AulaId INT PRIMARY KEY IDENTITY(1,1),
Nome NVARCHAR(50) NOT NULL,
Capacità INT NOT NULL,

);

SELECT * FROM Aule;




-- La chiave esterna, FOREIGN KEY, serve a collegare due tabelle e a garantire che il collegamento sia valido.
-- FOREIGN KEY (nome1) REFERENCES nome_tabella(nome2)
-- ogni valore di nome1 (che ho creato in questa tabella) deve esistere nella colonna nome2 che fa parte della tabella nome_tabella
-- nome1 e nome2 posso essere anche diversi
-- si deve attribuire ad un campo almeno UNIQUE


-- Creazione della tabella Iscrizioni (iscrizione di uno studenti a più di un corso)

CREATE TABLE Iscrizioni(
IscrizioneId INT PRIMARY KEY IDENTITY(1,1),
StudenteId INT NOT NULL,
CorsoId INT NOT NULL,
[Data di iscrizione] DATE DEFAULT GETDATE(), --GETDATE data di oggi,

-- FOREIGN KEY (relazione tra tabelle)

FOREIGN KEY (StudenteId) REFERENCES Studenti(StudenteId),
FOREIGN KEY (CorsoId) REFERENCES Corsi(CorsoId)


);


SELECT * FROM Iscrizioni;


-- Creazione della tabella [Docenti Corsi]

CREATE TABLE [Docenti Corsi](
[Docente Corso Id] INT PRIMARY KEY IDENTITY(1,1),
DocenteId INT NOT NULL,
CorsoId INT NOT NULL,

FOREIGN KEY (DocenteId) REFERENCES Docenti(DocenteId),
FOREIGN KEY (CorsoId) REFERENCES Corsi(CorsoId)

);

SELECT * FROM [Docenti Corsi];


-- Creazione della tabella Lezioni

CREATE TABLE Lezioni(
LezioneId INT PRIMARY KEY IDENTITY(1,1),
CorsoId INT NOT NULL,
AulaId INT NOT NULL,
[Data creazione] DATE DEFAULT GETDATE(),
[Ora di inizio] TIME,
[Ora di fine] TIME,

FOREIGN KEY (CorsoId) REFERENCES Corsi(CorsoId),
FOREIGN KEY (AulaId) REFERENCES Aule(AulaId)

);

SELECT * FROM Lezioni;

-- INSERIMENTO DEI DATI NELLE TABELLE insert.sql (si può fare anche nello stesso script sql)






