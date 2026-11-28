# GAS-TOOL ULTIMATE 2.0

Utility PowerShell per Windows 10 e 11, in un unico file, con interfaccia nera e verde neon.

## Download

GitHub non mostra sempre il file come vero allegato scaricabile: i collegamenti sotto possono aprire il codice nella pagina del repository.

### Metodo 1: dal browser

1. Apri il file [GAS-TOOL-ULTIMATE.ps1](https://github.com/EMEny-art/GAS-TOOL-ULTIMATE/blob/main/GAS-TOOL-ULTIMATE.ps1).
2. Clicca **Raw** e poi il pulsante di download presente in alto a destra, se disponibile.
3. In alternativa, con il codice aperto premi **Ctrl+S**.
4. Seleziona una cartella, ad esempio **Download**.
5. Nel campo **Nome file** inserisci `GAS-TOOL-ULTIMATE.ps1`.
6. Se viene chiesto il tipo di file, scegli **Tutti i file** e assicurati che il nome non termini con `.txt`.

I collegamenti potrebbero aprire direttamente il testo: in quel caso premi **Ctrl+S** e salva manualmente il file con estensione `.ps1`.

Puoi anche usare il [collegamento diretto al codice](https://raw.githubusercontent.com/EMEny-art/GAS-TOOL-ULTIMATE/main/GAS-TOOL-ULTIMATE.ps1).

### Metodo 2: con PowerShell

Apri PowerShell normalmente oppure come amministratore, incolla questi comandi e premi Invio:

```powershell
$file = "$env:USERPROFILE\Downloads\GAS-TOOL-ULTIMATE.ps1"
Invoke-WebRequest -Uri "https://raw.githubusercontent.com/EMEny-art/GAS-TOOL-ULTIMATE/main/GAS-TOOL-ULTIMATE.ps1" -OutFile $file
Unblock-File $file
Write-Host "File scaricato in: $file"
```

## Avvio

Requisiti: Windows 10/11, PowerShell, permessi di amministratore; winget e connessione Internet sono necessari per installare i programmi.

1. Apri la cartella Download.
2. Fai clic con il tasto destro su `GAS-TOOL-ULTIMATE.ps1`.
3. Seleziona **Esegui con PowerShell** oppure apri PowerShell come amministratore ed esegui:

```powershell
powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File "$env:USERPROFILE\Downloads\GAS-TOOL-ULTIMATE.ps1"
```

Se viene chiesto di cambiare criterio di esecuzione o vengono bloccati gli script, non è necessario modificare permanentemente l'impostazione globale; il comando precedente usa `ExecutionPolicy Bypass` per quel singolo avvio.

## Cosa fa

- **INSTALL:** installa Chrome, Discord, Spotify, Steam, Roblox, Minecraft Launcher, VLC, 7-Zip, OBS Studio e Visual Studio Code.
- **DEBLOAT / TWEAKS:** rimuove alcune app e OneDrive, riduce pubblicità e telemetria, e crea la cartella God Mode.
- **GAMING MODE:** modifica piano energetico, Game DVR, app all'avvio, priorità dei giochi e pausa degli aggiornamenti.
- **PULIZIA:** cancella file temporanei, cache e altri elementi selezionati; mostra lo spazio liberato.
- **SISTEMA:** mostra informazioni del PC e avvia SFC, DISM, controllo disco, ricerca driver e creazione di un punto di ripristino.

## Sicurezza e avvertenze

⚠️ Il programma modifica impostazioni di Windows, può rimuovere applicazioni e cancella file nelle cartelle di pulizia. Usalo a tuo rischio, leggi le conferme e salva prima i tuoi dati. Non è stato collaudato in modo completo.

- Prima di alcune modifiche prova a creare un punto di ripristino.
- Le operazioni delicate chiedono conferma e l'interfaccia mostra un registro.
- **ANNULLA TUTTO** prova a ripristinare le impostazioni salvate e a reinstallare alcune app rimosse; non recupera file cancellati e non disinstalla i programmi aggiunti.
- La creazione di un punto di ripristino dipende dalle impostazioni e dalle funzionalità disponibili in Windows.

Realizzato con l'aiuto dell'intelligenza artificiale (Claude).
