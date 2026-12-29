/*
PROGETTO ScuolaDbSQL — modifiche successive allo schema

Eseguire questo file dopo 01_Creazione_Database.sql e prima di inserire dati. Le modifiche che aggiungono colonne NOT NULL presuppongono che le tabelle siano ancora vuote.
*/

USE ScuolaDbSQL;
GO

/*
(xiii) TABELLA StudentiClassi

SCOPO:
Conservare le assegnazioni degli studenti alle classi senza perdere lo storico quando uno studente passa alla classe successiva.

COSA MEMORIZZA:
Una riga per studente e classe, con data di ingresso e, se presente, data di uscita. NULL in Data Uscita indica che non è stata registrata una fine dell'assegnazione.

CONTIENE I SEGUENTI CAMPI:
- StudenteClasseId INT NOT NULL IDENTITY: identificativo progressivo e chiave primaria.
- StudenteId INT NOT NULL: chiave esterna verso Studenti.
- ClasseId INT NOT NULL: chiave esterna verso Classi.
- [Data Ingresso] DATE NOT NULL: inizio dell'assegnazione; DEFAULT usa la data corrente se omessa.
- [Data Uscita] DATE NULL: fine dell'assegnazione; il CHECK non permette una data precedente all'ingresso.

L'indice UNIQUE filtrato consente al massimo una riga senza Data Uscita per ogni studente.
*/

CREATE TABLE StudentiClassi(

    StudenteClasseId INT IDENTITY(1,1) NOT NULL
    CONSTRAINT PK_StudenteClasse PRIMARY KEY (StudenteClasseId),

    StudenteId INT NOT NULL
    CONSTRAINT FK_StudenteClasse_Studente FOREIGN KEY (StudenteId)
    REFERENCES Studenti(StudenteId),

    ClasseId INT NOT NULL
    CONSTRAINT FK_StudenteClasse_Classe FOREIGN KEY (ClasseId)
    REFERENCES Classi(ClasseId),

    [Data Ingresso] DATE NOT NULL
    CONSTRAINT DF_StudenteClasse_DataIngresso DEFAULT (CONVERT(DATE, GETDATE())),

    [Data Uscita] DATE NULL,

    CONSTRAINT CK_StudenteClasse_Date CHECK (
        [Data Uscita] IS NULL OR ([Data Uscita] >= [Data Ingresso])
        )

);

/*
L'indice UNIQUE filtrato riguarda solo le righe con Data Uscita NULL. Impedisce che uno studente abbia più di un'assegnazione senza data di uscita; lo storico delle assegnazioni concluse resta conservato.
*/

CREATE UNIQUE INDEX UX_StudenteClasse_Attiva ON StudentiClassi(StudenteId)
WHERE [Data Uscita] IS NULL;

GO

/*
sp_help mostra i dettagli della tabella creata, tra cui colonne, tipi e vincoli. È un controllo di struttura: non inserisce né modifica dati.
*/

EXEC sp_help 'dbo.StudentiClassi';

/*
Prima si rimuove la FOREIGN KEY che dipende da Studenti.ClasseId; dopo si può eliminare la colonna. Il collegamento storico è ormai gestito da StudentiClassi.
*/

ALTER TABLE Studenti
DROP CONSTRAINT FK_Studente_Classe;

ALTER TABLE Studenti
DROP COLUMN ClasseId;

GO

SELECT
    TABLE_NAME AS NomeTabella,
    CONSTRAINT_NAME AS NomeVincolo,
    CONSTRAINT_TYPE AS TipoVincolo
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
WHERE TABLE_NAME = 'Studenti'

/*
Il vincolo UNIQUE evita di ripetere la stessa assegnazione dello studente alla stessa classe con la stessa data di ingresso. Uno studente può comunque avere assegnazioni diverse nel tempo.
*/

ALTER TABLE StudentiClassi
ADD CONSTRAINT UQ_StudenteClasse_Assegnazione UNIQUE (StudenteId, ClasseId, [Data Ingresso]);

GO

/*
Questa FOREIGN KEY composta è una modifica intermedia: obbliga la coppia DocenteId-CorsoId della lezione a esistere in DocentiCorsi. Più avanti la relazione viene semplificata usando direttamente DocenteCorsoId.
*/

ALTER TABLE Lezioni
ADD CONSTRAINT FK_Lezione_DocenteCorso FOREIGN KEY (DocenteId, CorsoId)
REFERENCES DocentiCorsi(DocenteId, CorsoId);

GO

/*
Il vincolo impedisce che due lezioni inizino nella stessa aula, nella stessa data e alla stessa ora. Controlla l'uguaglianza dell'ora di inizio, non ogni possibile sovrapposizione di intervalli.
*/

ALTER TABLE Lezioni
ADD CONSTRAINT UQ_Lezioni_Aula_Orario UNIQUE (AulaId, [Data Lezione], [Ora Inizio]);

GO

/*
Questo vincolo intermedio evita che lo stesso docente abbia due lezioni con la stessa data e la stessa ora di inizio.
*/

ALTER TABLE Lezioni
ADD CONSTRAINT UQ_Docente_data_Orario UNIQUE (DocenteId, [Data Lezione], [Ora Inizio]);

GO

/*
Aggiunge a Lezioni la chiave dell'abbinamento docente-corso. Il file va eseguito prima del popolamento: la nuova colonna è NOT NULL e qui non viene fornito un valore per eventuali lezioni già presenti.
*/

ALTER TABLE Lezioni
ADD DocenteCorsoId INT NOT NULL,
    CONSTRAINT FK_Lezione_DocenteCorsoId FOREIGN  KEY (DocenteCorsoId) REFERENCES DocentiCorsi(DocenteCorsoId);

GO

/*
Rimuove i vincoli basati sulle colonne separate DocenteId e CorsoId. La nuova FOREIGN KEY su DocenteCorsoId identifica già una coppia docente-corso esistente.
*/

ALTER TABLE Lezioni
DROP CONSTRAINT FK_Lezione_DocenteCorso, FK_Lezione_Docente, FK_Lezione_Corso;

GO

/*
I vincoli UNIQUE precedenti usano le colonne che stanno per essere eliminate. Vengono quindi rimossi prima di ricrearli sulla nuova struttura.
*/

ALTER TABLE Lezioni
DROP CONSTRAINT UQ_Lezione, UQ_Docente_data_Orario;

GO

/*
Ricrea i vincoli di unicità usando DocenteCorsoId. La lezione viene identificata dal suo abbinamento docente-corso, aula, data e orari; lo stesso abbinamento non può avere due inizi uguali nello stesso giorno.
*/

ALTER TABLE Lezioni
ADD CONSTRAINT UQ_Lezione UNIQUE (DocenteCorsoId, AulaId, [Data Lezione], [Ora Inizio], [Ora Fine]),
    CONSTRAINT UQ_Docente_data_Orario UNIQUE (DocenteCorsoId, [Data Lezione], [Ora Inizio]);

GO

/*
Solo dopo aver aggiunto la nuova FOREIGN KEY e ricreato i vincoli si possono eliminare DocenteId e CorsoId da Lezioni.
*/

ALTER TABLE Lezioni
DROP COLUMN DocenteId, CorsoId;

GO

/*
La modifica sostituisce il controllo che ammetteva importi pari a zero con uno che richiede importi positivi. Si elimina il CHECK precedente prima di aggiungere quello nuovo.
*/

ALTER TABLE Pagamenti
DROP CONSTRAINT CK_Pagamento_Importo;

GO

ALTER TABLE Pagamenti
ADD CONSTRAINT  CK_Pagamento_Importo CHECK (Importo > 0);

GO

