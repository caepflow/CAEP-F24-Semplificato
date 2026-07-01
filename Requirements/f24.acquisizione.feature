Feature: Acquisizione e compilazione del Modello F24 Semplificato

  @functional @c4-container @acquisizione
  Scenario: Visualizzazione del form F24 Semplificato
    Given l'utente ha avviato la creazione di un nuovo modello F24 Semplificato
    When il form viene caricato
    Then il sistema mostra la sezione "Contribuente" con i campi Codice Fiscale, dati anagrafici e coobbligato
    And il sistema mostra la sezione "Motivo del Pagamento" con almeno una riga vuota
    And il sistema mostra il campo "Saldo Finale" calcolato automaticamente
    And il sistema mostra il campo opzionale "Identificativo Operazione"

  @functional @c4-component @acquisizione @validazione
  Scenario: Compilazione della sezione Contribuente con dati validi
    Given la sezione "Contribuente" è visibile
    When l'utente inserisce un codice fiscale valido, cognome, nome, data di nascita, sesso, comune di nascita e provincia
    Then il sistema accetta tutti i dati senza errori
    And i campi risultano compilati correttamente

  @functional @c4-component @validazione
  Scenario: Validazione del codice fiscale del contribuente con formato non valido
    Given la sezione "Contribuente" è visibile
    When l'utente inserisce un codice fiscale con formato non corretto
    Then il sistema mostra un messaggio di errore sul campo Codice Fiscale
    And impedisce il salvataggio del modello

  @functional @c4-component @validazione
  Scenario Outline: Validazione del formato del codice fiscale
    Given la sezione "Contribuente" è visibile
    When l'utente inserisce il valore "<codice_fiscale>" nel campo Codice Fiscale
    Then il sistema mostra il risultato di validazione "<esito>"
    Examples:
    | codice_fiscale       | esito  |
    | RSSMRA80A01H501U     | valido |
    | 12345678901          | valido |
    | ABC123               | errore |
    |                      | errore |
    | RSSMRA80A01H501X     | errore |

  @functional @c4-component @acquisizione
  Scenario: Compilazione facoltativa dei dati del coobbligato
    Given la sezione "Contribuente" è visibile
    When l'utente inserisce il codice fiscale del coobbligato e seleziona il codice identificativo corrispondente
    Then il sistema salva il codice fiscale e il codice identificativo del coobbligato come campi diretti del modello F24 corrente

  @functional @c4-code @acquisizione
  Scenario: I dati del coobbligato sono campi di F24Model e non un'entità separata
    Given il sistema sta persistendo un modello F24 con i campi codiceFiscaleCoobbligato e codiceIdentificativoCoobbligato valorizzati
    When il modello F24 viene salvato nel database
    Then i valori del coobbligato sono memorizzati come attributi diretti del record F24Model
    And non viene creato nessun record separato per rappresentare il coobbligato

  @functional @c4-component @acquisizione @pagamento
  Scenario: Aggiunta di una riga nella sezione Motivo del Pagamento
    Given la sezione "Motivo del Pagamento" contiene almeno una riga
    When l'utente clicca sul pulsante "Aggiungi riga"
    Then il sistema aggiunge una nuova riga vuota con i campi: Sezione, Codice Tributo, Codice Ente, flag Ravvedimento, flag Immobili Variati, flag Acconto, flag Saldo, Numero Immobili, Rateazione/Mese Riferimento, Anno di Riferimento, Detrazione, Importo a Debito, Importo a Credito

  @functional @c4-component @acquisizione @pagamento
  Scenario: Rimozione di una riga nella sezione Motivo del Pagamento
    Given la sezione "Motivo del Pagamento" contiene più di una riga
    When l'utente clicca sul pulsante "Rimuovi" di una riga specifica
    Then il sistema rimuove la riga selezionata
    And ricalcola automaticamente il saldo finale

  @functional @c4-code @pagamento
  Scenario: Calcolo automatico del saldo finale
    Given la sezione "Motivo del Pagamento" contiene righe con importi a debito e importi a credito compilati
    When l'utente modifica un importo in qualsiasi riga
    Then il sistema ricalcola automaticamente il saldo finale come somma degli importi a debito meno la somma degli importi a credito
    And aggiorna il campo "Totale Euro" nella sezione "Saldo Finale"

  @functional @c4-code @pagamento
  Scenario: Calcolo del saldo finale con saldo a credito
    Given la sezione "Motivo del Pagamento" ha importi a credito superiori agli importi a debito
    When il sistema esegue il calcolo del saldo finale
    Then il campo "Totale Euro" mostra il valore risultante dalla differenza
    And il sistema evidenzia che il saldo è a credito

  @functional @c4-component @validazione @pagamento
  Scenario: Validazione dei campi obbligatori prima del salvataggio
    Given l'utente ha parzialmente compilato il modello F24
    When l'utente tenta di salvare il modello senza aver compilato i campi obbligatori
    Then il sistema mostra i messaggi di errore sui campi mancanti
    And impedisce il salvataggio finché tutti i campi obbligatori non sono compilati

  @functional @c4-component @acquisizione
  Scenario: Inserimento dell'identificativo operazione
    Given il form F24 è in corso di compilazione
    When l'utente inserisce un valore nel campo opzionale "Identificativo Operazione"
    Then il sistema registra il valore associandolo al modello F24

  @functional @c4-component @acquisizione
  Scenario: Compilazione del form con più righe nella sezione Motivo del Pagamento
    Given la sezione "Motivo del Pagamento" è vuota
    When l'utente aggiunge tre righe e compila i dati di ciascuna con sezione, codice tributo e importi
    Then il sistema mantiene tutte le righe correttamente
    And il saldo finale riflette la somma di tutte le righe inserite

  @non-functional @c4-container @acquisizione
  Scenario: Responsività del form su dispositivi mobili
    Given l'utente accede al form F24 da un dispositivo mobile
    When il form viene visualizzato
    Then tutti i campi e le sezioni risultano accessibili e usabili su schermi di dimensioni ridotte

  @non-functional @c4-container @acquisizione
  Scenario: Accessibilità del form F24
    Given l'utente utilizza un assistente vocale o tecnologia assistiva
    When naviga tra i campi del form F24
    Then tutti i campi hanno etichette associate leggibili dallo screen reader
    And la navigazione tramite tastiera è completa e coerente
