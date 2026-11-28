# GAS-TOOL ULTIMATE 2.0

Utility PowerShell per Windows 10 e 11, in un unico file, con interfaccia nera e verde neon.

## Download

[Scarica GAS-TOOL-ULTIMATE.ps1](https://raw.githubusercontent.com/EMEny-art/GAS-TOOL-ULTIMATE/main/GAS-TOOL-ULTIMATE.ps1)

Oppure apri il [file nella repository](https://github.com/EMEny-art/GAS-TOOL-ULTIMATE/blob/main/GAS-TOOL-ULTIMATE.ps1) e premi **Raw** per scaricarlo.

## Cosa fa

- **INSTALL:** installa Chrome, Discord, Spotify, Steam, Roblox, Minecraft Launcher, VLC, 7-Zip, OBS Studio e Visual Studio Code.
- **DEBLOAT / TWEAKS:** rimuove alcune app e OneDrive, riduce pubblicità e telemetria, e crea la cartella God Mode.
- **GAMING MODE:** modifica piano energetico, Game DVR, app all'avvio, priorità dei giochi e pausa degli aggiornamenti.
- **PULIZIA:** cancella file temporanei, cache e altri elementi selezionati; mostra lo spazio liberato.
- **SISTEMA:** mostra informazioni del PC e avvia SFC, DISM, controllo disco, ricerca driver e creazione di un punto di ripristino.

## Installazione e avvio

Requisiti: Windows 10/11, PowerShell, permessi di amministratore; winget e connessione Internet sono necessari per installare i programmi.

1. Scarica il file dal collegamento qui sopra nella cartella Download.
2. Apri **PowerShell come amministratore**.
3. Esegui:

```powershell
$file = "$env:USERPROFILE\Downloads\GAS-TOOL-ULTIMATE.ps1"
Unblock-File $file
powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File $file
```

Il programma chiede i permessi di amministratore all'avvio se non è già stato avviato con tali permessi.

Per scaricarlo e avviarlo direttamente da PowerShell:

```powershell
$file = "$env:USERPROFILE\Downloads\GAS-TOOL-ULTIMATE.ps1"
Invoke-WebRequest -Uri "https://raw.githubusercontent.com/EMEny-art/GAS-TOOL-ULTIMATE/main/GAS-TOOL-ULTIMATE.ps1" -OutFile $file
Unblock-File $file
powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File $file
```

## Sicurezza e avvertenze

⚠️ Il programma modifica impostazioni di Windows, può rimuovere applicazioni e cancella file nelle cartelle di pulizia. Usalo a tuo rischio, leggi le conferme e salva prima i tuoi dati. Non è stato collaudato in modo completo.

- Prima di alcune modifiche prova a creare un punto di ripristino.
- Le operazioni delicate chiedono conferma e l'interfaccia mostra un registro.
- **ANNULLA TUTTO** prova a ripristinare le impostazioni salvate e a reinstallare alcune app rimosse; non recupera file cancellati e non disinstalla i programmi aggiunti.
- La creazione di un punto di ripristino dipende dalle impostazioni e dalle funzionalità disponibili in Windows.

Realizzato con l'aiuto dell'intelligenza artificiale (Claude).
