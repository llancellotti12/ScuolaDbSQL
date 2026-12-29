

/*
PROGETTO ScuolaDbSQL — popolamento con dati di esempio

SCOPO
Preparare un dataset sintetico per esercitarsi con query, viste e procedure. Le righe vengono create con numeri, anagrafiche di appoggio e combinazioni tra tabelle: non sono dati reali.

ORDINE DEI PASSAGGI
1. Anni scolastici e docenti.
2. Aule e classi.
3. Studenti e assegnazioni alle classi.
4. Catalogo corsi e abbinamenti docenti-corsi.
5. Calendario lezioni per tutti gli anni.
6. Iscrizioni, voti, pagamenti e presenze.

Le tabelle temporanee con # esistono soltanto nella connessione corrente. Eseguire i file di creazione e modifica dello schema prima di questo script; eseguire il popolamento su tabelle vuote. Il file contiene controlli e note sulle righe attese, ma non è idempotente: un secondo avvio inserisce nuovamente dati o incontra vincoli UNIQUE.

QUANTITÀ OBIETTIVO INDICATE DALLO SCRIPT
27 anni scolastici; 80 docenti; 25 aule; 135 classi; 600 studenti; 2780 assegnazioni studente-classe; 12 corsi; 260 abbinamenti docente-corso; 11097 lezioni; 5560 iscrizioni; 5560 voti; 5560 pagamenti; 135973 presenze.

ATTENZIONE — nel codice sono presenti alcuni punti che possono interrompere l'esecuzione: #Tutor_Anno viene eliminata senza essere creata nel file; l'UPDATE dei numeri in #AnagraficaDocenti può violare la PRIMARY KEY; nel CASE dei pagamenti compare 'Annulata' invece di 'Annullata'. Correggere questi punti prima di eseguire lo script; le note vicine ai comandi specificano il problema.
*/

USE ScuolaDbSQL;
GO

/*
PASSAGGIO 1 — PREPARAZIONE DELLA SEQUENZA DEI NUMERI

#Numeri è una tabella temporanea: contiene i valori da 1 a 27 e li useremo per generare gli anni scolastici e le aule. PRIMARY KEY impedisce numeri duplicati. Le parentesi quadre nel nome #Numeri non servono: il prefisso # identifica già la tabella temporanea locale.
*/

CREATE TABLE #Numeri(

Numero INT PRIMARY KEY

);

/*
VALUES inserisce l'elenco esplicito dei numeri. Il SELECT successivo è solo una verifica visiva della tabella temporanea.
*/

INSERT INTO #Numeri(Numero)
VALUES (1),(2),(3),(4),(5),(6),(7),(8),(9),(10),
(11),(12),(13),(14),(15),(16),(17),(18),(19),(20),
(21),(22),(23),(24),(25),(26),(27);

GO

SELECT * FROM #Numeri;

GO

/*
PASSAGGIO 2 — GENERAZIONE DEI 27 ANNI SCOLASTICI

INSERT INTO specifica le colonne definitive; SELECT calcola i valori da #Numeri. CONCAT costruisce l'etichetta, DATEFROMPARTS crea date di tipo DATE e CASE imposta Attivo a 1 soltanto per Numero = 27. Il risultato atteso va dal 2000/2001 al 2026/2027.
*/

INSERT INTO [Anni Scolastici](
[Nome Anno], [Data Inizio], [Data Fine], Attivo
)
SELECT
    CONCAT(1999 + Numero, '/', 2000 + Numero),

    DATEFROMPARTS(1999 + Numero, 9, 1),

    DATEFROMPARTS(2000 + Numero, 6, 30),

    CASE
        WHEN Numero = 27 THEN 1
        ELSE 0
    END
FROM #Numeri;

GO

SELECT * FROM [Anni Scolastici];

/*
Questa SELECT non cambia i dati: converte le date in testo per mostrarle nel formato italiano gg/mm/aaaa (stile 103). La colonna nel database resta di tipo DATE.
*/

SELECT
        [Nome Anno] AS Nome,
        CONVERT(NVARCHAR(10), [Data Inizio], 103) AS [Inizio],
        CONVERT(NVARCHAR(10), [Data Fine], 103) AS [Fine],
        Attivo AS [Stato di attività]
FROM [Anni Scolastici];

GO

/*
PASSAGGIO 3 — CREAZIONE DELL'ANAGRAFICA DI APPOGGIO DEI DOCENTI

Prima preparo nome e cognome in tabelle temporanee, poi li copio in Docenti. #AnagraficaDocenti contiene il numero progressivo usato anche per generare gli altri valori d'esempio.
*/

CREATE TABLE #AnagraficaDocenti
(
    Numero INT PRIMARY KEY,
    Nome NVARCHAR(50),
    Cognome NVARCHAR(50)

);
GO

/*
Questa tabella temporanea contiene l'elenco dei nomi da riutilizzare. L'Id serve a distinguere e ordinare i nomi nell'elenco.
*/

CREATE TABLE #NomiDocenti
(
    Id INT PRIMARY KEY,
    Nome NVARCHAR(50)
);
GO

INSERT INTO #NomiDocenti (Id, Nome)
VALUES
(1, 'Luca'),
(2, 'Marco'),
(3, 'Giulia'),
(4, 'Sara'),
(5, 'Matteo'),
(6,'Anna'),
(7, 'Paolo'),
(8, 'Sofia'),
(9, 'Andrea'),
(10, 'Elena');

GO

SELECT * FROM #NomiDocenti;

GO

/*
Questa seconda tabella temporanea contiene i cognomi. Dopo l'INSERT viene eliminata la riga Marino; resteranno 8 cognomi.
*/

CREATE TABLE #CognomiDocenti
(
    Id INT PRIMARY KEY,
    Cognome NVARCHAR(50)
);
GO

INSERT INTO #CognomiDocenti (Id, Cognome)
VALUES
(1, 'Rossi'),
(2, 'Bianchi'),
(3, 'Verdi'),
(4, 'Ferrari'),
(5, 'Romano'),
(6,'Colombo'),
(7, 'Ricci'),
(8, 'Sofia'),
(9, 'Marino');

GO

SELECT * FROM #CognomiDocenti;

GO

/*
DELETE rimuove Marino dalla sola tabella temporanea. Di conseguenza il CROSS JOIN successivo produce 10 nomi x 8 cognomi = 80 combinazioni.
*/

DELETE FROM #CognomiDocenti
WHERE Cognome = 'Marino';

/*
CROSS JOIN abbina ogni nome a ogni cognome. ROW_NUMBER assegna a ciascuna combinazione un numero progressivo ordinando prima il cognome e poi il nome.
*/

INSERT INTO #AnagraficaDocenti(Numero, Nome, Cognome)
    SELECT
        ROW_NUMBER() OVER (ORDER BY #CognomiDocenti.Cognome, #NomiDocenti.Nome),

        #NomiDocenti.Nome,
        #CognomiDocenti.Cognome
    FROM #NomiDocenti
    CROSS JOIN #CognomiDocenti;

    GO

    SELECT * FROM #AnagraficaDocenti
    ORDER BY Numero;

    GO

    /*
ATTENZIONE — Marino è già stato eliminato da #CognomiDocenti, quindi questa DELETE non rimuove righe. L'UPDATE subito dopo sottrae 10 ai numeri oltre 30: con la PRIMARY KEY su Numero, alcuni numeri risultano duplicati e l'UPDATE può fallire. Questa parte va corretta prima di eseguire il popolamento dei docenti.
*/

DELETE FROM #AnagraficaDocenti
    WHERE Cognome = 'Marino';

    /*
UPDATE modifica i numeri delle righe rimaste. L'assegnazione deve rispettare la PRIMARY KEY Numero: non sono ammessi due record con lo stesso numero.
*/

UPDATE #AnagraficaDocenti
    SET Numero = Numero - 10
    WHERE Numero > 30;

/*
PASSAGGIO 4 — INSERIMENTO DEI DOCENTI

L'INSERT omette DocenteId perché è IDENTITY. Ogni espressione del SELECT valorizza la colonna corrispondente nell'INSERT: le date sono generate da Numero, CASE assegna specializzazioni e alcuni NULL, CONCAT costruisce email e codici di esempio. Le formule hanno scopo didattico e non producono codici fiscali reali.
*/

INSERT INTO Docenti(Nome, Cognome, [Data di Nascita], Email, Cellulare, [Codice Fiscale], Specializzazione, [Data Assunzione], Attivo)
SELECT
    Nome,

    Cognome,

    DATEFROMPARTS(1960 + Numero % 30, 1 + Numero % 12, 1+ Numero % 28),

    CONCAT(Nome, '.', Cognome, '@email.com'),

    CASE
        WHEN Numero % 4 = 0 THEN NULL
        ELSE CONCAT('333', REPLICATE('0', 7 - LEN(CONVERT(NVARCHAR(20), Numero))), Numero)
    END,

    CONCAT('DOC', REPLICATE('0', 13 - LEN(CONVERT(NVARCHAR(20), Numero))), Numero),

    CASE Numero % 8
        WHEN 0 THEN 'Analisi Numerica'
        WHEN 1 THEN 'Programmazione'
        WHEN 2 THEN 'Sicurezza Dati'
        WHEN 3 THEN 'Ingegneria Matematica'
        WHEN 4 THEN 'Ricerca Operativa'
        WHEN 5 THEN 'Intelligenza Artificiale'
        WHEN 6 THEN 'Data Science'
        ELSE NULL
    END,

    CASE
        WHEN Numero % 5 = 0 THEN NULL
        ELSE DATEFROMPARTS(1985 + Numero % 30 + Numero % 5 , 1 + ABS(Numero % 12 -5), 1 + ABS(Numero % 29))
    END,

    CASE
        WHEN Numero % 6 = 0 THEN 0
        ELSE 1
    END

FROM #AnagraficaDocenti;

GO

SELECT * FROM Docenti;

GO

/*
Questi SELECT controllano la presenza dei valori facoltativi. IS NOT NULL seleziona i docenti che hanno compilato il campo; COUNT(*) conta le righe che hanno almeno uno dei campi indicati NULL.
*/

SELECT * FROM Docenti
WHERE Cellulare IS NOT NULL
    AND [Data Assunzione] IS NOT NULL
    AND Specializzazione IS NOT NULL;

SELECT COUNT(*) AS [Numero record non completi] FROM Docenti
WHERE Cellulare IS NULL
    OR [Data Assunzione] IS NULL
    OR Specializzazione IS NULL;

/*
PASSAGGIO 5 — INSERIMENTO DELLE AULE

La SELECT riutilizza i 27 numeri di #Numeri per generare nome, tipologia, capacità, piano e stato. Le righe 26 e 27 vengono poi eliminate per lasciare 25 aule. La DELETE presume che Aule fosse vuota e che gli IDENTITY appena generati siano 1–27.
*/

INSERT INTO Aule([Nome Aula], [Tipo Aula], [Capacità], Piano, Attiva)
SELECT
    CONCAT('Aula', RIGHT(CONCAT('0', Numero), 2)),

    CASE Numero % 3
        WHEN 0 THEN 'Laboratorio'
        WHEN 1 THEN 'Esercitazione'
        ELSE 'Aula Teorica'
    END,

    20 + Numero % 10,

    Numero % 5,

    CASE
        WHEN Numero % 6 = 0 THEN 0
        ELSE 1
    END

FROM #Numeri;

GO

SELECT * FROM Aule;

GO

/*
Questa DELETE conserva le aule 1–25 e rimuove le due righe in più. Se la tabella non è vuota o AulaId non parte da 1, gli identificativi 26 e 27 potrebbero riferirsi ad altre righe.
*/

DELETE FROM Aule
WHERE AulaId IN (26, 27);

GO

/*
PASSAGGIO 6 — PREPARAZIONE E INSERIMENTO DELLE CLASSI

#Nomi_Classi contiene i cinque livelli scolastici. #Classi_Anno li combina con tutti i 27 anni: 5 x 27 = 135 righe, una per livello in ogni anno scolastico.
*/

CREATE TABLE #Nomi_Classi
(Numero INT PRIMARY KEY,
Nome NVARCHAR(50));

GO

INSERT INTO #Nomi_Classi (Numero, Nome)
VALUES
(1, 'Primo anno'),
(2, 'Secondo anno'),
(3, 'Terzo anno'),
(4, 'Quarto anno'),
(5, 'Quinto');

GO

SELECT * FROM #Nomi_Classi

GO

UPDATE #Nomi_Classi
SET Nome = 'Quinto anno'
WHERE Numero = 5;

/*
La tabella temporanea conserva una riga per coppia nome-classe e anno scolastico. Non è una tabella permanente del database.
*/

CREATE TABLE #Classi_Anno
(Nome NVARCHAR(50),
[AnnoScolasticoId] INT

);

GO

INSERT INTO #Classi_Anno(Nome, [AnnoScolasticoId])
SELECT
    #Nomi_Classi.Nome,
    [Anni Scolastici].[AnnoScolasticoId]

FROM #Nomi_Classi
CROSS JOIN [Anni Scolastici];

GO

SELECT * FROM #Classi_Anno;

SELECT
    c.Nome,
    a.[Nome Anno]
FROM #Classi_Anno AS c
JOIN [Anni Scolastici] AS a
ON a.[AnnoScolasticoId]=c.[AnnoScolasticoId];

/*
ATTENZIONE — nel file non c'è una CREATE TABLE #Tutor_Anno precedente. Questa DROP TABLE fallisce se la tabella temporanea non esiste nella connessione. In una sessione pulita, SQL Server segnala che l'oggetto non esiste e interrompe il batch.
*/

DROP TABLE #Tutor_Anno;
GO

/*
L'inserimento abbina ogni classe a un tutor assunto entro l'inizio dell'anno scolastico. Le due ROW_NUMBER numerano le classi e i docenti separatamente per anno; il JOIN abbina i numeri uguali. NEWID() rende casuale la scelta dei docenti. Per ottenere tutte le 5 classi di ogni anno devono esserci almeno 5 docenti eleggibili in quell'anno.
*/

INSERT INTO Classi([Nome Classe], [Anno Scolastico Id], [Tutor Docente Id], [Descrizione])
SELECT
    c.Nome,
    c.[AnnoScolasticoId],
    t.DocenteId,
    CONCAT('Classe ', c.Nome)

    FROM
    (
        SELECT
        Nome,
        AnnoScolasticoId,
        ROW_NUMBER() OVER(
            PARTITION BY AnnoScolasticoId

            ORDER BY Nome
        )   AS Numero

        FROM #Classi_Anno
    ) AS c

    JOIN
    (
        SELECT
        a.AnnoScolasticoId,
        d.DocenteId,
        ROW_NUMBER() OVER (
            PARTITION BY a.AnnoScolasticoId
            ORDER BY NEWID()
        ) AS Numero
        FROM [Anni Scolastici] AS a
        JOIN Docenti AS d
            ON d.[Data Assunzione] <= a.[Data Inizio]

    ) AS t

    ON c.AnnoScolasticoId = t.AnnoScolasticoId

    AND c.Numero=t.Numero;

SELECT * FROM Classi;

/*
Controllo dei docenti che non risultano tutor: LEFT JOIN mantiene anche i docenti senza classe corrispondente e la condizione IS NULL seleziona proprio questi casi.
*/

SELECT Nome, Cognome FROM Docenti
LEFT JOIN Classi
ON Classi.[Tutor Docente Id]=Docenti.[DocenteId]
WHERE Classi.ClasseId IS NULL;

/*
Questo riepilogo conta le classi assegnate a ciascun docente. LEFT JOIN mantiene anche i docenti con zero classi; GROUP BY produce una riga per docente.
*/

SELECT d.DocenteId, COUNT(c.ClasseId) AS Numero_Classi

FROM Docenti AS d
LEFT JOIN Classi AS c

ON c.[Tutor Docente Id]=d.[DocenteId]
GROUP BY d.DocenteId

ORDER BY Numero_Classi DESC;

/*
PASSAGGIO 7 — PREPARAZIONE DEI 600 STUDENTI

WHILE inserisce i numeri da 1 a 600 uno alla volta in #NumeriStudenti. La variabile @Numero parte da 1 e viene incrementata dopo ogni INSERT.
*/

CREATE TABLE #NumeriStudenti(Numero INT PRIMARY KEY);
GO

DECLARE @Numero INT = 1;
WHILE @Numero <= 600
BEGIN
    INSERT INTO #NumeriStudenti (Numero)
    VALUES (@Numero);

    SET @Numero = @Numero +1;
END;
GO

SELECT * FROM #NumeriStudenti;

/*
Preparo 20 nomi e il sesso associato a ciascuno. I valori sono di esempio; #NomiStudenti serve come una delle due sorgenti del CROSS JOIN.
*/

CREATE TABLE #NomiStudenti
(
    Numero INT PRIMARY KEY,
    Nome NVARCHAR(50),
    Sesso NCHAR(1)
);
GO

INSERT INTO #NomiStudenti (Numero, Nome, Sesso)
VALUES
(1, 'Luca', 'M'),
(2, 'Marco', 'M'),
(3, 'Matteo', 'M'),
(4, 'Paolo', 'M'),
(5, 'Andrea', 'M'),
(6, 'Francesco', 'M'),
(7, 'Alessandro', 'M'),
(8, 'Simone', 'M'),
(9, 'Davide', 'M'),
(10, 'Antonio', 'M'),
(11, 'Giulia', 'F'),
(12, 'Sara', 'F'),
(13, 'Anna', 'F'),
(14, 'Sofia', 'F'),
(15, 'Elena', 'F'),
(16, 'Chiara', 'F'),
(17, 'Martina', 'F'),
(18, 'Federica', 'F'),
(19, 'Valentina', 'F'),
(20, 'Laura', 'F');
GO

SELECT * FROM #NomiStudenti;
GO

/*
Preparo 30 cognomi. Combinando 20 nomi e 30 cognomi con CROSS JOIN si ottengono 600 combinazioni.
*/

CREATE TABLE #CognomiStudenti
(
    Numero INT PRIMARY KEY,
    Cognome NVARCHAR(50)
);
GO

INSERT INTO #CognomiStudenti (Numero, Cognome)
VALUES
(1, N'Rossi'),
(2, N'Bianchi'),
(3, N'Verdi'),
(4, N'Ferrari'),
(5, N'Romano'),
(6, N'Colombo'),
(7, N'Ricci'),
(8, N'Marino'),
(9, N'Greco'),
(10, N'Bruno'),
(11, N'Gallo'),
(12, N'Conti'),
(13, N'De Luca'),
(14, N'Costa'),
(15, N'Giordano'),
(16, N'Mancini'),
(17, N'Rizzo'),
(18, N'Lombardi'),
(19, N'Moretti'),
(20, N'Barbieri'),
(21, N'Fontana'),
(22, N'Santoro'),
(23, N'Mariani'),
(24, N'Rinaldi'),
(25, N'Caruso'),
(26, N'Ferrara'),
(27, N'Galli'),
(28, N'Martini'),
(29, N'Leone'),
(30, N'Longo');
GO

SELECT * FROM #CognomiStudenti;
GO

/*
#AnagraficaStudenti raccoglie le 600 combinazioni prima di inserirle nella tabella permanente. ROW_NUMBER assegna un Numero a ogni coppia nome-cognome; il sesso viene copiato dalla riga del nome.
*/

CREATE TABLE #AnagraficaStudenti
(
Numero INT PRIMARY KEY,
Nome NVARCHAR(50),
Cognome NVARCHAR(50),
Sesso CHAR(1)

);
GO

INSERT INTO #AnagraficaStudenti
(Numero, Nome, Cognome, Sesso)

SELECT
    ROW_NUMBER() OVER (ORDER BY c.Cognome, n.Nome),
    n.Nome,
    c.Cognome,
    n.Sesso

FROM #NomiStudenti AS n
CROSS JOIN #CognomiStudenti AS c;

GO

SELECT * FROM #AnagraficaStudenti;

/*
PASSAGGIO 8 — INSERIMENTO DEGLI STUDENTI

L'INSERT scrive una riga per ogni anagrafica. La data di nascita viene calcolata circa 20 anni prima dell'anno di registrazione previsto; indirizzi, città, email, telefoni e codici sono dati sintetici. CASE introduce alcuni NULL nei campi facoltativi. Le colonne non elencate nell'INSERT usano IDENTITY o DEFAULT.
*/

INSERT INTO Studenti(Nome, Cognome, [Data di Nascita], Sesso, [Codice Fiscale], Email, Cellulare, Indirizzo, Citta, [Data Registrazione])
SELECT
    Nome,

    Cognome,

    DATEFROMPARTS(2000 + (Numero -1) % 27 -20, 1 + Numero % 12, 1+ Numero % 28),

    Sesso,

    CONCAT('STU', REPLICATE('0', 13 - LEN(CONVERT(NVARCHAR(20), Numero))), Numero),

    CASE
        WHEN Numero % 10 = 0 THEN NULL
        ELSE CONCAT(LOWER(Nome), '.', LOWER(Cognome), '@studentiemail.com')
    END,

    CASE
        WHEN Numero % 4 = 0 THEN NULL
        ELSE CONCAT('33312', REPLICATE('0', 5 - LEN(CONVERT(NVARCHAR(20), Numero))), Numero)
    END,

    CASE Numero % 9
        WHEN 0 THEN 'Via da Vinci'
        WHEN 1 THEN 'Via Bernini'
        WHEN 2 THEN 'Piazza Canova'
        WHEN 3 THEN 'Via Raffaello'
        WHEN 4 THEN 'Traversa Caravaggio'
        WHEN 5 THEN 'Traversa Giotto'
        WHEN 6 THEN 'Piazza Botticelli'
        WHEN 7 THEN 'Via Tiziano'
        ELSE NULL
    END,

    CASE Numero % 17
        WHEN 0 THEN 'Napoli'
        WHEN 1 THEN 'Roma'
        WHEN 2 THEN 'Firenze'
        WHEN 3 THEN 'Milano'
        WHEN 4 THEN 'Torino'
        WHEN 5 THEN 'Bari'
        WHEN 6 THEN 'Ancona'
        WHEN 7 THEN 'Palermo'
        WHEN 8 THEN 'Reggio Calabria'
        WHEN 9 THEN 'Caserta'
        WHEN 10 THEN 'Campobasso'
        WHEN 11 THEN 'Bolzano'
        WHEN 12 THEN 'Venezia'
        WHEN 13 THEN 'Trieste'
        WHEN 14 THEN 'Bologna'
        WHEN 15 THEN 'Pisa'
        ELSE NULL
    END,

    DATEFROMPARTS(2000 + (Numero -1) % 27 , 1 + ABS(Numero % 12 -5), 1 + ABS(Numero % 29))

FROM #AnagraficaStudenti;

GO

/*
UPDATE modifica la data già inserita per ogni studente: YEAR mantiene l'anno e DATEFROMPARTS imposta il 31 agosto. L'UPDATE non cambia la data di nascita.
*/

UPDATE Studenti
SET [Data Registrazione] = DATEFROMPARTS(YEAR([Data Registrazione]), 8, 31);
GO

SELECT * FROM Studenti;
GO

/*
PASSAGGIO 9 — ASSEGNAZIONE DEGLI STUDENTI ALLE CLASSI

Riprendo l'elenco dei cinque livelli preparato nel passaggio delle classi. Le SELECT successive controllano gli abbinamenti previsti prima di inserirli.
*/

SELECT * FROM #Nomi_Classi;

/*
Questa SELECT è un'anteprima: CROSS JOIN genera le combinazioni studente-livello e i JOIN le restringono alle classi e agli anni compatibili. Non inserisce ancora righe.
*/

SELECT
    s.StudenteId,
    s.Nome,
    s.Cognome,
    c.ClasseId,
    c.[Nome Classe],
    a.[Data Inizio],
    s.[Data Registrazione]

    FROM Studenti AS s
    CROSS JOIN #Nomi_Classi AS n

    JOIN [Anni Scolastici] AS a

        ON YEAR(a.[Data Inizio])=YEAR(s.[Data Registrazione]) + n.Numero -1
    JOIN Classi AS c
        ON c.[Anno Scolastico Id]=a.AnnoScolasticoId
        AND n.Nome=c.[Nome Classe]

    ORDER BY s.Nome;

/*
Il LEFT JOIN confronta tutte le classi con gli abbinamenti previsti. Le righe senza corrispondenza hanno Abbinamenti.ClasseId NULL; COUNT(*) conta quante classi rimarrebbero vuote.
*/

SELECT COUNT(*) AS NumeroClassiVuote
FROM Classi AS c
LEFT JOIN

(
    SELECT
        c.ClasseId

    FROM Studenti AS s
    CROSS JOIN #Nomi_Classi AS n
    JOIN [Anni Scolastici] AS a
        ON YEAR(a.[Data Inizio]) =
           YEAR(s.[Data Registrazione]) + n.Numero - 1
    JOIN Classi AS c
        ON c.[Anno Scolastico Id] = a.[AnnoScolasticoId]
        AND c.[Nome Classe] = n.Nome
) AS Abbinamenti

    ON c.ClasseId = Abbinamenti.ClasseId
WHERE Abbinamenti.ClasseId IS NULL;

/*
Questo riepilogo conta quanti studenti verrebbero assegnati a ogni ClasseId. Il LEFT JOIN mantiene le classi vuote, che mostreranno un conteggio pari a zero.
*/

SELECT
c.ClasseId,
COUNT(Abbinamenti.StudenteId) AS NumeroStudenti

FROM Classi AS c
LEFT JOIN

(
    SELECT
        c.ClasseId,
        s.StudenteId
    FROM Studenti AS s
    CROSS JOIN #Nomi_Classi AS n
    JOIN [Anni Scolastici] AS a
        ON YEAR(a.[Data Inizio]) =
           YEAR(s.[Data Registrazione]) + n.Numero - 1
    JOIN Classi AS c
        ON c.[Anno Scolastico Id] = a.[AnnoScolasticoId]
        AND c.[Nome Classe] = n.Nome
) AS Abbinamenti

 ON c.ClasseId = Abbinamenti.ClasseId

 GROUP BY c.ClasseId;

 /*
Dopo le verifiche, questo INSERT salva gli abbinamenti nella tabella permanente. [Data Ingresso] è fissata al 15 settembre dell'anno scolastico e [Data Uscita] al 7 giugno dell'anno successivo. Gli studenti iscritti negli anni più recenti avranno meno assegnazioni perché nel database non esistono anni successivi al 2026/2027.
*/

INSERT INTO StudentiClassi(StudenteId, ClasseId, [Data Ingresso], [Data Uscita])

 SELECT
    s.StudenteId,
    c.ClasseId,
    DATEFROMPARTS(YEAR(a.[Data Inizio]), 9, 15),
    DATEFROMPARTS(YEAR(a.[Data Fine]), 6, 7)

    FROM Studenti AS s
    CROSS JOIN #Nomi_Classi AS n

    JOIN [Anni Scolastici] AS a

        ON YEAR(a.[Data Inizio])=YEAR(s.[Data Registrazione]) + n.Numero -1
    JOIN Classi AS c
        ON c.[Anno Scolastico Id]=a.AnnoScolasticoId
        AND n.Nome=c.[Nome Classe]

SELECT * FROM StudentiClassi
ORDER BY StudenteId;

/*
Il conteggio raggruppato mostra quante classi sono associate a ciascuno studente; non è un controllo del numero totale in una singola riga.
*/

SELECT COUNT(*) FROM StudentiClassi
GROUP BY StudenteId
ORDER BY COUNT(*);

/*
PASSAGGIO 10 — INSERIMENTO DEL CATALOGO CORSI

VALUES contiene 12 corsi con nome, descrizione, categoria, durata e crediti. Costo e Attivo sono omessi e ricevono il rispettivo DEFAULT. I due UPDATE successivi calcolano il costo come durata x 10 e uniformano in Categoria i testi che contengono Mate.
*/

INSERT INTO Corsi
(
    [Nome Corso],
    Descrizione,
    Categoria,
    [Durata Ore],
    Crediti
)
VALUES
(N'Metodi numerici e simulazione',
 N'Metodi numerici per la soluzione di problemi matematici.',
 N'Matematica', 60, 6),

(N'Programmazione e algoritmi',
 N'Fondamenti di programmazione, algoritmi e strutture dati.',
 N'Informatica', 80, 9),

(N'Sicurezza informatica e protezione dei dati',
 N'Principi di sicurezza informatica e protezione delle informazioni.',
 N'Informatica', 60, NULL),

(N'Modellazione matematica e ingegneria',
 N'Uso dei modelli matematici per descrivere problemi ingegneristici.',
 N'Matematica', 45, NULL),

(N'Ottimizzazione e ricerca operativa',
 N'Metodi per analizzare e ottimizzare problemi decisionali.',
 N'Matematica', 60, 6),

(N'Fondamenti di intelligenza artificiale',
 N'Introduzione agli algoritmi e alle applicazioni dell’intelligenza artificiale.',
 N'Intelligenza artificiale', 72, 6),

(N'Analisi dei dati e data science',
 N'Raccolta, analisi e interpretazione dei dati.',
 N'Data science', 72, NULL),

 ('Matematica di base',
 'Ripasso di calcolo, frazioni, proporzioni ed equazioni.',
 'Matematica', 120, 12),

('Algebra',
'Introduzione alle espressioni algebriche, alle equazioni e alle funzioni.',
'Matematica', 60, 6),

('Geometria ',
'Concetti fondamentali di geometria e trigonometria.',
'Matematica', 60, 6),

('Statistica e probabilità',
'Raccolta, rappresentazione e analisi di dati. Elementi di probabilità.',
'Matematica', 60, 6),

('Basi di dati e SQL',
'Introduzione alle basi di dati relazionali e al linguaggio SQL.',
'Informatica', 72, NULL);

GO

/*
Questo UPDATE assegna a ogni corso un costo sintetico proporzionale alla durata: 10 unità monetarie per ogni ora.
*/

UPDATE Corsi
SET Costo = [Durata Ore]*10;

/*
LIKE con %Mate% seleziona le categorie che contengono la sequenza Mate in qualunque posizione e le uniforma a Matematica.
*/

UPDATE Corsi
SET Categoria = 'Matematica'
WHERE Categoria LIKE '%Mate%';

SELECT * FROM Corsi;
GO

/*
PASSAGGIO 11 — ABBINAMENTO DOCENTI-CORSI

Le SELECT DISTINCT mostrano i valori non duplicati di specializzazione e categoria. La query seguente serve da anteprima: il CASE traduce ogni specializzazione in una categoria e il JOIN elenca le coppie compatibili.
*/

SELECT DISTINCT Specializzazione FROM Docenti;
SELECT DISTINCT Categoria FROM Corsi;

SELECT

d.DocenteId,
c.CorsoId

FROM Docenti as d
JOIN Corsi as c
    ON c.[Categoria] =
        CASE
            WHEN d.Specializzazione IS NULL
                THEN 'Data Science'
            WHEN d.Specializzazione='Analisi Numerica'
                THEN 'Matematica'
            WHEN d.Specializzazione='Data Science'
                THEN 'Data science'
            WHEN d.Specializzazione='Ingegneria Matematica'
                THEN 'Matematica'
            WHEN d.Specializzazione='Intelligenza Artificiale'
                THEN 'Intelligenza Artificiale'
            WHEN d.Specializzazione='Programmazione'
                THEN 'Informatica'
            WHEN d.Specializzazione='Ricerca Operativa'
                THEN 'Informatica'
            WHEN d.Specializzazione='Sicurezza Dati'
                THEN 'Informatica'
        END

ORDER BY d.DocenteId;

/*
L'INSERT salva le coppie compatibili in DocentiCorsi. La data di assegnazione è quella di assunzione, se disponibile; altrimenti è la data corrente. Il resto modulo 3 distribuisce i tre ruoli in modo deterministico. UQ_DocenteCorso impedisce di duplicare una coppia docente-corso.
*/

INSERT INTO DocentiCorsi(DocenteId, CorsoId, [Data Assegnazione], Ruolo)
SELECT

d.DocenteId,
c.CorsoId,
CASE
    WHEN d.[Data Assunzione] IS NOT NULL THEN d.[Data Assunzione]
    ELSE CONVERT(DATE, GETDATE())
END,
CASE (d.DocenteId + c.CorsoId) % 3
    WHEN 0 THEN 'Responsabile'
    WHEN 1 THEN 'Docente'
    WHEN 2 THEN 'Collaboratore'
END

FROM Docenti as d
JOIN Corsi as c
    ON c.[Categoria] =
        CASE
            WHEN d.Specializzazione IS NULL
                THEN 'Data Science'
            WHEN d.Specializzazione='Analisi Numerica'
                THEN 'Matematica'
            WHEN d.Specializzazione='Data Science'
                THEN 'Data science'
            WHEN d.Specializzazione='Ingegneria Matematica'
                THEN 'Matematica'
            WHEN d.Specializzazione='Intelligenza Artificiale'
                THEN 'Intelligenza Artificiale'
            WHEN d.Specializzazione='Programmazione'
                THEN 'Informatica'
            WHEN d.Specializzazione='Ricerca Operativa'
                THEN 'Informatica'
            WHEN d.Specializzazione='Sicurezza Dati'
                THEN 'Informatica'
        END

SELECT * FROM DocentiCorsi
ORDER BY DocenteId;

/*
GROUP BY DocenteId conta quanti abbinamenti a corsi sono stati creati per ciascun docente.
*/

SELECT DocenteId, COUNT(*) AS Numero_Corsi FROM DocentiCorsi
GROUP BY DocenteId;

/*
PASSAGGIO 12 — PREPARAZIONE DEL CALENDARIO DELLE LEZIONI

Le durate dei corsi sono suddivise in lezioni da due ore; quando resta un'ora, il corso riceve un ultimo incontro di un'ora. Il totale delle durate del catalogo è 821 ore, cioè 411 incontri per anno scolastico.
*/

SELECT CorsoId, [Nome Corso], [Durata Ore], [Durata Ore]/2 + [Durata Ore] % 2 AS Numero_Lezioni,
CASE
    WHEN  [Durata Ore] % 2 = 0 THEN 2
    ELSE 1
END AS Ore_Utima_Lezione

FROM Corsi
ORDER BY CorsoId;

/*
Prima di pianificare si verifica che ciascun corso abbia almeno un DocenteCorso assegnato entro il 15 settembre 2000. LEFT JOIN mantiene anche i corsi senza abbinamenti e COUNT restituisce zero per questi corsi.
*/

SELECT c.CorsoId, c.[Nome Corso], COUNT(dc.DocenteCorsoId) AS NumeroDocentiAssegnati
FROM Corsi AS c
LEFT JOIN DocentiCorsi AS dc
    ON c.CorsoId = dc.CorsoId AND dc.[Data Assegnazione] <= DATEFROMPARTS(2000, 9, 15)

GROUP BY c.CorsoId, c.[Nome Corso]
ORDER BY c.CorsoId;

/*
Per il primo anno scolastico preparo una coppia corso-docente per ogni corso. ROW_NUMBER con ORDER BY NEWID assegna un ordine casuale agli abbinamenti validi; viene conservata la riga numero 1.
*/

CREATE TABLE #DocentiScelti2000
(CorsoId INT PRIMARY KEY,
DocenteCorsoId INT NOT NULL

);

GO

INSERT INTO #DocentiScelti2000 (CorsoId, DocenteCorsoId)
SELECT CorsoId, DocenteCorsoId
FROM
( SELECT CorsoId, DocenteCorsoId, ROW_NUMBER() OVER (PARTITION BY CorsoId ORDER BY NEWID()) AS Numero

FROM DocentiCorsi
WHERE [Data Assegnazione] <= DATEFROMPARTS(2000, 9, 15)
) AS Opzioni_disponibili

WHERE Numero =1;
GO

SELECT * FROM #DocentiScelti2000;

/*
La sequenza temporanea arriva a 60, un limite superiore al massimo numero di incontri richiesto dai corsi presenti. Serve a generare le posizioni 1, 2, 3... senza scrivere una riga a mano per ogni lezione.
*/

CREATE TABLE #NumeriLezioni(

Numero INT PRIMARY KEY

);
GO

DECLARE @Numero INT = 1;

WHILE @Numero <= 60
BEGIN
    INSERT INTO #NumeriLezioni (Numero)
    VALUES (@Numero);

    SET @Numero = @Numero +1;

SELECT sc.CorsoId, c.[Nome Corso], sc.DocenteCorsoId, n.Numero AS NumeroLezione,
    CASE
        WHEN n.Numero * 2 > c.[Durata Ore] THEN 1
        ELSE 2
    END AS OreLezione

FROM #DocentiScelti2000 AS sc
JOIN Corsi AS c
    ON sc.CorsoId=c.CorsoId
CROSS JOIN #NumeriLezioni AS n

WHERE n.Numero <= c.[Durata Ore]/2 + c.[Durata Ore]% 2

ORDER BY sc.CorsoId, n.Numero;

/*
#Lezioni2000 registra il piano degli incontri per ogni corso: DocenteCorsoId scelto, numero progressivo e durata del singolo incontro. La chiave composta impedisce due righe con lo stesso corso e numero di lezione.
*/

CREATE TABLE #Lezioni2000
(
    CorsoId INT NOT NULL,
    DocenteCorsoId INT NOT NULL,
    NumeroLezione INT NOT NULL,
    OreLezione INT NOT NULL,

    PRIMARY KEY (CorsoId, NumeroLezione)

);

GO

INSERT INTO #Lezioni2000 (CorsoId, DocenteCorsoId, NumeroLezione, OreLezione)
SELECT sc.CorsoId, sc.DocenteCorsoId, n.Numero,
    CASE
        WHEN n.Numero * 2 > c.[Durata Ore] THEN 1
        ELSE 2
    END

FROM #DocentiScelti2000 AS sc
JOIN Corsi AS c
    ON sc.CorsoId=c.CorsoId
CROSS JOIN #NumeriLezioni AS n

WHERE n.Numero <= c.[Durata Ore]/2 + c.[Durata Ore]% 2;

GO

SELECT * FROM #Lezioni2000;

/*
Questa tabella di appoggio stabilisce giorno e ora settimanali per ciascun corso e incontro. Giorno usa 0 per lunedì fino a 4 per venerdì. L'orario si riutilizza negli anni scolastici successivi.
*/

CREATE TABLE #OrarioSettimanale2000
(
    CorsoId INT NOT NULL,
    Incontro INT NOT NULL,
    Giorno INT NOT NULL,
    [Ora Inizio] TIME(0) NOT NULL,

    PRIMARY KEY (CorsoId, Incontro)
);
GO

INSERT INTO #OrarioSettimanale2000
(
    CorsoId,
    Incontro,
    Giorno,
    [Ora Inizio]
)
VALUES

(1,  1, 0, '09:00'),
(2,  1, 0, '11:00'),
(3,  1, 0, '14:00'),
(4,  1, 0, '16:00'),

(5,  1, 1, '09:00'),
(6,  1, 1, '11:00'),
(7,  1, 1, '14:00'),
(8,  1, 1, '16:00'),

(9,  1, 2, '09:00'),
(10, 1, 2, '11:00'),
(11, 1, 2, '14:00'),
(12, 1, 2, '16:00'),

(2,  2, 3, '09:00'),
(6,  2, 3, '11:00'),
(7,  2, 3, '14:00'),
(8,  2, 3, '16:00'),

(12, 2, 4, '09:00');
GO

SELECT
    c.[Nome Corso],
    o.Incontro,
    o.Giorno,
    o.[Ora Inizio]

FROM #OrarioSettimanale2000 AS o
JOIN Corsi AS c
    ON o.CorsoId = c.CorsoId

ORDER BY o.Giorno, o.[Ora Inizio];

/*
#Calendario2000 contiene i giorni feriali disponibili dal 18 settembre 2000 al 7 giugno 2001. SET DATEFIRST 1 fa iniziare la settimana di SQL Server dal lunedì; il WHILE avanza di un giorno alla volta.
*/

CREATE TABLE #Calendario2000
(
    [Data Lezione] DATE PRIMARY KEY,
    Giorno INT NOT NULL
);
GO

SET DATEFIRST 1;

DECLARE @Data DATE = DATEFROMPARTS(2000, 9, 18);

WHILE @Data <= DATEFROMPARTS(2001, 6, 7)
BEGIN

    IF DATEPART(WEEKDAY, @Data) BETWEEN 1 AND 5

    BEGIN

        INSERT INTO #Calendario2000 ([Data Lezione], Giorno)
        VALUES
        (
            @Data,
            DATEPART(WEEKDAY, @Data) - 1
        );

    END;

    SET @Data = DATEADD(DAY, 1, @Data);

END;
GO

/*
Dopo aver generato i feriali, questa DELETE rimuove le pause scolastiche e alcune festività. Le date nel formato AAAAMMGG sono interpretate in modo non ambiguo da SQL Server.
*/

DELETE FROM #Calendario2000
WHERE

    [Data Lezione] BETWEEN '20001223' AND '20010106'

    OR [Data Lezione] BETWEEN '20010412' AND '20010417'

    OR [Data Lezione] IN
    (
        '20001101',
        '20001208',
        '20010425',
        '20010501'
    );
GO

SELECT *
FROM #Calendario2000
ORDER BY [Data Lezione];

/*
Questa tabella abbina ogni corso e numero d'incontro a una data disponibile. La chiave primaria su CorsoId e NumeroLezione impedisce date duplicate per la stessa lezione del corso.
*/

CREATE TABLE #DateLezioni2000
(
    CorsoId INT NOT NULL,
    NumeroLezione INT NOT NULL,
    [Data Lezione] DATE NOT NULL,
    [Ora Inizio] TIME(0) NOT NULL,

    PRIMARY KEY (CorsoId, NumeroLezione)
);
GO

/*
JOIN collega ogni giorno del calendario agli incontri previsti in quel giorno della settimana. ROW_NUMBER numera le date in ordine cronologico separatamente per ciascun corso.
*/

INSERT INTO #DateLezioni2000
(
    CorsoId,
    NumeroLezione,
    [Data Lezione],
    [Ora Inizio]
)
SELECT
    o.CorsoId,

    ROW_NUMBER() OVER
    (
        PARTITION BY o.CorsoId
        ORDER BY cal.[Data Lezione], o.[Ora Inizio]
    ),

    cal.[Data Lezione],
    o.[Ora Inizio]

FROM #Calendario2000 AS cal
JOIN #OrarioSettimanale2000 AS o
    ON cal.Giorno = o.Giorno;
GO

SELECT
    c.[Nome Corso],
    l.DocenteCorsoId,
    l.NumeroLezione,
    d.[Data Lezione],
    d.[Ora Inizio],

    DATEADD(
        HOUR,
        l.OreLezione,
        d.[Ora Inizio]
    ) AS [Ora Fine]

FROM #Lezioni2000 AS l
JOIN #DateLezioni2000 AS d
    ON l.CorsoId = d.CorsoId
    AND l.NumeroLezione = d.NumeroLezione

JOIN Corsi AS c
    ON l.CorsoId = c.CorsoId

ORDER BY l.CorsoId, l.NumeroLezione;

/*
A ogni corso viene assegnata un'aula fissa. Il numero progressivo del corso viene abbinato al numero progressivo dell'aula; i corsi presenti sono 12 e le aule disponibili sono 25.
*/

CREATE TABLE #AuleCorsi2000
(
    CorsoId INT PRIMARY KEY,
    AulaId INT NOT NULL
);
GO

INSERT INTO #AuleCorsi2000 (CorsoId, AulaId)
SELECT
    c.CorsoId,
    a.AulaId

FROM
(
    SELECT
        CorsoId,
        ROW_NUMBER() OVER (ORDER BY CorsoId) AS Numero

    FROM #DocentiScelti2000
) AS c

JOIN
(
    SELECT
        AulaId,
        ROW_NUMBER() OVER (ORDER BY AulaId) AS Numero

    FROM Aule
) AS a
    ON c.Numero = a.Numero;
GO

SELECT
    c.CorsoId,
    c.[Nome Corso],
    a.AulaId,
    a.[Nome Aula],
    a.[Capacità]

FROM #AuleCorsi2000 AS ac
JOIN Corsi AS c
    ON ac.CorsoId = c.CorsoId
JOIN Aule AS a
    ON ac.AulaId = a.AulaId

ORDER BY c.CorsoId;
GO

/*
Inserimento definitivo delle lezioni del 2000/2001. Per ogni incontro pianificato il SELECT recupera docente-corso, aula, nome corso, data e ora; DATEADD calcola l'ora di fine. Descrizione viene impostata a NULL.
*/

INSERT INTO Lezioni
(
    DocenteCorsoId,
    AulaId,
    Titolo,
    Descrizione,
    [Data Lezione],
    [Ora Inizio],
    [Ora Fine]
)
SELECT
    l.DocenteCorsoId,
    ac.AulaId,

    CONCAT(
        c.[Nome Corso],
        N' - Lezione ',
        l.NumeroLezione
    ),

    NULL,

    d.[Data Lezione],
    d.[Ora Inizio],

    DATEADD(HOUR, l.OreLezione, d.[Ora Inizio])

FROM #Lezioni2000 AS l

JOIN #DateLezioni2000 AS d
    ON l.CorsoId = d.CorsoId
    AND l.NumeroLezione = d.NumeroLezione

JOIN #AuleCorsi2000 AS ac
    ON l.CorsoId = ac.CorsoId

JOIN Corsi AS c
    ON l.CorsoId = c.CorsoId;
GO

SELECT * FROM Lezioni;
GO

/*
Questo primo WHILE è un esempio di iterazione sugli anni 2001–2026: stampa il nome dell'anno e incrementa @Anno, ma non inserisce lezioni. Il popolamento effettivo è il blocco transazionale successivo.
*/

DECLARE @Anno INT = 2001;

WHILE @Anno <= 2026
BEGIN

    PRINT CONCAT('Anno scolastico ', @Anno, '/',@Anno + 1);

    SET @Anno = @Anno +1;

END;
GO

SET DATEFIRST 1;
/*
Il ciclo successivo crea le lezioni dei 26 anni rimanenti. SET DATEFIRST mantiene coerente il calcolo dei giorni; SET XACT_ABORT ON fa annullare la transazione se si verifica un errore SQL durante il popolamento.
*/

SET XACT_ABORT ON;

DECLARE @Anno INT = 2001;
DECLARE @Data DATE;
DECLARE @InizioLezioni DATE;

/*
BEGIN TRANSACTION raggruppa l'inserimento dei 26 anni: le modifiche vengono confermate insieme al COMMIT finale, se il ciclo termina senza errore.
*/

BEGIN TRANSACTION;

/*
A ogni iterazione il codice svuota e riutilizza le tabelle temporanee, seleziona un abbinamento docente-corso valido alla data iniziale, ricrea il calendario dell'anno, collega le date agli orari e inserisce le lezioni.
*/

WHILE @Anno <= 2026
BEGIN

DELETE FROM #DocentiScelti2000;
DELETE FROM #Lezioni2000;
DELETE FROM #Calendario2000;
DELETE FROM #DateLezioni2000;

SET @InizioLezioni = DATEFROMPARTS(@Anno, 9, 15);

WHILE DATEPART(WEEKDAY, @InizioLezioni) <> 1
BEGIN
SET @InizioLezioni =
DATEADD(DAY, 1, @InizioLezioni);
END;

INSERT INTO #DocentiScelti2000
(
CorsoId,
DocenteCorsoId
)
SELECT
CorsoId,
DocenteCorsoId
FROM
(
SELECT
dc.CorsoId,
dc.DocenteCorsoId,

ROW_NUMBER() OVER
(
PARTITION BY dc.CorsoId
ORDER BY NEWID()
) AS Numero

FROM DocentiCorsi AS dc
JOIN Docenti AS d
ON dc.DocenteId = d.DocenteId

WHERE dc.[Data Assegnazione] <= @InizioLezioni
AND
(
d.[Data Assunzione] IS NULL
OR d.[Data Assunzione] <= @InizioLezioni
)
) AS Disponibili

WHERE Numero = 1;

INSERT INTO #Lezioni2000
(
CorsoId,
DocenteCorsoId,
NumeroLezione,
OreLezione
)
SELECT
sc.CorsoId,
sc.DocenteCorsoId,
n.Numero,

CASE
WHEN n.Numero * 2 > c.[Durata Ore] THEN 1
ELSE 2
END

FROM #DocentiScelti2000 AS sc
JOIN Corsi AS c
ON sc.CorsoId = c.CorsoId
CROSS JOIN #NumeriLezioni AS n

WHERE n.Numero <=
c.[Durata Ore] / 2 + c.[Durata Ore] % 2;

SET @Data = @InizioLezioni;

WHILE @Data <= DATEFROMPARTS(@Anno + 1, 6, 7)
BEGIN

IF DATEPART(WEEKDAY, @Data) BETWEEN 1 AND 5
BEGIN

INSERT INTO #Calendario2000
(
[Data Lezione],
Giorno
)
VALUES
(
@Data,
DATEPART(WEEKDAY, @Data) - 1
);

END;

SET @Data = DATEADD(DAY, 1, @Data);

END;

DELETE FROM #Calendario2000
WHERE
[Data Lezione] BETWEEN
DATEFROMPARTS(@Anno, 12, 23)
AND DATEFROMPARTS(@Anno + 1, 1, 6)

OR [Data Lezione] BETWEEN
DATEFROMPARTS(@Anno + 1, 4, 12)
AND DATEFROMPARTS(@Anno + 1, 4, 17)

OR [Data Lezione] IN
(
DATEFROMPARTS(@Anno, 11, 1),
DATEFROMPARTS(@Anno, 12, 8),
DATEFROMPARTS(@Anno + 1, 4, 25),
DATEFROMPARTS(@Anno + 1, 5, 1)
);

INSERT INTO #DateLezioni2000
(
CorsoId,
NumeroLezione,
[Data Lezione],
[Ora Inizio]
)
SELECT
o.CorsoId,

ROW_NUMBER() OVER
(
PARTITION BY o.CorsoId
ORDER BY cal.[Data Lezione], o.[Ora Inizio]
),

cal.[Data Lezione],
o.[Ora Inizio]

FROM #Calendario2000 AS cal
JOIN #OrarioSettimanale2000 AS o
ON cal.Giorno = o.Giorno;

/*
Controllo di completezza: prima dell'INSERT definitivo il numero di incontri collocabili deve essere esattamente 411. Se non lo è, THROW interrompe il batch e segnala che l'anno non può essere completato con il calendario generato.
*/

IF
(
SELECT COUNT(*)
FROM #Lezioni2000 AS l
JOIN #DateLezioni2000 AS d
ON l.CorsoId = d.CorsoId
AND l.NumeroLezione = d.NumeroLezione
JOIN #AuleCorsi2000 AS ac
ON l.CorsoId = ac.CorsoId
) <> 411
BEGIN
THROW 50001,
N'Il calendario non contiene le 411 lezioni attese.',
1;
END;

/*
Lo stesso INSERT viene ripetuto nel ciclo per l'anno scolastico corrente, usando le tabelle temporanee ricostruite a ogni iterazione.
*/

INSERT INTO Lezioni
(
DocenteCorsoId,
AulaId,
Titolo,
Descrizione,
[Data Lezione],
[Ora Inizio],
[Ora Fine]
)
SELECT
l.DocenteCorsoId,
ac.AulaId,

CONCAT(
c.[Nome Corso],
N' - Lezione ',
l.NumeroLezione
),

NULL,

d.[Data Lezione],
d.[Ora Inizio],

DATEADD(HOUR, l.OreLezione, d.[Ora Inizio])

FROM #Lezioni2000 AS l
JOIN #DateLezioni2000 AS d
ON l.CorsoId = d.CorsoId
AND l.NumeroLezione = d.NumeroLezione
JOIN #AuleCorsi2000 AS ac
ON l.CorsoId = ac.CorsoId
JOIN Corsi AS c
ON l.CorsoId = c.CorsoId;

PRINT CONCAT(
N'Completato anno scolastico ',
@Anno,
N'/',
@Anno + 1
);

SET @Anno = @Anno + 1;

END;

/*
COMMIT rende permanenti le lezioni inserite nel ciclo annuale. Le lezioni del primo anno erano state inserite prima della transazione.
*/

COMMIT TRANSACTION;
GO

SELECT * FROM Lezioni;

/*
Queste query verificano il risultato: totale lezioni e riepilogo per anno scolastico, con numero di lezioni e somma delle ore calcolate dagli orari.
*/

SELECT COUNT(*) FROM Lezioni;

SELECT a.[Nome Anno],
COUNT(l.[Data Lezione]) AS Numero_Lezioni,
SUM(DATEDIFF(MINUTE, l.[Ora Inizio], l.[Ora Fine])) / 60.0 AS Totale_ore

FROM [Anni Scolastici] AS a
LEFT JOIN Lezioni as l
    ON l.[Data Lezione] BETWEEN a.[Data Inizio] AND a.[Data Fine]

GROUP BY a.[Nome Anno], a.[Data Inizio]

ORDER BY a.[Data Inizio];

/*
PASSAGGIO 13 — PREPARAZIONE DELLE ISCRIZIONI

Si prepara prima il numero di anni scolastici frequentati da ogni studente. COUNT conta gli anni collegati tramite StudentiClassi e Classi; GROUP BY produce un risultato per studente.
*/

CREATE TABLE #StudentiNumeroAnniScolastici
(
    StudenteId INT PRIMARY KEY,
    Numero_anni_scolastici INT
);
GO

INSERT INTO #StudentiNumeroAnniScolastici(StudenteId, Numero_anni_scolastici)
    SELECT s.StudenteId, count(c.[Anno Scolastico Id])
    from StudentiClassi as s
    join Classi as c
    on s.ClasseId = c.ClasseId
    group by s.StudenteId;

SELECT * FROM #StudentiNumeroAnniScolastici;

/*
Per ogni studente vengono selezionati due corsi per ogni anno frequentato. Il CROSS JOIN crea le possibili coppie studente-corso; ROW_NUMBER con NEWID le ordina casualmente e il filtro mantiene le prime 2 x numero anni.
*/

CREATE TABLE #StudentiCorsi
(
    StudenteId INT,
    CorsoId INT NOT NULL
);
GO

INSERT INTO #StudentiCorsi(StudenteId, CorsoId)
SELECT StudenteId, CorsoId
FROM(
        SELECT s.StudenteId, c.CorsoId, nas.Numero_anni_scolastici, ROW_NUMBER() OVER (PARTITION BY s.StudenteId ORDER BY NEWID()) AS Numero

FROM Studenti AS s
CROSS JOIN Corsi AS c
JOIN #StudentiNumeroAnniScolastici AS nas
ON s.StudenteId=nas.StudenteId
) AS Opzioni_disponibili
WHERE Numero <= (2*Numero_anni_scolastici);
GO

SELECT * FROM #StudentiCorsi;

/*
Ora si associa ogni corso scelto a un anno frequentato. Le ROW_NUMBER numerano separatamente gli anni dello studente e i suoi corsi; (Numero_Corso + 1) / 2 assegna i corsi 1 e 2 al primo anno, 3 e 4 al secondo e così via.
*/

CREATE TABLE #StudentiCorsiAnno
(
    StudenteId INT NOT NULL,
    CorsoId INT NOT NULL,
    AnnoScolasticoId INT NOT NULL,
    [Data Iscrizione] DATE NOT NULL
);
GO

INSERT INTO #StudentiCorsiAnno(StudenteId, CorsoId, AnnoScolasticoId, [Data Iscrizione])
SELECT
anni.StudenteId, corsi.CorsoId, anni.[Anno Scolastico Id], anni.[Data Ingresso]
FROM
    (
        SELECT sc.StudenteId, cl.[Anno Scolastico Id], sc.[Data Ingresso], ROW_NUMBER() OVER (PARTITION BY sc.StudenteId ORDER BY sc.[Data Ingresso], sc.ClasseId) AS Numero_Anno
        FROM StudentiClassi AS sc
        JOIN Classi as cl
            ON sc.ClasseId=cl.ClasseId
    ) AS anni

JOIN
(
    SELECT StudenteId, CorsoId, ROW_NUMBER() OVER (PARTITION BY StudenteId ORDER BY CorsoId) AS Numero_Corso
    FROM #StudentiCorsi

) AS corsi
    ON anni.StudenteId=corsi.StudenteId
    AND anni.Numero_Anno =(corsi.Numero_Corso +1)/2;

GO

SELECT * FROM #StudentiCorsiAnno
ORDER BY StudenteId;

/*
Scrittura nella tabella definitiva Iscrizioni. La data è quella di ingresso nella classe corrispondente. L'anno scolastico con ID 27 riceve Attiva; per gli anni precedenti il CASE assegna soprattutto Completata, poi Sospesa e infine Annullata in base all'ID dello studente.
*/

INSERT INTO Iscrizioni(StudenteId, CorsoId, AnnoScolasticoId, [Data Iscrizione], Stato)

SELECT sca.StudenteId, sca.CorsoId, sca.AnnoScolasticoId, sca.[Data Iscrizione],
    CASE
        WHEN sca.AnnoScolasticoId =27 THEN 'Attiva'
        WHEN sca.StudenteId % 10 < 7 THEN 'Completata'
        WHEN sca.StudenteId % 10 < 9 THEN 'Sospesa'
        ELSE 'Annullata'
    END

FROM #StudentiCorsiAnno AS sca;
GO

SELECT * FROM Iscrizioni
ORDER BY AnnoScolasticoId DESC;

/*
PASSAGGIO 14 — INSERIMENTO DEI VOTI

Il SELECT genera un voto, una data e una tipologia per ogni iscrizione. Il voto varia da 3 a 10; Tipo è scelto tra i valori ammessi dal CHECK. IscrizioneId collega la valutazione allo studente e al corso.
*/

INSERT INTO Voti(IscrizioneId, Voto, [Data Voto], Tipo)
SELECT IscrizioneId,
        CASE (StudenteId + IscrizioneId) % 9
        WHEN 0 THEN 3
        WHEN 1 THEN 4
        WHEN 2 THEN 5
        WHEN 3 THEN 6
        WHEN 4 THEN 7
        WHEN 5 THEN 8
        WHEN 6 THEN 9
        WHEN 7 THEN 10
        ELSE 6

        END,

        /*
Il CASE genera date in mesi successivi rispetto alla data d'iscrizione (15 settembre, derivata da StudentiClassi): ottobre, novembre, dicembre oppure il 15 gennaio dell'anno seguente. Il numero di giorni aggiunto resta valido per questo giorno d'iscrizione.
*/

CASE (DAY([Data Iscrizione]) + CorsoId) % 4
        WHEN 0 THEN DATEFROMPARTS(YEAR([Data Iscrizione]), MONTH([Data Iscrizione]) +3, DAY([Data Iscrizione]) +2)
        WHEN 1 THEN DATEFROMPARTS(YEAR([Data Iscrizione]), MONTH([Data Iscrizione]) +2, DAY([Data Iscrizione]) +3)
        WHEN 2 THEN DATEFROMPARTS(YEAR([Data Iscrizione]), MONTH([Data Iscrizione]) +1, DAY([Data Iscrizione]) +10)
        ELSE DATEFROMPARTS(YEAR([Data Iscrizione]) +1, 1, 15)
        END,

        CASE (StudenteId + CorsoId) % 5
        WHEN 0 THEN 'Scritto'
        WHEN 1 THEN 'Orale'
        WHEN 2 THEN 'Pratico'
        WHEN 3 THEN 'Progetto'
        ELSE 'Altro'
        END

FROM Iscrizioni;

SELECT COUNT(*) FROM Voti;

/*
PASSAGGIO 15 — INSERIMENTO DEI PAGAMENTI

Viene generato un pagamento per ogni iscrizione. Il JOIN con Corsi recupera il costo; CASE genera data, metodo di pagamento e stato. Gli importi sono basati sul costo sintetico del corso.
*/

INSERT INTO Pagamenti(IscrizioneId, [Data Pagamento], Importo, MetodoPagamento, Stato)
SELECT i.IscrizioneId,
    CASE i.IscrizioneId % 4
    WHEN 0 THEN DATEFROMPARTS(YEAR([Data Iscrizione]), MONTH([Data Iscrizione]), 1)
    WHEN 1 THEN DATEFROMPARTS(YEAR([Data Iscrizione]), MONTH([Data Iscrizione]) -1, 28)
    WHEN 2 THEN DATEFROMPARTS(YEAR([Data Iscrizione]), MONTH([Data Iscrizione]) -1, 17)
    ELSE DATEFROMPARTS(YEAR([Data Iscrizione]), MONTH([Data Iscrizione]), 14)
    END,

    c.Costo,

    CASE
    WHEN c.Costo >=1000 THEN 'Carta di Credito'
    WHEN c.Costo <1000 AND c.Costo >= 800 THEN 'Bonifico'
    WHEN c.Costo < 800 AND c.Costo >= 600 THEN 'PayPal'
    WHEN c.Costo < 600 THEN 'Contanti'
    END,

    CASE
    /*
ATTENZIONE — lo stato consentito in Iscrizioni è Annullata, con due "n". Qui compare Annulata, con una sola "n": il confronto non sarà mai vero, quindi i rami Fallito e Rimborsato non verranno assegnati alle iscrizioni annullate.
*/

WHEN i.Stato = 'Annulata' AND IscrizioneId % 2 = 0 THEN 'Fallito'
    WHEN i.Stato = 'Annulata' AND IscrizioneId % 2 = 1 THEN 'Rimborsato'
    WHEN YEAR([Data Iscrizione])= 2026 THEN 'In Attesa'
    ELSE 'Completato'
    END

FROM Iscrizioni AS i
JOIN Corsi AS c
ON i.CorsoId=c.CorsoId;

SELECT *FROM Pagamenti;

/*
PASSAGGIO 16 — INSERIMENTO DELLE PRESENZE

Per ogni iscrizione Attiva o Completata, il JOIN cerca le lezioni dello stesso corso/docente e comprese nell'anno scolastico dell'iscrizione. Vengono escluse le lezioni precedenti alla data d'iscrizione.

Stato è distribuito deterministicamente con il resto della somma StudenteId + LezioneId divisa per 20: 16 casi su 20 Presente, 2 Assente, 1 Ritardo e 1 Giustificato. [Ora Registrazione] viene fornita esplicitamente, quindi il DEFAULT della tabella non interviene.
*/

INSERT INTO Presenze
(
    StudenteId,
    LezioneId,
    Stato,
    [Ora Registrazione]
)
SELECT
    i.StudenteId,
    l.LezioneId,

    CASE
        WHEN (i.StudenteId + l.LezioneId) % 20 < 16
            THEN 'Presente'
        WHEN (i.StudenteId + l.LezioneId) % 20 < 18
            THEN 'Assente'
        WHEN (i.StudenteId + l.LezioneId) % 20 = 18
            THEN 'Ritardo'
        ELSE 'Giustificato'
    END,

    /*
CAST converte la combinazione di data e ora in DATETIME2(0), senza frazioni di secondo. DATEADD aggiunge 15 minuti all'ora d'inizio della lezione.
*/

DATEADD(MINUTE,15,CAST(CONCAT(l.[Data Lezione], ' ', l.[Ora Inizio]) AS DATETIME2(0)))

FROM Iscrizioni AS i
JOIN DocentiCorsi AS dc
    ON i.CorsoId = dc.CorsoId
JOIN Lezioni AS l
    ON l.DocenteCorsoId = dc.DocenteCorsoId
JOIN [Anni Scolastici] AS a
    ON a.AnnoScolasticoId = i.AnnoScolasticoId
    AND l.[Data Lezione] BETWEEN a.[Data Inizio] AND a.[Data Fine]

WHERE i.Stato IN ('Attiva', 'Completata')
  AND l.[Data Lezione] >= i.[Data Iscrizione];

GO

