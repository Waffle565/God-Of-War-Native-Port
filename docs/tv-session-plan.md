# Sessione con la TV (circa 1,5 h, con l'utente)

Prima e unica prova dei due giochi nel dock su una TV prima della fiera del 14 gennaio 2027. Finora ogni prova
sulla console è stata in modalità portatile ([fair-readiness.md](fair-readiness.md), "Dock mode"). Il foglio per lo
stand è [fair-operator-sheet.md](fair-operator-sheet.md): ciò che questa sessione dimostra va riportato lì (togliere
i "da provare" provati) e in fair-readiness.md ("Aperto").

## Cosa c'è da leggere (e cosa no)
- **Build installate:** GoW II update_comb12 (a1b7785a, dalla sera del 2026-12-28; riserva update_comb11d b6136cfe,
  riserva più vecchia update_irxfix 61d8e6a8), GoW 1 update_dips40s + env.txt FAILGT (a9bd347c / b9e9aa2a).
  update_comb12 (come update_comb11d) non è mai stata provata docked / sulla TV.
  **Senza env.txt nessuna delle due scrive le temperature** (update_comb12 ha il misuratore, ma solo con `GOW_PWR_LOG=1`). Il loro log.txt (scaricato con sys-ftpd dopo la chiusura del
  gioco) ha: la riga `[switch] mode docked|handheld; clocks ...`, gli fps ogni 5 s (`[gow-perf] ... guest_flip_hz=`,
  riassunto da `port/g1long/g1_report.py`), la memoria delle immagini (`[gs-dk-img]`), le righe d'errore; solo GoW II
  scrive anche il controller (`[pad-sw] p1_style=... p1_active=... handheld=...`), GoW 1 nulla sul controller.
- **Temperature:** solo il pacchetto di prova di GoW II update_irxpwr2 (= irxfix + misuratore `GOW_PWR_LOG=1` + stop
  termico automatico: SoC o PCB a 48 C, batteria a 38 C), messo come exefs temporaneo e poi rimesso il default con md5
  riletto, come nelle sessioni r21-r43. Per GoW 1 non esiste un misuratore: la temperatura di GoW 1 nel dock resta
  non misurata (overlay Status Monitor: decide l'utente).
- **Schermate:** `tools/switch_bot.py shot` (pixelPeek di usb-botbase) legge l'immagine del gioco, non la TV (*da
  provare* nel dock). Immagine sulla TV, audio HDMI e nitidezza: solo gli occhi dell'utente.
- **Il pad virtuale del bot non deve esserci:** Claude manda solo `shot` / `title` e letture FTP, nessun comando di
  input. Se Cambia impugnatura/ordine mostra il Joy-Con destro bianco del bot:
  `python -I tools/switch_bot.py cmd configure controllerType 3` lo stacca (dal codice di switch_bot.py; *da provare*).
- Prima di iniziare: backup + md5 (exefs di GoW 1, env.txt, salvataggi dell'utente di entrambi i giochi), profilo
  **claude** in ogni avvio (riga `[switch] account ... 'claude'` nel log). Dopo ogni punto: `port/g1long/post_check.sh`.
- Calore: la console va a riposo da sola solo molto più in alto (dock: tskin 63 C, sensori 84 C,
  [switch-thermal-limits.md](switch-thermal-limits.md)); lo stop a 48 C è una nostra prudenza.

## (a) Il Pro Controller muove Kratos, Joy-Con attaccati alla console (10 min)
- **Utente:** mette la console nel dock con i Joy-Con attaccati (non staccarli), collega il Pro al dock col cavo,
  Comunicazione via cavo = Sì, Cambia impugnatura/ordine con L + R sul Pro. Avvia GoW II (nessun tasto tenuto), profilo
  claude, Nuova partita; appena c'è controllo, stick sinistro nelle quattro direzioni, attacco, menu di pausa. Poi lo
  stesso in GoW 1 (Nuova partita).
- **Claude legge:** schermate durante la prova; poi log di GoW II: `[switch] mode docked`, clock (atteso GPU 768),
  `[pad-sw] p1_style` del Pro, `p1_active=1`, `handheld=0`; log di GoW 1: `mode docked`, fps.
- **Successo:** in entrambi i giochi Kratos cammina col Pro in tutte e quattro le direzioni e i menu rispondono, con
  i Joy-Con attaccati. **Se Kratos non cammina:** staccare i Joy-Con non diventa la regola. Si fa **una sola
  prova** con i Joy-Con staccati per trovare la causa, poi si riattaccano. La strada preferita è la correzione nel
  gioco (leggere solo il primo controller, come fa update_irxp1 con `GOW_PAD_P1_ONLY=1`). Decide l'utente.

## (b) I primi minuti giocati dall'utente, fino al primo cambio di zona (25 min)
- **Utente:** gioca GoW II da Nuova partita come un visitatore, fino al primo cambio di zona (il primo caricamento
  di una zona nuova camminando). Se compare un punto di salvataggio, salva sul profilo claude. Se avanza tempo, i
  primi minuti di GoW 1 da Nuova partita fino al primo cambio di zona.
- **Claude legge:** schermate ogni ~30 s; dopo la chiusura il log: fps per 5 s, finestre sotto 20 fps (caricamenti),
  righe d'errore, `[gs-dk-img]`; il salvataggio scritto (copiato sul PC per le prove successive).
- **Successo:** nessun blocco, nessuna chiusura, immagine e suono corretti a detta dell'utente, il cambio di zona
  carica e si continua a giocare; fps in gioco come in portatile o meglio (GoW II stima nel dock 55-60, peggiore
  finestra ~48-52; GoW 1 inizio ~43 in portatile). È la prima camminata nella direzione dei visitatori sulla console.

## (c) Prova di calore nel dock (25 min)
- **Utente:** lascia la console nel dock com'è alla fiera (stesso spazio intorno), gioca o lascia andare un
  combattimento di GoW II per ~20 min (Ricomincia dall'ultimo checkpoint quando muore); dice se la ventola è forte.
- **Claude:** solo con l'utente presente e d'accordo, in questa sessione, mette update_irxpwr2 come exefs temporaneo
  di GoW II, env.txt con solo `GOW_PWR_LOG=1` (lo stop resta
  a 48 C), legge dal log SoC / PCB / batteria e clock ogni 5 s; alla fine rimette il default (quello di G2 docs/status.md CURRENT_DEFAULT, oggi a1b7785a; md5 riletto),
  toglie env.txt. GoW 1: nessuna lettura di temperatura possibile (solo fps).
- **Successo:** nessun blocco, clock fermi (1785 / 768 / 1600), temperatura che si stabilizza. Se lo stop a 48 C
  scatta prima dei 20 min: il dock è più caldo della modalità portatile (atteso) e la soglia per la fiera si decide
  con il manager su switch-thermal-limits.md, non durante la sessione. Il risultato vale per il codice del default
  (stesso codice + misuratore), non è una misura del default stesso.

## (d) Cavo HDMI e cavo di alimentazione staccati e riattaccati (10 min)
- **Utente:** a gioco in corso (GoW II, poi GoW 1): stacca l'HDMI dal dock 10 s e lo riattacca; poi stacca
  l'alimentazione del dock 10 s e la riattacca (la console passa allo schermo portatile e poi torna sulla TV).
- **Claude legge:** schermate prima / durante / dopo; log: GoW II `gpu clock: mode changed` e i clock che seguono la
  modalità, fps prima e dopo, righe d'errore; GoW 1 la riga `[switch] mode` e gli fps.
- **Successo:** il gioco non si blocca e non si chiude, immagine e suono tornano sulla TV, il Pro è ancora giocatore 1
  e comanda Kratos, fps come prima.

## (e) Riposo e ripresa (10 min)
- **Utente:** a gioco in corso preme POWER (breve) sulla console, aspetta 1 min, la sveglia col tasto HOME del Pro
  e torna al gioco. Una volta con GoW II, una con GoW 1. Poi lo stesso con HOME (sospensione dalla schermata HOME,
  1 min, ritorno al gioco).
- **Claude legge:** log (gli fps riprendono dopo il buco, clock riapplicati entro 2 s in GoW II, nessun errore),
  schermate dopo la ripresa.
- **Successo:** comandi, immagine, audio e fps tornano senza riavviare il gioco.

## (f) 720p contro 1080p a occhio (10 min)
- **Utente:** Impostazioni di sistema > Uscita TV > Risoluzione TV = 1080p, guarda una scena di gioco; poi 720p (la
  TV fa lo scaling), stessa scena; sceglie quella più nitida. Per cambiarla il gioco resta sospeso con HOME (vale
  anche come seconda prova di (e)).
- **Claude legge:** niente (la differenza è solo sulla TV); annota la scelta in fair-readiness.md ("1080p output").
  Facoltativo, solo se avanza tempo: `GOW_SCALER=sharp` in env.txt (poi rimesso il default con md5 riletto).
- **Successo:** una scelta dell'utente; nessuna modifica alle build per la fiera.

## Tempi
Preparazione e backup 5 min, (a) 10, (b) 25, (c) 25, (d) 10, (e) 10, (f) 10 = **95 min**. Se il tempo stringe: (b)
solo GoW II, (f) per ultima. Alla fine: default di entrambi i giochi e salvataggi dell'utente riletti
(`post_check.sh`), poi il bot si spegne per ultimo (fair-readiness.md, "Turning the test bot off").
