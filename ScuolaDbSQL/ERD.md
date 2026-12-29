# ERD del database ScuolaDbSQL

Lezioni è collegata a DocentiCorsi tramite DocenteCorsoId; da questa tabella si ricavano il docente e il corso assegnati.

Nel diagramma sono riportati i collegamenti creati dalle chiavi esterne. Docenti e Corsi arrivano alle lezioni passando da DocentiCorsi.
La notazione `||--o{` indica una riga obbligatoria sul lato sinistro e zero o più righe collegate sul lato destro.

```text
Anni Scolastici
├── Classi
└── Iscrizioni

Docenti
├── Classi
└── DocentiCorsi

Corsi
├── DocentiCorsi
└── Iscrizioni

Aule
└── Lezioni

Studenti
├── StudentiClassi
├── Iscrizioni
└── Presenze

Classi
└── StudentiClassi

DocentiCorsi
└── Lezioni

Iscrizioni
├── Pagamenti
└── Voti

Lezioni
└── Presenze

```

```mermaid
erDiagram
AnniScolastici ||--o{ Classi : ""
Docenti ||--o{ Classi : ""

Studenti ||--o{ StudentiClassi : ""
Classi ||--o{ StudentiClassi : ""

Studenti ||--o{ Iscrizioni : ""
Corsi ||--o{ Iscrizioni : ""
AnniScolastici ||--o{ Iscrizioni : ""

Docenti ||--o{ DocentiCorsi : ""
Corsi ||--o{ DocentiCorsi : ""

DocentiCorsi ||--o{ Lezioni : ""
Aule ||--o{ Lezioni : ""

Iscrizioni ||--o{ Voti : ""
Studenti ||--o{ Presenze : ""
Lezioni ||--o{ Presenze : ""
Iscrizioni ||--o{ Pagamenti : ""
```