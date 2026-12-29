# ScuolaDbSQL

Progetto didattico in **SQL Server (T-SQL)** per progettare e documentare il database di una scuola. Il database raccoglie informazioni su anni scolastici, studenti, docenti, classi, corsi, lezioni, iscrizioni, voti, presenze e pagamenti.

Il progetto è in corso: gli script e la documentazione vengono ampliati e revisionati passo dopo passo. I dati di esempio sono generati a scopo didattico e non rappresentano un archivio scolastico reale.

## Obiettivi

- Progettare tabelle collegate con chiavi primarie e chiavi esterne.
- Usare vincoli `CHECK`, `UNIQUE` e `DEFAULT` per controllare i dati.
- Modellare relazioni uno-a-molti e molti-a-molti.
- Conservare lo storico delle assegnazioni degli studenti alle classi.
- Associare docenti e corsi e usare tale assegnazione per pianificare le lezioni.
- Generare dati di esempio con `INSERT`, `SELECT`, `JOIN`, `CASE` e tabelle temporanee.
- Consultare i metadati di SQL Server per verificare tabelle, colonne e relazioni.

## Struttura del database

Il database contiene queste tabelle:

| Tabella | Informazioni conservate |
| --- | --- |
| `[Anni Scolastici]` | Nome, date e stato degli anni scolastici. |
| `Docenti` | Anagrafica, contatti, specializzazione e stato dei docenti. |
| `Aule` | Nome, tipologia, capienza, piano e stato delle aule. |
| `Classi` | Livello della classe, anno scolastico e docente tutor. |
| `Studenti` | Anagrafica e contatti degli studenti. |
| `StudentiClassi` | Assegnazioni degli studenti alle classi, con date di ingresso e uscita. |
| `Corsi` | Nome, categoria, durata, crediti, costo e stato dei corsi. |
| `DocentiCorsi` | Associazione tra docenti e corsi, con ruolo e data di assegnazione. |
| `Lezioni` | Lezioni pianificate, con docente-corso, aula, data e orario. |
| `Iscrizioni` | Iscrizioni di studenti ai corsi nei diversi anni scolastici. |
| `Voti` | Valutazioni associate alle iscrizioni ai corsi. |
| `Presenze` | Presenze degli studenti alle lezioni, con stato e ora di registrazione. |
| `Pagamenti` | Pagamenti collegati alle iscrizioni. |

### Relazioni principali

- Un anno scolastico può contenere più classi e più iscrizioni.
- Studenti e classi sono collegati tramite `StudentiClassi`, che permette di registrare le assegnazioni nel tempo.
- Docenti e corsi sono collegati tramite `DocentiCorsi`.
- Una lezione fa riferimento a un’assegnazione docente-corso e a un’aula.
- Un’iscrizione collega uno studente, un corso e un anno scolastico; voti e pagamenti fanno riferimento all’iscrizione.
- Le presenze collegano gli studenti alle lezioni.

Il diagramma delle relazioni è disponibile in [`ERD.md`](ERD.md).

## File del progetto

| File | Contenuto |
| --- | --- |
| `01_Creazione_Database.sql` | Crea il database `ScuolaDbSQL` e lo schema iniziale. |
| `02_ModificheSchema.sql` | Applica le modifiche successive allo schema, tra cui la tabella `StudentiClassi` e gli aggiornamenti alla struttura di `Lezioni`. |
| `03_Revisioni.sql` | Contiene query di consultazione dei metadati: tabelle, colonne, vincoli e chiavi esterne. |
| `04_Popolamento_Dati.sql` | Inserisce dati di esempio nelle tabelle e usa tabelle temporanee per preparare alcuni abbinamenti. |
| `ERD.md` | Riassume i collegamenti tra le tabelle e contiene il diagramma Mermaid. |

## Requisiti

- Un’istanza di **Microsoft SQL Server**.
- Un client per eseguire script T-SQL, per esempio SQL Server Management Studio oppure Visual Studio Code con l’estensione SQL Server e una connessione configurata.
- Il progetto usa la sintassi T-SQL. Il separatore `GO` è riconosciuto dai client SQL Server citati, ma non è un’istruzione SQL standard utilizzabile indistintamente su altri database.

## Ordine previsto degli script

Per preparare il database da zero, l’ordine previsto è:

1. `01_Creazione_Database.sql` — crea il database e le tabelle iniziali.
2. `02_ModificheSchema.sql` — applica le modifiche allo schema. Va eseguito dopo la creazione e prima del popolamento.
3. `04_Popolamento_Dati.sql` — inserisce i dati di esempio.
4. `03_Revisioni.sql` — può essere eseguito per consultare la struttura e controllare i metadati.

Eseguire gli script sul database `ScuolaDbSQL`. Le tabelle temporanee con nomi che iniziano per `#` sono di appoggio: esistono solo nella connessione SQL in cui vengono create.

> **Attenzione:** gli script di creazione e popolamento sono pensati per una configurazione vuota. `01_Creazione_Database.sql` tenta di creare un database con un nome fisso; `04_Popolamento_Dati.sql` inserisce record e non è progettato per essere rilanciato senza preparare nuovamente il database. Non eseguire l’intera sequenza una seconda volta sullo stesso database popolato.

## Stato e verifiche da completare

Il progetto è ancora in fase di revisione. Prima di considerare la sequenza completamente riproducibile su una nuova installazione, va verificato l’intero flusso dall’inizio su un database vuoto. Tra i punti già individuati negli script ci sono:

- alcune definizioni `CREATE TABLE` in `01_Creazione_Database.sql` hanno una virgola finale prima della parentesi di chiusura, che T-SQL non accetta;
- `04_Popolamento_Dati.sql` contiene un `DROP TABLE #Tutor_Anno` senza una precedente creazione della stessa tabella temporanea nel file.

Queste note documentano lo stato corrente del progetto: non modificano gli script SQL. Le correzioni possono essere aggiunte successivamente e registrate in nuovi commit Git.

## Come contribuire al progetto

Il repository può essere aggiornato man mano che il progetto cresce. Per ogni modifica:

1. aggiungere o modificare i file nella cartella del progetto;
2. controllare le modifiche prima di salvarle nel repository;
3. creare un commit con un messaggio breve che descriva il cambiamento;
4. inviare il commit su GitHub con `Push` o `Sync Changes`.

Esempi di messaggi di commit:

- `Aggiunge la tabella delle presenze`
- `Documenta i vincoli delle iscrizioni`
- `Aggiunge query di controllo per i pagamenti`

