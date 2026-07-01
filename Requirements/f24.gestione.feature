Feature: Gestione dei Modelli F24 Semplificato (CRUD)

  @functional @c4-container @gestione
  Scenario: Salvataggio di un nuovo modello F24 compilato
    Given l'utente ha compilato correttamente tutti i campi obbligatori del modello F24
    When l'utente clicca sul pulsante "Salva"
    Then il sistema persiste il modello F24 nel database
    And mostra un messaggio di conferma del salvataggio avvenuto con successo
    And reindirizza l'utente alla lista dei modelli F24

  @functional @c4-container @gestione
  Scenario: Visualizzazione della lista dei modelli F24 salvati
    Given l'utente si trova nella sezione "I miei F24"
    When la pagina viene caricata
    Then il sistema mostra l'elenco dei modelli F24 salvati dall'utente corrente
    And per ogni modello vengono mostrati: codice fiscale contribuente, data di creazione, saldo totale e stato

  @functional @c4-container @gestione
  Scenario: Visualizzazione del dettaglio di un modello F24
    Given l'utente si trova nella lista dei modelli F24
    And almeno un modello F24 è presente nella lista
    When l'utente seleziona un modello dall'elenco
    Then il sistema mostra il dettaglio completo del modello F24 selezionato
    And tutte le sezioni (Contribuente, Motivo del Pagamento, Saldo Finale) sono visibili in sola lettura

  @functional @c4-container @gestione
  Scenario: Modifica di un modello F24 esistente
    Given l'utente visualizza il dettaglio di un modello F24 salvato
    When l'utente clicca su "Modifica"
    Then il sistema apre il form in modalità di modifica con i dati precompilati
    And l'utente può aggiornare i campi desiderati e salvare le modifiche
    And il sistema persiste la versione aggiornata del modello

  @functional @c4-component @gestione
  Scenario: Salvataggio delle modifiche a un modello F24 esistente
    Given l'utente ha aperto in modifica un modello F24 esistente
    And ha modificato uno o più campi
    When l'utente clicca su "Salva modifiche"
    Then il sistema aggiorna il record nel database con i nuovi valori
    And mostra un messaggio di conferma dell'aggiornamento avvenuto

  @functional @c4-container @gestione
  Scenario: Eliminazione di un modello F24
    Given l'utente si trova nella lista dei modelli F24
    And almeno un modello F24 è presente nella lista
    When l'utente seleziona l'opzione "Elimina" su un modello
    And conferma l'eliminazione nella finestra di dialogo
    Then il sistema elimina definitivamente il modello dal database
    And aggiorna la lista rimuovendo il modello eliminato

  @functional @c4-container @gestione
  Scenario: Annullamento dell'eliminazione di un modello F24
    Given l'utente ha cliccato "Elimina" su un modello F24
    When il sistema mostra la finestra di conferma eliminazione
    And l'utente clicca "Annulla"
    Then il sistema non elimina il modello
    And la lista dei modelli rimane invariata

  @functional @c4-container @gestione
  Scenario: Lista vuota quando non esistono modelli F24 salvati
    Given l'utente autenticato non ha ancora salvato nessun modello F24
    When accede alla sezione "I miei F24"
    Then il sistema mostra un messaggio informativo che indica che non sono presenti modelli
    And propone un pulsante per creare un nuovo modello F24

  @functional @c4-component @gestione
  Scenario: Paginazione della lista dei modelli F24
    Given l'utente ha salvato più di dieci modelli F24
    When accede alla lista "I miei F24"
    Then il sistema mostra i risultati paginati
    And l'utente può navigare tra le pagine per visualizzare tutti i modelli

  @functional @c4-component @gestione
  Scenario: Ordinamento della lista dei modelli F24 per data di creazione
    Given l'utente si trova nella lista dei modelli F24 con più record
    When seleziona l'ordinamento per "Data di creazione" in ordine decrescente
    Then il sistema mostra i modelli F24 ordinati dal più recente al più vecchio

  @functional @c4-component @gestione @validazione
  Scenario: Tentativo di salvataggio di un modello F24 con dati non validi
    Given l'utente ha modificato un modello F24 inserendo un codice fiscale non valido
    When tenta di salvare le modifiche
    Then il sistema non persiste il dato
    And mostra i messaggi di errore di validazione sui campi non validi

  @functional @c4-container @gestione
  Scenario: Creazione di un nuovo modello F24 dalla lista
    Given l'utente si trova nella lista "I miei F24"
    When clicca sul pulsante "Nuovo F24"
    Then il sistema apre il form di acquisizione F24 con tutti i campi vuoti

  @functional @c4-component @gestione
  Scenario: Un contribuente può avere più modelli F24 associati nel sistema
    Given il contribuente con codice fiscale "RSSMRA80A01H501U" ha già un modello F24 salvato nel sistema
    When il contribuente salva un secondo modello F24 con dati diversi
    Then il sistema persiste il nuovo modello come record distinto
    And entrambi i modelli risultano associati allo stesso codice fiscale del contribuente
    And la lista dei modelli F24 mostra entrambi i record

  @functional @c4-container @gestione
  Scenario: Richiesta all'API listF24 con paginazione tramite skip e take
    Given il sistema contiene almeno venti modelli F24
    When viene inviata una richiesta GET all'endpoint listF24 con parametri skip=10 e take=5
    Then il sistema restituisce esattamente cinque modelli F24
    And i modelli restituiti corrispondono ai record a partire dall'undicesima posizione

  @functional @c4-container @gestione
  Scenario Outline: Richiesta all'API listF24 con ordinamento tramite orderBy
    Given il sistema contiene modelli F24 con valori diversi per il campo "<campo>"
    When viene inviata una richiesta GET all'endpoint listF24 con parametro orderBy="<campo>" e direzione "<direzione>"
    Then il sistema restituisce i modelli F24 ordinati per "<campo>" in ordine "<direzione>"
    Examples:
    | campo         | direzione  |
    | dataCreazione | ascending  |
    | dataCreazione | descending |
    | saldoTotale   | ascending  |
    | saldoTotale   | descending |

  @functional @c4-container @gestione @validazione
  Scenario: Validazione di un modello F24 tramite endpoint validateF24 con dati validi
    Given un modello F24 con tutti i campi obbligatori correttamente compilati
    When viene inviata una richiesta POST all'endpoint validateF24 con i dati del modello
    Then il sistema restituisce una risposta HTTP 200
    And la risposta indica che il modello è valido senza errori

  @functional @c4-container @gestione @validazione
  Scenario: Risposta dell'endpoint validateF24 con dati non validi
    Given un modello F24 con un codice fiscale del contribuente non valido
    When viene inviata una richiesta POST all'endpoint validateF24 con i dati del modello
    Then il sistema restituisce una risposta con l'elenco strutturato degli errori di validazione
    And per ogni campo non valido viene indicato il nome del campo e il motivo dell'errore
    And nessun dato viene persistito nel database

  @functional @c4-container @gestione
  Scenario: Recupero di un modello F24 tramite endpoint getF24ById con ID esistente
    Given nel sistema esiste un modello F24 con ID "f24-001"
    When viene inviata una richiesta GET all'endpoint getF24ById con ID "f24-001"
    Then il sistema restituisce una risposta HTTP 200
    And il corpo della risposta contiene il modello F24 completo con tutte le sezioni: Contribuente, Motivo del Pagamento e Saldo Finale

  @functional @c4-container @gestione
  Scenario: Recupero di un modello F24 tramite endpoint getF24ById con ID inesistente
    Given nel sistema non esiste nessun modello F24 con ID "f24-999"
    When viene inviata una richiesta GET all'endpoint getF24ById con ID "f24-999"
    Then il sistema restituisce una risposta HTTP 404
    And il corpo della risposta contiene un messaggio che indica che la risorsa non è stata trovata

  @functional @c4-container @gestione
  Scenario: Creazione di un nuovo modello F24 tramite endpoint createF24 con dati validi
    Given un payload JSON valido con tutti i campi obbligatori del modello F24 compilati correttamente
    When viene inviata una richiesta POST all'endpoint createF24 con il payload
    Then il sistema persiste il nuovo modello F24 nel database
    And restituisce una risposta HTTP 201
    And il corpo della risposta contiene il modello F24 appena creato con il suo ID univoco assegnato

  @functional @c4-container @gestione
  Scenario: Creazione di un modello F24 tramite endpoint createF24 con dati non validi
    Given un payload JSON con un codice fiscale del contribuente non valido
    When viene inviata una richiesta POST all'endpoint createF24 con il payload
    Then il sistema restituisce una risposta HTTP 400
    And il corpo della risposta contiene l'elenco strutturato degli errori di validazione
    And nessun modello F24 viene persistito nel database

  @functional @c4-container @gestione
  Scenario: Aggiornamento di un modello F24 tramite endpoint updateF24 con ID esistente
    Given nel sistema esiste un modello F24 con ID "f24-001"
    And un payload JSON valido con i campi aggiornati del modello F24
    When viene inviata una richiesta PUT all'endpoint updateF24 con ID "f24-001" e il payload
    Then il sistema aggiorna il modello F24 nel database con i nuovi valori
    And restituisce una risposta HTTP 200
    And il corpo della risposta contiene il modello F24 aggiornato

  @functional @c4-container @gestione
  Scenario: Aggiornamento di un modello F24 tramite endpoint updateF24 con ID inesistente
    Given nel sistema non esiste nessun modello F24 con ID "f24-999"
    When viene inviata una richiesta PUT all'endpoint updateF24 con ID "f24-999" e un payload valido
    Then il sistema restituisce una risposta HTTP 404
    And il corpo della risposta contiene un messaggio che indica che la risorsa non è stata trovata

  @functional @c4-container @gestione
  Scenario: Eliminazione di un modello F24 tramite endpoint deleteF24 con ID esistente
    Given nel sistema esiste un modello F24 con ID "f24-001"
    When viene inviata una richiesta DELETE all'endpoint deleteF24 con ID "f24-001"
    Then il sistema elimina definitivamente il modello F24 dal database
    And restituisce una risposta HTTP 204 senza corpo

  @functional @c4-container @gestione
  Scenario: Eliminazione di un modello F24 tramite endpoint deleteF24 con ID inesistente
    Given nel sistema non esiste nessun modello F24 con ID "f24-999"
    When viene inviata una richiesta DELETE all'endpoint deleteF24 con ID "f24-999"
    Then il sistema restituisce una risposta HTTP 404
    And il corpo della risposta contiene un messaggio che indica che la risorsa non è stata trovata
