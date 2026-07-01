Feature: Ricerca dei Modelli F24 tramite query GraphQL searchF24

  @functional @c4-container @search @graphql
  Scenario: Ricerca con filtri multipli su contribuente, stato e intervallo di date
    Given l'utente è autenticato nel sistema F24
    And nel database sono presenti più modelli F24 con stati e contribuenti diversi
    When l'utente invia la query GraphQL searchF24 con i filtri contribuenteId, stato e dateRange valorizzati
    Then la risposta GraphQL contiene il campo data.searchF24 con la lista dei modelli F24 che soddisfano tutti i filtri
    And ogni elemento della lista espone almeno: id, contribuenteId, stato, dataCreazione e saldoTotale
    And il campo errors è assente dalla risposta

  @functional @c4-container @search @graphql
  Scenario: Ricerca senza filtri con paginazione tramite skip e take
    Given l'utente è autenticato nel sistema F24
    And nel database sono presenti almeno venti modelli F24
    When l'utente invia la query GraphQL searchF24 senza filtri di selezione e con skip=0 e take=10
    Then la risposta GraphQL contiene il campo data.searchF24 con esattamente dieci modelli F24
    And i modelli restituiti sono ordinati per dataCreazione in ordine decrescente
    And il campo errors è assente dalla risposta

  @functional @c4-container @search @graphql
  Scenario: Ricerca per intervallo di importo con importoMin e importoMax
    Given l'utente è autenticato nel sistema F24
    And nel database sono presenti modelli F24 con saldo totale variabile
    When l'utente invia la query GraphQL searchF24 con i filtri importoMin=100 e importoMax=500
    Then la risposta GraphQL contiene il campo data.searchF24 con i soli modelli il cui saldoTotale è compreso tra 100 e 500
    And nessun modello con saldoTotale fuori dall'intervallo è presente nei risultati
    And il campo errors è assente dalla risposta

  @functional @c4-container @search @graphql
  Scenario Outline: Ricerca con filtro che non produce corrispondenze
    Given l'utente è autenticato nel sistema F24
    And nel database non esistono modelli F24 che soddisfano il filtro fornito
    When l'utente invia la query GraphQL searchF24 con il filtro "<filtro>" valorizzato con "<valore_inesistente>"
    Then la risposta GraphQL contiene il campo data.searchF24 come lista vuota
    And il campo errors è assente dalla risposta
    And nessun dato sensibile di altri utenti è incluso nella risposta
    Examples:
    | filtro          | valore_inesistente                   |
    | contribuenteId  | INESISTENTE99Z99Z999Z                |
    | stato           | ARCHIVIATO                           |

  @functional @c4-container @search @graphql
  Scenario: Ricerca con valore enum stato non valido restituisce errore GraphQL
    Given l'utente è autenticato nel sistema F24
    When l'utente invia la query GraphQL searchF24 con il filtro stato valorizzato con un valore non appartenente all'enum F24Stato
    Then la risposta GraphQL contiene il campo errors con tipo GRAPHQL_VALIDATION_FAILED
    And il campo data è assente dalla risposta

  @functional @c4-container @search @graphql @sicurezza
  Scenario: Accesso non autenticato all'endpoint GraphQL searchF24 viene rifiutato
    Given un client non autenticato tenta di interrogare l'endpoint GraphQL del servizio F24
    When invia la query searchF24 senza un token di autenticazione valido
    Then la risposta GraphQL contiene il campo errors con un codice di errore UNAUTHORIZED
    And il campo data è assente o nullo nella risposta
    And nessun modello F24 è esposto nella risposta

  @functional @c4-container @search @graphql @sicurezza
  Scenario: Un utente non può recuperare tramite searchF24 i modelli F24 di un altro utente
    Given l'utente A è autenticato e ha salvato modelli F24 nel sistema
    And l'utente B è autenticato con credenziali distinte
    When l'utente B invia la query GraphQL searchF24 con il contribuenteId dell'utente A
    Then la risposta GraphQL contiene il campo data.searchF24 come lista vuota
    And nessun modello F24 dell'utente A è incluso nella risposta
    And il campo errors è assente dalla risposta
