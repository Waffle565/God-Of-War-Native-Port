# Foglio per chi sta allo stand (fiera 14 gennaio 2027)

Una pagina per chi gestisce lo stand: GoW 1 e GoW II sulla Switch nel dock, collegata a una TV, un solo Pro
Controller per i visitatori. Prima di tutto la stabilità. **Da provare** = non ancora provato sulla console. Finora
ogni prova è stata fatta in modalità portatile: **tutto ciò che riguarda il dock è da provare** (fonte e dettagli in
[fair-readiness.md](fair-readiness.md); piano della prova con la TV in [tv-session-plan.md](tv-session-plan.md)).

## Ogni mattina (e dopo ogni riavvio)
1. Console nel dock, TV accesa sull'ingresso HDMI giusto. Il Pro Controller è legato al tavolo e collegato col cavo
   USB-C (che porti dati) alla porta USB del dock.
2. **Joy-Con attaccati alla console** (così restano carichi e non si perdono), con console e dock fuori dalla portata
   dei visitatori. *Da provare*: che il Pro comandi Kratos con i Joy-Con attaccati lo conferma il punto (a) della
   sessione con la TV.
3. Impostazioni di sistema > Controller e sensori > "Comunicazione via cavo del Pro Controller" = Sì. Impostazioni >
   Modalità riposo > riposo automatico "durante la riproduzione su TV" = Mai (*da provare*: il nome del menu su
   questo firmware).
4. Se la console è spenta: tenere premuto POWER finché parte. Si avvia da sola fino alla schermata HOME (~2 min).
   Durante l'avvio non premere nulla.
5. **Pro come giocatore 1:** HOME > Controller > Cambia impugnatura/ordine, premere L + R sul Pro. Si accende il
   primo LED (giocatore 1); premere A per finire. Sullo schermo deve esserci solo il Pro (*da provare*: Pro col cavo nel dock come giocatore 1).

## Avviare un gioco
- Dalla schermata HOME, col Pro: scegliere l'icona del gioco e premere A **senza tenere premuto nessun altro tasto**
  (soprattutto R). Poi scegliere il profilo **"Fiera"** (*da preparare, aspetta la decisione dell'utente*: il
  profilo e i suoi salvataggi non esistono ancora). Il menu del titolo arriva dopo ~10 s (misurato per GoW II).
- **Se compare il "Homebrew menu"** (una lista di programmi, non il gioco): **non premere A** (avvierebbe uno di quei
  programmi). Premere HOME, sull'icona del gioco premere X > Chiudi, poi riavviarlo senza tenere premuto nulla.
- Nel menu del titolo di GoW 1 si vede una voce per volta: con la croce su / giù si passa da "Carica" a "Nuova
  partita"; A conferma. Nei menu di GoW II il cursore si muove con lo stick sinistro.

## Riaprire i giochi (pulizia della memoria)
- **GoW 1: chiudere e riaprire a ogni pausa, al più tardi ogni 2 ore. GoW II: ogni 3-4 ore, meglio a ogni pausa.**
  Libera la memoria delle immagini che cresce piano a ogni caricamento e fa raffreddare un attimo la console.
- Come: HOME > sull'icona del gioco X > Chiudi > A sull'icona > profilo "Fiera" > menu del titolo > "Nuova partita"
  (o "Carica"). Circa 1-1,5 minuti (stima: il giro completo non è mai stato cronometrato).

## Se succede qualcosa
| situazione | cosa fare |
|---|---|
| un visitatore è finito in un menu | Menu di pausa (si apre col tasto −): scegliere la prima voce (continua) e premere A. In altri menu B torna indietro (*da provare* in tutti i menu). Se non si capisce dove si è: chiudere e riaprire il gioco. |
| ha scelto "Abbandona partita" (GoW 1) | La conferma si apre su **No**: A = No, si torna dov'era. Se ha confermato Sì: si torna al menu del titolo, scegliere di nuovo "Nuova partita" o "Carica". Sulla schermata di morte di GoW 1 A ricomincia dall'ultimo checkpoint; lo stick può portare il cursore su "Abbandona partita" (la conferma si apre di nuovo su No). In GoW II anche la conferma dell'uscita si apre su No. |
| ha premuto HOME | Il gioco resta sospeso. Premere A sull'icona del gioco per tornarci (*da provare*: ripresa dopo HOME). Se il gioco non risponde bene: chiuderlo e riaprirlo. Meglio coprire HOME e il tasto Cattura del Pro con un tappo rigido fissato col nastro. |
| il controller non risponde / si è scollegato | **Il gioco non va in pausa**: Kratos sta fermo e i nemici continuano ad attaccare. Rimettere il cavo, premere un tasto del Pro. Se non basta: HOME > Controller > Cambia impugnatura/ordine (punto 5 sopra) e tornare al gioco. Un Pro tornato come giocatore 2 viene ignorato finché non torna giocatore 1. (*da provare*: cavo staccato e riattaccato nel dock, Pro spento e riacceso.) |
| schermo nero | Controllare TV e cavo HDMI. Premere HOME: se compare la schermata HOME, chiudere e riaprire il gioco. Se non compare nulla: tenere premuto POWER 3 s > Opzioni di alimentazione > Riavvia (~2 min). Se la console non risponde affatto: POWER tenuto ~12 s la spegne, poi riaccenderla (conoscenza generale della Switch, *da provare* qui). |
| il gioco si è chiuso / schermata di errore | Fare una foto della schermata (serve a Claude), seguire le sue istruzioni o riavviare con POWER come sopra, poi riavviare il gioco. Annotare l'ora. |
| la console va in riposo da sola | Premere HOME sul Pro per svegliarla, tornare al gioco (*da provare*: ripresa dal riposo). Controllare il punto 3 della mattina. |

## Ripartire dal profilo della fiera
- I visitatori usano solo il profilo **"Fiera"** (*da preparare, aspetta la decisione dell'utente*): i suoi salvataggi sono separati da quelli
  dell'utente, che prima della fiera vengono copiati sul PC e tolti dalla scheda SD.
- Per ripartire da capo: menu del titolo > "Nuova partita". Per ripartire da un punto preparato: "Carica" e lo slot
  preparato (in GoW II il menu di caricamento si apre sul salvataggio più recente).
- Ogni sera Claude rimette i salvataggi di "Fiera" dalla copia sul PC e controlla quelli dell'utente.
- Non toccare: il tasto POWER della console, la scheda SD, le guide dei Joy-Con, le impostazioni di sistema. Console e
  dock fuori dalla portata dei visitatori.
