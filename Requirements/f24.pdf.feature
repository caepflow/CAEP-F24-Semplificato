Feature: Generazione e Stampa del PDF del Modello F24 Semplificato

  @functional @c4-container @pdf
  Scenario: Generazione del PDF da un modello F24 salvato
    Given l'utente visualizza il dettaglio di un modello F24 salvato e completo
    When clicca sul pulsante "Genera PDF"
    Then il sistema genera un file PDF compilato con tutti i dati del modello F24
    And il PDF viene reso disponibile per il download

  @functional @c4-component @pdf
  Scenario: Layout del PDF fedele al modello ufficiale F24 Semplificato
    Given un modello F24 completo è stato salvato nel sistema
    When viene generato il PDF
    Then il documento riproduce fedelmente il layout del Modello F24 Semplificato ufficiale dell'Agenzia delle Entrate
    And la sezione "Contribuente" è posizionata correttamente con tutti i campi anagrafici
    And la sezione "Motivo del Pagamento" mostra tutte le righe inserite con i rispettivi codici e importi
    And la sezione "Saldo Finale" riporta il totale calcolato

  @functional @c4-component @pdf
  Scenario: Il PDF contiene i dati della sezione Contribuente
    Given un modello F24 con sezione Contribuente compilata è salvato nel sistema
    When viene generato il PDF
    Then il PDF mostra il codice fiscale del contribuente
    And il PDF mostra cognome, nome, data di nascita, sesso, comune e provincia di nascita
    And se presenti, mostra i dati del coobbligato con il relativo codice identificativo

  @functional @c4-component @pdf @pagamento
  Scenario: Il PDF riporta correttamente tutte le righe del Motivo del Pagamento
    Given un modello F24 con più righe nella sezione "Motivo del Pagamento" è salvato
    When viene generato il PDF
    Then tutte le righe sono riportate nel documento
    And per ogni riga sono visibili: Sezione, Codice Tributo, Codice Ente, flag attivi, Anno di Riferimento, Rateazione, Detrazione, Importo a Debito, Importo a Credito

  @functional @c4-component @pdf @pagamento
  Scenario: Il PDF riporta il saldo finale calcolato
    Given un modello F24 con importi a debito e a credito è salvato
    When viene generato il PDF
    Then il campo "Totale Euro" nel PDF corrisponde alla differenza tra la somma degli importi a debito e la somma degli importi a credito

  @functional @c4-component @pdf
  Scenario: Il PDF include l'identificativo operazione se presente
    Given un modello F24 con il campo "Identificativo Operazione" compilato è salvato
    When viene generato il PDF
    Then il PDF mostra il valore dell'identificativo operazione nella posizione corretta del layout

  @functional @c4-container @pdf
  Scenario: Download del PDF generato
    Given il sistema ha generato il PDF di un modello F24
    When l'utente clicca su "Scarica PDF"
    Then il browser avvia il download del file PDF
    And il nome del file segue il formato "F24_<CodFiscale>_<DataCreazione>.pdf"

  @functional @c4-container @pdf
  Scenario: Stampa del PDF direttamente dal browser
    Given il sistema ha generato il PDF di un modello F24
    When l'utente clicca su "Stampa"
    Then il sistema apre la finestra di stampa del browser con il PDF precaricato
    And il layout di stampa è ottimizzato per il formato A4

  @functional @c4-component @pdf @validazione
  Scenario: Tentativo di generazione PDF su un modello F24 incompleto
    Given l'utente ha un modello F24 con campi obbligatori mancanti
    When tenta di generare il PDF
    Then il sistema non genera il documento
    And mostra un messaggio che indica i dati mancanti necessari per la generazione

  @non-functional @c4-container @pdf
  Scenario: Tempo di generazione del PDF entro i limiti accettabili
    Given un modello F24 con dieci righe nella sezione "Motivo del Pagamento" è salvato
    When viene richiesta la generazione del PDF
    Then il PDF viene generato e reso disponibile entro cinque secondi

  @functional @c4-component @pdf
  Scenario: Generazione PDF con righe di pagamento multiple su più pagine
    Given un modello F24 con un numero elevato di righe nella sezione "Motivo del Pagamento" è salvato
    When viene generato il PDF
    Then il documento gestisce correttamente il layout su più pagine se necessario
    And il saldo finale è riportato sull'ultima pagina

  @functional @c4-container @pdf
  Scenario: Chiamata all'endpoint generateF24Pdf tramite API REST
    Given un modello F24 con ID valido e dati completi è salvato nel sistema
    When viene inviata una richiesta POST all'endpoint generateF24Pdf con l'ID del modello F24
    Then il sistema restituisce una risposta HTTP 200
    And il content-type della risposta è "application/pdf"
    And il corpo della risposta contiene il documento PDF generato con i dati del modello F24

  @functional @c4-container @pdf @validazione
  Scenario: Risposta dell'endpoint generateF24Pdf per un modello F24 inesistente
    Given nessun modello F24 è presente nel sistema con un determinato ID
    When viene inviata una richiesta POST all'endpoint generateF24Pdf con quell'ID
    Then il sistema restituisce una risposta HTTP 404
    And il corpo della risposta non contiene dati PDF
