USE ScuolaDb;


-- inserendo GO esegue i comandi separatamente anche se vengono mandati in esecuzione insieme

-- INSERIMENTO DEI DATI NELLE TABELLE insert.sql (si può fare anche nello stesso script sql)
/*

--per INSERIRE i dati/record in una tabella - INSERT INTO

INSERT INTO <nome_tabella> (colonna1, colonna2)
VALUES
    ('valore1.1', valore1.2),        --inserisco la prima coppia di dati
    ('valore 2.1', valore2.2),       --inserisco la seconda coppia di dati
    ('valore3.1', valore3.2);        --inserisco la terza coppia di dati


--per vederli con un ordine

SELECT *
FROM Aule
ORDER BY AulaId;


--per MODIFICARE un campo già inserito

UPDATE <nome_tabella>
SET Capacità = 40       (cosa modificare = nuovo dato da inserire)
WHERE AulaId = 1;       (di quale n-ulpa dei dati - identificato dall'Id)

--per ELIMINARE un campo

DELETE FROM <nome_tabella>
WHERE AulaId = 3;       (di quale n-ulpa dei dati - identificato dall'Id)

Senza WHERE, modifichi/elimini tutte le righe della tabella.

Togliere soltanto un valore, mantenendo la riga
UPDATE <nome_tabella>
SET Capacità = NULL
WHERE AulaId = 1; 

*/


INSERT INTO Studenti
VALUES
('Lilianaa', 'Lancellotti', '20000416', 'llancellotti12@gmail.com', '3883421681', 'LNCLLN00D56F839W', 1)
('Giuseppina', 'Bennici', '19951005', 'giusby@gmail.com', 'non me lo ricordo', 'boh', 0);


UPDATE Studenti
SET Nome = 'Liliana';


GO

SELECT *
FROM Studenti
ORDER BY StudenteId;


DELETE FROM Studenti;

GO


INSERT INTO Studenti
VALUES
('Liliana', 'Lancellotti', '2000-04-16', 'lili-lancy@gmail.com', '123456789', 'LNCLLN12D56F345W', 1);

INSERT INTO Studenti (Nome, Cognome, [Data di nascita], Email, Telefono, [Codice Fiscale])
VALUES
('Mario', 'Rossi', '1999-01-01', 'mario-rossi@gmail.com', '9876543', 'MRSROS00124');

INSERT INTO Studenti
VALUES
('Anna', 'Maria', '1990-01-01', 'anna-maria@gmail.com', '9876542', 'ANMARI1379', DEFAULT);


SELECT *
FROM Studenti
ORDER BY Nome;


UPDATE Studenti
SET Nome = 'Mario'
WHERE Nome = 'Maria' AND Cognome = 'Rossi';     

INSERT INTO Studenti
VALUES
('Mario', 'Nero', '1999-01-01', 'mario-rossi2@gmail.com', '333333', 'MRSNER89', DEFAULT);


UPDATE Studenti
SET [Data di nascita] = '1971-03-05', Telefono = '3335672345'
WHERE Nome = 'MariO';     -- è case-insensitive (Mario e MariO è uguale)


SELECT * FROM Corsi;

INSERT INTO Corsi

VALUES
('SQL Server', 'Analisi e gestione dei dati', 12, 60),
('Programmazione C++', 'Fondamenti di programmazione', 10, 60),
('Power BI', 'Creazione di dashboard', 10, 40),
('Database administration', 'Gestione e sicurezza', 14, 90);

 INSERT INTO Docenti
VALUES
('Moussa', 'Salisou',
 'moussa@email.it', '3401111111',
 'SQL Server e Data Analysis',
 'SLSMSS90A01H501A'),

('Antonio', 'Bianchi',
 'antonio@email.it', '3402222222',
 'Programmazione C#',
 'BNCNTN85B12H501B'),

('Laura', 'Verdi',
 'laura@email.it', '3403333333',
 'Python e Machine Learning',
 'VRDLRA88C45H501C'),

('Marco', 'Rossi',
 'marco.docente@email.it', '3404444444',
 'Power BI e Business Intelligence',
 'RSSMRC80D15H501D');

 SELECT * FROM Docenti;

 INSERT INTO Aule
VALUES
('Aula Informatica 1', 25),
('Aula Informatica 2', 20),
('Laboratorio SQL', 15),
('Laboratorio Python', 18),
('Aula Formazione', 30);

SELECT * FROM Aule;

SELECT * FROM Studenti;


INSERT INTO Iscrizioni
VALUES
(3, 4, '2026-01-02'),
(4, 5, '2026-01-03'),
(7, 6, '2026-01-04'),
(8, 7, '2026-01-05');

SELECT * FROM Iscrizioni;

--capire meglio. come associarli senza vedere uno ad uno ??
--come scambiare ??





