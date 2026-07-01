Feature: Sicurezza e Autenticazione dell'Applicazione F24

  @functional @c4-context @sicurezza @autenticazione
  Scenario: Accesso alla pagina di login
    Given un utente non autenticato tenta di accedere all'applicazione F24
    When il browser carica l'URL dell'applicazione
    Then il sistema reindirizza l'utente alla pagina di login
    And non viene mostrato nessun dato sensibile prima dell'autenticazione

  @functional @c4-container @sicurezza @autenticazione
  Scenario: Login con credenziali valide
    Given l'utente si trova nella pagina di login
    When inserisce username e password corretti e clicca su "Accedi"
    Then il sistema autentica l'utente
    And reindirizza alla pagina principale dell'applicazione F24
    And viene creata una sessione utente sicura

  @functional @c4-container @sicurezza @autenticazione
  Scenario: Login con credenziali non valide
    Given l'utente si trova nella pagina di login
    When inserisce credenziali errate e clicca su "Accedi"
    Then il sistema rifiuta l'accesso
    And mostra un messaggio di errore generico che non rivela se l'username o la password siano errati
    And non viene creata nessuna sessione

  @functional @c4-container @sicurezza @autenticazione
  Scenario: Blocco dell'account dopo tentativi di login ripetuti falliti
    Given un utente ha effettuato cinque tentativi di login falliti consecutivi
    When tenta un ulteriore accesso anche con credenziali corrette
    Then il sistema blocca temporaneamente l'account
    And mostra un messaggio che informa del blocco temporaneo
    And non consente l'accesso fino allo sblocco

  @functional @c4-container @sicurezza @autenticazione
  Scenario: Logout dell'utente autenticato
    Given l'utente è autenticato e si trova nell'applicazione F24
    When clicca sul pulsante "Esci" o "Logout"
    Then il sistema invalida la sessione corrente
    And reindirizza l'utente alla pagina di login
    And il token di sessione non è più utilizzabile

  @functional @c4-container @sicurezza @autenticazione
  Scenario: Scadenza della sessione per inattività
    Given l'utente è autenticato e non compie alcuna azione per un periodo di inattività definito
    When il tempo di inattività supera la soglia configurata
    Then il sistema invalida automaticamente la sessione
    And al successivo tentativo di interazione, reindirizza l'utente alla pagina di login
    And mostra un messaggio che informa della scadenza della sessione

  @functional @c4-container @sicurezza
  Scenario: Protezione degli endpoint API da accessi non autenticati
    Given un client non autenticato tenta di chiamare un endpoint REST dell'API F24
    When viene inviata una richiesta HTTP senza token di autenticazione valido
    Then il sistema restituisce un codice HTTP 401 Unauthorized
    And non restituisce nessun dato sensibile nella risposta

  @functional @c4-container @sicurezza
  Scenario: Un utente non può accedere ai modelli F24 di un altro utente
    Given l'utente A è autenticato e ha salvato dei modelli F24
    When l'utente B autenticato tenta di accedere all'ID di un modello F24 appartenente all'utente A
    Then il sistema restituisce un codice HTTP 403 Forbidden
    And non espone nessun dato del modello F24 dell'utente A

  @functional @c4-component @sicurezza @validazione
  Scenario: Protezione contro l'iniezione di dati nei campi del form F24
    Given l'utente è autenticato e sta compilando il form F24
    When inserisce caratteri speciali o script malevoli nei campi di testo
    Then il sistema sanitizza l'input ricevuto
    And salva il valore come testo semplice senza eseguire nessun codice

  @functional @c4-component @sicurezza @validazione
  Scenario: Validazione lato server dei dati del modello F24
    Given un client invia una richiesta di salvataggio F24 all'API con dati non validi
    When il backend elabora la richiesta
    Then il sistema esegue la validazione lato server indipendentemente dalla validazione client
    And rifiuta la richiesta restituendo un errore di validazione strutturato

  @functional @c4-container @sicurezza
  Scenario: Comunicazione cifrata tra client e server
    Given l'applicazione F24 è in produzione
    When il client Angular comunica con il backend .NET
    Then tutta la comunicazione avviene esclusivamente tramite HTTPS
    And il certificato TLS è valido e aggiornato

  @functional @c4-container @sicurezza
  Scenario: I token di sessione non sono esposti in modo non sicuro
    Given l'utente è autenticato nell'applicazione F24
    When il sistema gestisce i token di autenticazione
    Then i token non vengono memorizzati nel localStorage del browser
    And sono protetti con flag HttpOnly e Secure sui cookie ove applicabile

  @functional @c4-container @sicurezza @autenticazione
  Scenario: Reindirizzamento sicuro dopo il login
    Given un utente non autenticato ha tentato di accedere a una pagina protetta
    When effettua il login con successo
    Then il sistema reindirizza l'utente alla pagina originariamente richiesta
    And non reindirizza verso URL esterni o non appartenenti all'applicazione

  @functional @c4-container @sicurezza
  Scenario: Header di sicurezza HTTP presenti nelle risposte del server
    Given l'applicazione F24 è in produzione
    When il server risponde a una richiesta HTTP
    Then le risposte includono gli header di sicurezza appropriati come Content-Security-Policy, X-Frame-Options e X-Content-Type-Options
