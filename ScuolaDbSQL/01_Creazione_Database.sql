

/*
PROGETTO ScuolaDbSQL — creazione iniziale

Questo script crea il database e le tabelle di base della scuola. Le descrizioni delle tabelle indicano lo scopo, i dati conservati e tutti i campi definiti qui.

Ordine di esecuzione del progetto:
1. eseguire questo file per creare il database e lo schema iniziale;
2. eseguire 02_ModificheSchema.sql per aggiungere StudentiClassi e completare le modifiche allo schema;
3. eseguire 04_Popolamento_Dati.sql per inserire i dati di esempio.

Il database deve chiamarsi ScuolaDbSQL, come indicato anche nel comando USE.
*/

/*
NOTA DI REVISIONE: nel file originale le definizioni delle tabelle Studenti, Corsi e Iscrizioni hanno una virgola dopo l'ultimo campo o vincolo, immediatamente prima di ). In T-SQL la virgola finale va rimossa per poter eseguire quelle definizioni. Il dettaglio è segnalato anche vicino a ciascun punto.
*/

CREATE DATABASE ScuolaDbSQL;

GO

/*
CREATE DATABASE crea un nuovo database vuoto. GO invia il batch a SQL Server; il successivo USE seleziona il database su cui lavoreranno i comandi seguenti.
*/

USE ScuolaDbSQL;
GO

/*
(i) TABELLA [Anni Scolastici]

SCOPO:
Organizzare il database per anno scolastico e indicare quale anno è attualmente attivo.

COSA MEMORIZZA:
Una riga per ogni anno scolastico, con il nome, le date di inizio e fine e lo stato di attività.

CONTIENE I SEGUENTI CAMPI:
- AnnoScolasticoId INT NOT NULL IDENTITY: identificativo progressivo e chiave primaria.
- [Nome Anno] NVARCHAR(20) NOT NULL: etichetta, per esempio 2000/2001; UNIQUE ne impedisce i duplicati.
- [Data Inizio] DATE NOT NULL: primo giorno dell'anno scolastico.
- [Data Fine] DATE NOT NULL: ultimo giorno; il CHECK richiede che sia successivo alla data iniziale.
- Attivo BIT NOT NULL: indica se l'anno è attivo; il DEFAULT iniziale è 0.

L'indice UNIQUE filtrato aggiunto subito dopo consente al massimo un anno con Attivo = 1.
*/

CREATE TABLE [Anni Scolastici]
(
    AnnoScolasticoId INT IDENTITY(1,1) NOT NULL,

    CONSTRAINT PK_AnniScolastici PRIMARY KEY (AnnoScolasticoId),

    [Nome Anno] NVARCHAR(20) NOT NULL,
    CONSTRAINT UQ_AnniScolastici_Nome
        UNIQUE ([Nome Anno]),

    [Data Inizio] DATE NOT NULL,

    [Data Fine] DATE NOT NULL,
    CONSTRAINT CK_AnniScolastici_Date
        CHECK ([Data Fine] > [Data Inizio]),

    Attivo BIT NOT NULL

        CONSTRAINT DF_AnniScolastici_Attivo DEFAULT (0)

);
GO

/*
CREATE UNIQUE INDEX crea un indice con valori univoci. Il filtro WHERE Attivo = 1 applica il vincolo soltanto agli anni attivi: possono esserci molte righe inattive (0), ma al massimo una attiva (1).
*/

CREATE UNIQUE INDEX UQ_AnniScolastici_Attivo ON [Anni Scolastici](Attivo) WHERE Attivo = 1;

GO

    /*
sp_rename rinomina oggetti già esistenti. Qui vengono rinominati i vincoli della tabella; il terzo argomento OBJECT indica che si tratta di oggetti e non di colonne.
*/

EXEC sp_rename 'dbo.PK_AnniScolastici', 'PK_AnnoScolastico', 'OBJECT';
    EXEC sp_rename 'UQ_AnniScolastici_Nome', 'UQ_AnnoScolastico_Nome', 'OBJECT';
    EXEC sp_rename 'CK_AnniScolastici_Date', 'CK_AnnoScolastico_Date', 'OBJECT';
    EXEC sp_rename 'DF_AnniScolastici_Attivo', 'DF_AnnoScolastico_Attivo', 'OBJECT';
    GO

/*
(ii) TABELLA Docenti

SCOPO:
Gestire l'anagrafica dei docenti e i dati utili per assegnarli a corsi e classi.

COSA MEMORIZZA:
Una riga per docente, con informazioni personali, contatti, specializzazione, data di assunzione e stato.

CONTIENE I SEGUENTI CAMPI:
- DocenteId INT NOT NULL IDENTITY: identificativo progressivo e chiave primaria.
- Nome NVARCHAR(50) NOT NULL: nome del docente.
- Cognome NVARCHAR(50) NOT NULL: cognome del docente.
- [Data di Nascita] DATE NOT NULL: data di nascita.
- Email NVARCHAR(150) NOT NULL: indirizzo email univoco.
- Cellulare NVARCHAR(150) NULL: numero di telefono facoltativo.
- [Codice Fiscale] NVARCHAR(16) NOT NULL: valore univoco; il CHECK richiede 16 caratteri.
- Specializzazione NVARCHAR(50) NULL: area di specializzazione facoltativa.
- [Data Assunzione] DATE NULL: data di assunzione; se omessa, il DEFAULT usa la data corrente.
- Attivo BIT NOT NULL: stato del docente; il DEFAULT definito è 0.
*/

CREATE TABLE Docenti(

    DocenteId INT IDENTITY(1,1) NOT NULL,
    CONSTRAINT PK_Docente PRIMARY KEY (DocenteId),

    Nome NVARCHAR(50) NOT NULL,
    Cognome NVARCHAR(50) NOT NULL,

    [Data di Nascita] DATE NOT NULL,

    Email NVARCHAR(150) NOT NULL,
    CONSTRAINT UQ_Email_Docente UNIQUE (Email),

    Cellulare NVARCHAR(150),

    [Codice Fiscale] NVARCHAR(16) NOT NULL,
    CONSTRAINT CK_lunghezza_CF_Docente CHECK (LEN([Codice Fiscale]) = 16),

    CONSTRAINT UQ_CF_Docente UNIQUE ([Codice Fiscale]),

    Specializzazione NVARCHAR(50) NULL,

    [Data Assunzione] DATE DEFAULT (GETDATE()),

    Attivo BIT NOT NULL CONSTRAINT DF_Docente_Attivo DEFAULT (0)
);

GO

/*
(iii) TABELLA Aule

SCOPO:
Descrivere le aule che la scuola può assegnare alle lezioni.

COSA MEMORIZZA:
Una riga per aula, con nome, tipologia, capacità, piano e stato di attività.

CONTIENE I SEGUENTI CAMPI:
- AulaId INT NOT NULL IDENTITY: identificativo progressivo e chiave primaria.
- [Nome Aula] NVARCHAR(100) NOT NULL: nome univoco dell'aula.
- [Tipo Aula] NVARCHAR(100) NOT NULL: tipologia o uso dell'aula.
- [Capacità] INT NOT NULL: numero di posti; il CHECK richiede un valore maggiore di zero.
- Piano INT NULL: piano dell'edificio, facoltativo.
- Attiva BIT NOT NULL: indica se l'aula è attiva. In questa definizione il DEFAULT è poi sostituito da 0 con ALTER TABLE.
*/

CREATE TABLE Aule
(

    AulaId INT IDENTITY(1,1) NOT NULL,
    CONSTRAINT PK_Aula PRIMARY KEY (AulaId),

    [Nome Aula] NVARCHAR(100) NOT NULL,
    CONSTRAINT UQ_Nome_Aula UNIQUE ([Nome Aula]),

    [Tipo Aula] NVARCHAR(100) NOT NULL,

    [Capacità] INT NOT NULL,
    CONSTRAINT CK_Aula_Capacita CHECK ([Capacità] > 0),

    Piano INT NULL,

    Attiva BIT NOT NULL CONSTRAINT DF_Aula_Attiva DEFAULT (1)
);
GO

/*
ALTER TABLE modifica una tabella già creata. Un DEFAULT non si modifica direttamente: prima si elimina il vincolo con DROP CONSTRAINT e poi lo si ricrea con il valore desiderato.
*/

ALTER TABLE Aule
DROP CONSTRAINT DF_Aula_Attiva;
GO

ALTER TABLE Aule
ADD CONSTRAINT DF_Aula_Attiva DEFAULT (0) FOR Attiva;

GO

/*
(iv) TABELLA Classi

SCOPO:
Organizzare la scuola in livelli e associare ciascun livello a un anno scolastico e a un docente tutor.

COSA MEMORIZZA:
Una riga per classe nell'anno scolastico corrispondente, insieme al tutor e a una descrizione facoltativa.

CONTIENE I SEGUENTI CAMPI:
- ClasseId INT NOT NULL IDENTITY: identificativo progressivo e chiave primaria.
- [Nome Classe] NVARCHAR(100) NOT NULL: nome o livello, per esempio Primo anno.
- [Anno Scolastico Id] INT NOT NULL: chiave esterna verso [Anni Scolastici].
- [Tutor Docente Id] INT NOT NULL: chiave esterna verso Docenti.
- Descrizione NVARCHAR(250) NULL: descrizione facoltativa.

Il vincolo UNIQUE impedisce di creare due classi con lo stesso nome nello stesso anno.
*/

CREATE TABLE Classi
(
    ClasseId INT IDENTITY(1,1) NOT NULL,
    CONSTRAINT PK_Classe PRIMARY KEY (ClasseId),

    [Nome Classe] NVARCHAR(100) NOT NULL,

    [Anno Scolastico Id] INT NOT NULL,

    [Tutor Docente Id] INT NOT NULL,

    Descrizione NVARCHAR(250) NULL,

    CONSTRAINT UQ_Classe_Anno UNIQUE ([Nome Classe], [Anno Scolastico Id]),

    CONSTRAINT FK_Classe_AnnoScolastico FOREIGN KEY ([Anno Scolastico Id])
        REFERENCES [Anni Scolastici](AnnoScolasticoId),

    CONSTRAINT FK_Classe_TutorDocente FOREIGN KEY ([Tutor Docente Id])
        REFERENCES Docenti(DocenteId)

);
GO

/*
(v) TABELLA Studenti

SCOPO:
Gestire l'anagrafica degli studenti iscritti alla scuola.

COSA MEMORIZZA:
Una riga per studente, con dati personali e di contatto. Questa definizione iniziale contiene ClasseId; 02_ModificheSchema.sql lo rimuove e registra lo storico delle classi in StudentiClassi.

CONTIENE I SEGUENTI CAMPI:
- StudenteId INT NOT NULL IDENTITY: identificativo progressivo e chiave primaria.
- Nome NVARCHAR(50) NOT NULL: nome.
- Cognome NVARCHAR(50) NOT NULL: cognome.
- [Data di Nascita] DATE NOT NULL: data di nascita.
- Sesso CHAR(1) NULL: il CHECK ammette M o F quando è valorizzato.
- [Codice Fiscale] NVARCHAR(16) NOT NULL: deve avere 16 caratteri ed essere univoco.
- Email NVARCHAR(150) NULL: email facoltativa; l'indice filtrato rende univoche quelle valorizzate.
- Cellulare NVARCHAR(150) NULL: telefono facoltativo.
- Indirizzo NVARCHAR(150) NULL: indirizzo facoltativo.
- Citta NVARCHAR(100) NULL: città facoltativa.
- ClasseId INT NOT NULL: chiave esterna iniziale verso Classi; viene rimossa nello script 02.
- Attivo BIT NOT NULL: stato dello studente, con DEFAULT pari a 1.
- [Data Registrazione] DATE NOT NULL: viene aggiunta subito dopo con ALTER TABLE e DEFAULT alla data corrente.
*/

CREATE TABLE Studenti
(
    StudenteId INT IDENTITY(1,1) NOT NULL,
    CONSTRAINT PK_Studente PRIMARY KEY (StudenteId),

    Nome NVARCHAR(50) NOT NULL,

    Cognome NVARCHAR(50) NOT NULL,

    [Data di Nascita] DATE NOT NULL,

    Sesso CHAR(1),
    CONSTRAINT CK_Sesso_Studente CHECK (Sesso IN ('M', 'F')),

    [Codice Fiscale] NVARCHAR(16) NOT NULL,
    CONSTRAINT CK_lunghezza_CF_Studente CHECK (LEN([Codice Fiscale]) = 16),
    CONSTRAINT UQ_CF_Studente UNIQUE ([Codice Fiscale]),

    Email NVARCHAR(150),

    Cellulare NVARCHAR(150),

    Indirizzo NVARCHAR(150),

    Citta NVARCHAR(100),

    ClasseId INT NOT NULL,

    CONSTRAINT FK_Studente_Classe FOREIGN KEY (ClasseId)
        REFERENCES Classi(ClasseId),

    /*
ATTENZIONE — questa è la virgola dopo l'ultima colonna della CREATE TABLE Studenti. T-SQL non ammette la virgola finale prima della parentesi di chiusura.
*/

Attivo BIT NOT NULL CONSTRAINT DF_Studente_Attivo DEFAULT (1),

);
GO

/*
Questo indice filtrato rende uniche le email valorizzate. Il filtro Email IS NOT NULL permette invece che più studenti non abbiano un indirizzo email.
*/

CREATE UNIQUE INDEX UQ_Studente_Email
ON Studenti(Email)
WHERE Email IS NOT NULL;
GO

/*
ALTER TABLE ... ADD aggiunge una colonna a una tabella esistente. NOT NULL richiede un valore per ogni studente; il DEFAULT fornisce la data corrente quando l'INSERT non specifica la colonna.
*/

ALTER TABLE Studenti
ADD [Data Registrazione] DATE NOT NULL
    CONSTRAINT DF_Studente_DataRegistrazione DEFAULT (CONVERT(DATE, GETDATE()));

GO

/*
(vi) TABELLA Corsi

SCOPO:
Definire il catalogo dei corsi disponibili nella scuola.

COSA MEMORIZZA:
Una riga per corso, con informazioni descrittive, categoria, durata, crediti, costo e stato.

CONTIENE I SEGUENTI CAMPI:
- CorsoId INT NOT NULL IDENTITY: identificativo progressivo e chiave primaria.
- [Nome Corso] NVARCHAR(150) NOT NULL: nome univoco del corso.
- Descrizione NVARCHAR(500) NULL: descrizione facoltativa.
- Categoria NVARCHAR(100) NULL: area tematica facoltativa.
- [Durata Ore] INT NOT NULL: durata; il CHECK richiede un valore maggiore di zero.
- Crediti INT NULL: facoltativi; se presenti devono essere maggiori o uguali a zero.
- Costo DECIMAL(10,2) NOT NULL: costo non negativo, con DEFAULT pari a zero.
- Attivo BIT NOT NULL: stato del corso, con DEFAULT pari a 1.
*/

CREATE TABLE Corsi
(
    CorsoId INT IDENTITY(1,1) NOT NULL,
    CONSTRAINT PK_Corsi PRIMARY KEY (CorsoId),

    [Nome Corso] NVARCHAR(150) NOT NULL,
    CONSTRAINT UQ_Corsi_Nome UNIQUE ([Nome Corso]),

    Descrizione NVARCHAR(500) NULL,

    Categoria NVARCHAR(100) NULL,

    [Durata Ore] INT NOT NULL,
    CONSTRAINT CK_Corsi_DurataOre CHECK ([Durata Ore] > 0),

    Crediti INT NULL,
    CONSTRAINT CK_Corsi_Crediti CHECK (Crediti IS NULL OR Crediti >= 0),

    Costo DECIMAL(10,2) NOT NULL
        CONSTRAINT DF_Corso_Costo DEFAULT (0),
        CONSTRAINT CK_Corsi_Costo CHECK (Costo >= 0),

    /*
ATTENZIONE — questa è la virgola dopo l'ultimo campo della CREATE TABLE Corsi. T-SQL non ammette la virgola finale prima della parentesi di chiusura.
*/

Attivo BIT NOT NULL
        CONSTRAINT DF_Corso_Attivo DEFAULT (1),

);
GO

/*
(vii) TABELLA Iscrizioni

SCOPO:
Registrare la partecipazione di uno studente a un corso in uno specifico anno scolastico.

COSA MEMORIZZA:
Una riga per ogni combinazione studente-corso-anno, con data e stato dell'iscrizione. Voti e Pagamenti fanno riferimento a questa riga.

CONTIENE I SEGUENTI CAMPI:
- IscrizioneId INT NOT NULL IDENTITY: identificativo progressivo e chiave primaria.
- StudenteId INT NOT NULL: chiave esterna verso Studenti.
- CorsoId INT NOT NULL: chiave esterna verso Corsi.
- AnnoScolasticoId INT NOT NULL: chiave esterna verso [Anni Scolastici].
- [Data Iscrizione] DATE NOT NULL: data d'iscrizione, con DEFAULT alla data corrente se non fornita.
- Stato NVARCHAR(30) NOT NULL: DEFAULT Attiva; il CHECK ammette Attiva, Sospesa, Annullata o Completata.

Il vincolo UNIQUE impedisce la doppia iscrizione dello stesso studente allo stesso corso nello stesso anno.
*/

CREATE TABLE Iscrizioni
(
    IscrizioneId INT IDENTITY(1,1) NOT NULL,
    CONSTRAINT PK_Iscrizione PRIMARY KEY (IscrizioneId),

    StudenteId INT NOT NULL,
    CONSTRAINT FK_Iscrizione_Studente FOREIGN KEY (StudenteId)
        REFERENCES Studenti(StudenteId),

    CorsoId INT NOT NULL,
    CONSTRAINT FK_Iscrizione_Corso FOREIGN KEY (CorsoId)
        REFERENCES Corsi(CorsoId),

    AnnoScolasticoId INT NOT NULL,
    CONSTRAINT FK_Iscrizione_AnnoScolastico FOREIGN KEY (AnnoScolasticoId)
        REFERENCES [Anni Scolastici](AnnoScolasticoId),

    [Data Iscrizione] DATE NOT NULL
        CONSTRAINT DF_Iscrizione_DataIscrizione DEFAULT (CONVERT(DATE, GETDATE())),

    Stato NVARCHAR(30) NOT NULL
        CONSTRAINT DF_Iscrizioni_Stato DEFAULT ('Attiva'),

        CONSTRAINT CK_Iscrizioni_Stato CHECK (Stato IN ('Attiva', 'Sospesa', 'Annullata', 'Completata')),

    /*
ATTENZIONE — questa è la virgola dopo l'ultimo vincolo della CREATE TABLE Iscrizioni. T-SQL non ammette la virgola finale prima della parentesi di chiusura.
*/

CONSTRAINT UQ_Iscrizioni UNIQUE (StudenteId, CorsoId, AnnoScolasticoId),
);

GO

/*
Dopo aver creato Iscrizioni, questi comandi rinominano alcuni vincoli per mantenere una convenzione coerente al singolare. I valori e il comportamento dei vincoli non cambiano.
*/

EXEC sp_rename 'dbo.Iscrizioni_Stato', 'DF_Iscrizione_Stato', 'OBJECT';
EXEC sp_rename 'dbo.CK_Iscrizioni_Stato', 'CK_Iscrizione_Stato', 'OBJECT';
EXEC sp_rename 'dbo.UQ_Iscrizioni', 'UQ_Iscrizione', 'OBJECT';

GO

/*
(viii) TABELLA DocentiCorsi

SCOPO:
Collegare i docenti ai corsi che possono insegnare.

COSA MEMORIZZA:
Una riga per ogni abbinamento docente-corso, con data di assegnazione e ruolo. È la tabella ponte della relazione molti-a-molti tra Docenti e Corsi.

CONTIENE I SEGUENTI CAMPI:
- DocenteCorsoId INT NOT NULL IDENTITY: identificativo progressivo e chiave primaria.
- DocenteId INT NOT NULL: chiave esterna verso Docenti.
- CorsoId INT NOT NULL: chiave esterna verso Corsi.
- [Data Assegnazione] DATE NOT NULL: data dell'assegnazione, con DEFAULT alla data corrente.
- Ruolo NVARCHAR(50) NOT NULL: il CHECK ammette Responsabile, Docente o Collaboratore.

Il vincolo UNIQUE su DocenteId e CorsoId impedisce di ripetere la stessa coppia.
*/

CREATE TABLE DocentiCorsi
(
    DocenteCorsoId INT IDENTITY(1,1) NOT NULL,
    CONSTRAINT PK_DocenteCorso PRIMARY KEY (DocenteCorsoId),

    DocenteId INT NOT NULL,
    CONSTRAINT FK_DocenteCorso_Docente FOREIGN KEY (DocenteId)
        REFERENCES Docenti(DocenteId),

    CorsoId INT NOT NULL,
    CONSTRAINT FK_DocenteCorso_Corso FOREIGN KEY (CorsoId)
        REFERENCES Corsi(CorsoId),

    CONSTRAINT UQ_DocenteCorso UNIQUE (DocenteId, CorsoId),

    [Data Assegnazione] DATE NOT NULL
        CONSTRAINT DF_DocenteCorso_DataAssegnazione DEFAULT (CONVERT(DATE, GETDATE())),

    Ruolo NVARCHAR(50) NOT NULL
        CONSTRAINT CK_DocenteCorso_Ruolo CHECK (Ruolo IN ('Responsabile', 'Docente', 'Collaboratore'))
);

GO

/*
(ix) TABELLA Lezioni

SCOPO:
Pianificare gli incontri dei corsi, assegnando a ciascuno un docente e un'aula.

COSA MEMORIZZA:
Una riga per lezione, con titolo, data e orari. La definizione qui sotto è iniziale: 02_ModificheSchema.sql sostituisce CorsoId e DocenteId con DocenteCorsoId, così la lezione punta a un abbinamento docente-corso esistente.

CONTIENE I SEGUENTI CAMPI:
- LezioneId INT NOT NULL IDENTITY: identificativo progressivo e chiave primaria.
- CorsoId INT NOT NULL: chiave esterna iniziale verso Corsi; rimossa nello script 02.
- DocenteId INT NOT NULL: chiave esterna iniziale verso Docenti; rimossa nello script 02.
- AulaId INT NOT NULL: chiave esterna verso Aule.
- Titolo NVARCHAR(150) NOT NULL: titolo dell'incontro.
- Descrizione NVARCHAR(500) NULL: descrizione facoltativa.
- [Data Lezione] DATE NOT NULL: data dell'incontro.
- [Ora Inizio] TIME NOT NULL e [Ora Fine] TIME NOT NULL: orari; il CHECK impone che la fine sia successiva all'inizio.
- Durata: colonna calcolata in minuti da DATEDIFF; PERSISTED salva il risultato calcolato.

Lo script 02 aggiunge DocenteCorsoId e aggiorna i vincoli e le colonne della tabella.
*/

CREATE TABLE Lezioni
(
    LezioneId INT IDENTITY(1,1) NOT NULL,
    CONSTRAINT PK_Lezione PRIMARY KEY (LezioneId),

    CorsoId INT NOT NULL,
    CONSTRAINT FK_Lezione_Corso FOREIGN KEY (CorsoId)
        REFERENCES Corsi(CorsoId),

    DocenteId INT NOT NULL,
    CONSTRAINT FK_Lezione_Docente FOREIGN KEY (DocenteId)
        REFERENCES Docenti(DocenteId),

    AulaId INT NOT NULL,
    CONSTRAINT FK_Lezione_Aula FOREIGN KEY (AulaId)
        REFERENCES Aule(AulaId),

    Titolo NVARCHAR(150) NOT NULL,

    Descrizione NVARCHAR(500) NULL,

    [Data Lezione] DATE NOT NULL,

    [Ora Inizio] TIME NOT NULL,

    [Ora Fine] TIME NOT NULL,
        CONSTRAINT CK_Lezione_OraFine CHECK ([Ora Fine] > [Ora Inizio]),

    CONSTRAINT UQ_Lezione UNIQUE (CorsoId, DocenteId, AulaId, [Data Lezione], [Ora Inizio], [Ora Fine]),

    /*
DATEDIFF(MINUTE, inizio, fine) calcola la differenza in minuti. Essendo una colonna calcolata, Durata non va fornita negli INSERT; PERSISTED salva il risultato calcolato.
*/

Durata AS DATEDIFF(MINUTE, [Ora Inizio], [Ora Fine]) PERSISTED

);

GO

/*
(x) TABELLA Voti

SCOPO:
Conservare le valutazioni assegnate durante i corsi.

COSA MEMORIZZA:
Una riga per valutazione, collegata a un'iscrizione; da IscrizioneId si risale a studente, corso e anno scolastico.

CONTIENE I SEGUENTI CAMPI:
- VotoId INT NOT NULL IDENTITY: identificativo progressivo e chiave primaria.
- IscrizioneId INT NOT NULL: chiave esterna verso Iscrizioni.
- Voto DECIMAL(4,2) NOT NULL: valutazione tra 0 e 10.
- [Data Voto] DATE NOT NULL: data della valutazione, con DEFAULT alla data corrente.
- Descrizione NVARCHAR(500) NULL: nota facoltativa.
- Tipo NVARCHAR(50) NOT NULL: il CHECK ammette Scritto, Orale, Pratico, Progetto o Altro.
- Superato: colonna calcolata e persistita; vale 1 se Voto >= 6, altrimenti 0.
*/

CREATE TABLE Voti
(
    VotoId INT IDENTITY(1,1) NOT NULL,
    CONSTRAINT PK_Voto PRIMARY KEY (VotoId),

    IscrizioneId INT NOT NULL,
    CONSTRAINT FK_Voto_Iscrizione FOREIGN KEY (IscrizioneId)
        REFERENCES Iscrizioni(IscrizioneId),

    Voto DECIMAL(4,2) NOT NULL
        CONSTRAINT CK_Voto CHECK (Voto >= 0 AND Voto <= 10),

    [Data Voto] DATE NOT NULL
        CONSTRAINT DF_Voti_Data
        DEFAULT (CONVERT(DATE, GETDATE())),

    Descrizione NVARCHAR(500) NULL,

    Tipo NVARCHAR(50) NOT NULL
        CONSTRAINT CK_Tipologia_Voto CHECK (Tipo IN ('Scritto', 'Orale', 'Pratico', 'Progetto', 'Altro')),

    /*
CASE restituisce 1 quando la condizione è vera e 0 negli altri casi. Superato deriva da Voto, quindi non viene valorizzata manualmente negli INSERT.
*/

Superato AS (CASE WHEN Voto >= 6 THEN 1 ELSE 0 END) PERSISTED

);

GO

/*
(xi) TABELLA Presenze

SCOPO:
Tenere traccia della partecipazione degli studenti alle lezioni.

COSA MEMORIZZA:
Una riga per coppia studente-lezione, con esito della presenza, ora di registrazione ed eventuale nota.

CONTIENE I SEGUENTI CAMPI:
- PresenzaId INT NOT NULL IDENTITY: identificativo progressivo e chiave primaria.
- StudenteId INT NOT NULL: chiave esterna verso Studenti.
- LezioneId INT NOT NULL: chiave esterna verso Lezioni.
- Stato NVARCHAR(30) NOT NULL: il CHECK ammette Presente, Assente, Ritardo o Giustificato.
- [Ora Registrazione] DATETIME2(0) NOT NULL: data e ora, con DEFAULT SYSDATETIME() se non fornita.
- Note NVARCHAR(250) NULL: annotazione facoltativa.

Il vincolo UNIQUE su StudenteId e LezioneId impedisce più registrazioni della stessa presenza.
*/

CREATE TABLE Presenze
(
    PresenzaId INT IDENTITY(1,1) NOT NULL,
    CONSTRAINT PK_Presenza PRIMARY KEY (PresenzaId),

    StudenteId INT NOT NULL,
    CONSTRAINT FK_Presenza_Studente FOREIGN KEY (StudenteId)
        REFERENCES Studenti(StudenteId),

    LezioneId INT NOT NULL,
    CONSTRAINT FK_Presenza_Lezione FOREIGN KEY (LezioneId)
        REFERENCES Lezioni(LezioneId),

    Stato NVARCHAR(30) NOT NULL,
    CONSTRAINT CK_Presenza_Stato
        CHECK (Stato IN ('Presente', 'Assente', 'Ritardo', 'Giustificato')),

    [Ora Registrazione] DATETIME2(0) NOT NULL
        CONSTRAINT DF_Presenza_Data DEFAULT (SYSDATETIME()),

    Note NVARCHAR(250),

    CONSTRAINT UQ_Presenze UNIQUE (StudenteId, LezioneId)

);

GO

/*
(xii) TABELLA Pagamenti

SCOPO:
Registrare i pagamenti relativi alle iscrizioni ai corsi.

COSA MEMORIZZA:
Una riga per pagamento, collegata a una specifica iscrizione, con data, importo, metodo, stato ed eventuali note.

CONTIENE I SEGUENTI CAMPI:
- PagamentoId INT NOT NULL IDENTITY: identificativo progressivo e chiave primaria.
- IscrizioneId INT NOT NULL: chiave esterna verso Iscrizioni.
- [Data Pagamento] DATE NOT NULL: data del pagamento, con DEFAULT alla data corrente.
- Importo DECIMAL(10,2) NOT NULL: importo; il CHECK iniziale richiede un valore >= 0.
- MetodoPagamento NVARCHAR(50) NOT NULL: il CHECK ammette Contanti, Carta di Credito, Bonifico, PayPal o Altro.
- Stato NVARCHAR(30) NOT NULL: DEFAULT In Attesa; il CHECK ammette In Attesa, Completato, Fallito o Rimborsato.
- Note NVARCHAR(250) NULL: annotazione facoltativa.

Lo script 02 modifica il CHECK di Importo: nel modello finale il pagamento deve essere strettamente maggiore di zero.
*/

CREATE TABLE Pagamenti
(
    PagamentoId INT IDENTITY(1,1) NOT NULL,
    CONSTRAINT PK_Pagamento PRIMARY KEY (PagamentoId),

    IscrizioneId INT NOT NULL,
    CONSTRAINT FK_Pagamento_Iscrizione FOREIGN KEY (IscrizioneId)
        REFERENCES Iscrizioni(IscrizioneId),

    [Data Pagamento] DATE NOT NULL
        CONSTRAINT DF_Pagamento_Data DEFAULT (CONVERT(DATE, GETDATE())),

    Importo DECIMAL(10,2) NOT NULL
        CONSTRAINT CK_Pagamento_Importo CHECK (Importo >= 0),

    MetodoPagamento NVARCHAR(50) NOT NULL
        CONSTRAINT CK_Pagamento_Metodo CHECK (MetodoPagamento IN ('Contanti', 'Carta di Credito', 'Bonifico', 'PayPal', 'Altro')),

    Stato NVARCHAR(30) NOT NULL
        CONSTRAINT DF_Pagamento_Stato DEFAULT ('In Attesa'),
        CONSTRAINT CK_Pagamento_Stato CHECK (Stato IN ('In Attesa', 'Completato', 'Fallito', 'Rimborsato')),

    Note NVARCHAR(250) NULL

);

GO

