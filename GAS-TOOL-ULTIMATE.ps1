# =====================================================================
#   GAS-TOOL ULTIMATE 2.0  -  utility per Windows 10 / 11
#   Avvio: tasto destro > Esegui con PowerShell
#   (il file e' scritto senza lettere accentate per evitare errori)
# =====================================================================

# ---------- 1. CONTROLLO AMMINISTRATORE ----------
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

$identita = [Security.Principal.WindowsIdentity]::GetCurrent()
$admin = (New-Object Security.Principal.WindowsPrincipal($identita)).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $admin) {
    $r = [System.Windows.MessageBox]::Show("GAS-TOOL ha bisogno dei permessi di amministratore.`nRiavviare come amministratore?", "GAS-TOOL", "YesNo", "Question")
    if ($r -eq "Yes") {
        try {
            Start-Process powershell.exe -Verb RunAs -ArgumentList "-NoProfile -STA -ExecutionPolicy Bypass -File `"$PSCommandPath`""
        } catch {
            [void][System.Windows.MessageBox]::Show("Riavvio annullato.", "GAS-TOOL")
        }
    }
    exit
}

# ---------- 2. BACKUP (serve per ANNULLA TUTTO) ----------
# Il backup sta nel registro di sistema: solo un amministratore puo' modificarlo
$ChiaveBackup = "HKLM:\SOFTWARE\GasTool"

function Carica-Stato {
    $s = @{ Reg = @(); Servizi = @(); Piano = ""; PianoGame = ""; PianoCreato = ""; GodMode = ""; Rimosse = @() }
    $json = (Get-ItemProperty -Path $ChiaveBackup -Name Stato -ErrorAction SilentlyContinue).Stato
    if ($json) {
        $o = $json | ConvertFrom-Json
        foreach ($p in $o.PSObject.Properties) { $s[$p.Name] = $p.Value }
        $s.Reg     = @($s.Reg     | Where-Object { $_ })
        $s.Servizi = @($s.Servizi | Where-Object { $_ })
        $s.Rimosse = @($s.Rimosse | Where-Object { $_ })
    }
    return $s
}

function Salva-Stato {
    if (-not (Test-Path $ChiaveBackup)) { New-Item -Path $ChiaveBackup -Force -ErrorAction Stop | Out-Null }
    Set-ItemProperty -Path $ChiaveBackup -Name Stato -Value (ConvertTo-Json $script:Stato -Depth 5 -Compress) -ErrorAction Stop
}

$script:Stato = Carica-Stato
$script:Occupato = $false

# ---------- 3. INTERFACCIA GRAFICA ----------
[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="GAS-TOOL ULTIMATE 2.0" Width="1000" Height="700" MinWidth="850" MinHeight="580"
        WindowStartupLocation="CenterScreen" Background="#0A0A0A" Foreground="#39FF14" FontFamily="Consolas">
  <Window.Resources>
    <Style TargetType="Button">
      <Setter Property="Foreground" Value="#39FF14"/>
      <Setter Property="Background" Value="#111111"/>
      <Setter Property="BorderBrush" Value="#39FF14"/>
      <Setter Property="FontSize" Value="14"/>
      <Setter Property="Margin" Value="5"/>
      <Setter Property="Padding" Value="12,9"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="b" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}"
                    BorderThickness="1" CornerRadius="6" Padding="{TemplateBinding Padding}">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="b" Property="Background" Value="#14401A"/>
              </Trigger>
              <Trigger Property="IsEnabled" Value="False">
                <Setter TargetName="b" Property="Opacity" Value="0.4"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style TargetType="CheckBox">
      <Setter Property="Foreground" Value="#39FF14"/>
      <Setter Property="FontSize" Value="14"/>
      <Setter Property="Margin" Value="6"/>
    </Style>
  </Window.Resources>
  <Grid>
    <Grid.RowDefinitions>
      <RowDefinition Height="Auto"/>
      <RowDefinition Height="*"/>
      <RowDefinition Height="Auto"/>
      <RowDefinition Height="160"/>
    </Grid.RowDefinitions>
    <Border BorderBrush="#39FF14" BorderThickness="0,0,0,2" Padding="16,10">
      <StackPanel Orientation="Horizontal">
        <TextBlock Text="GAS-TOOL ULTIMATE" FontSize="28" FontWeight="Bold"/>
        <TextBlock Text="  v2.0" FontSize="14" VerticalAlignment="Bottom" Margin="0,0,0,4"/>
      </StackPanel>
    </Border>
    <Grid Grid.Row="1">
      <Grid.ColumnDefinitions>
        <ColumnDefinition Width="210"/>
        <ColumnDefinition Width="*"/>
      </Grid.ColumnDefinitions>
      <DockPanel Background="#050505">
        <Button x:Name="BtnAnnulla" DockPanel.Dock="Bottom" Content="ANNULLA TUTTO" Foreground="#FF5555" BorderBrush="#FF5555"
                ToolTip="Ripristina le impostazioni salvate prima delle modifiche"/>
        <StackPanel x:Name="Menu"/>
      </DockPanel>
      <ScrollViewer Grid.Column="1" VerticalScrollBarVisibility="Auto">
        <Grid x:Name="Pagine" Margin="12"/>
      </ScrollViewer>
    </Grid>
    <StackPanel Grid.Row="2" Margin="10,4">
      <ProgressBar x:Name="Barra" Height="12" Minimum="0" Maximum="100" Foreground="#39FF14" Background="#111111"/>
      <TextBlock x:Name="Spazio" Text="Pronto." Margin="0,3,0,0"/>
    </StackPanel>
    <TextBox x:Name="Log" Grid.Row="3" Margin="10,0,10,10" IsReadOnly="True" TextWrapping="Wrap"
             VerticalScrollBarVisibility="Auto" Background="#000000" Foreground="#39FF14" BorderBrush="#1F7A0F"/>
  </Grid>
</Window>
'@

$finestra = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xaml))
$Menu       = $finestra.FindName("Menu")
$Pagine     = $finestra.FindName("Pagine")
$Barra      = $finestra.FindName("Barra")
$Spazio     = $finestra.FindName("Spazio")
$LogBox     = $finestra.FindName("Log")
$BtnAnnulla = $finestra.FindName("BtnAnnulla")

# ---------- 4. FUNZIONI DI BASE ----------
# Aggiorna la finestra mentre il programma lavora
function Aggiorna-UI {
    $finestra.Dispatcher.Invoke([action]{}, [System.Windows.Threading.DispatcherPriority]::Background)
}

function Scrivi-Log($testo) {
    $LogBox.AppendText("[$(Get-Date -Format HH:mm:ss)] $testo`r`n")
    $LogBox.ScrollToEnd()
    Aggiorna-UI
}

function Chiedi-Conferma($testo) {
    return ([System.Windows.MessageBox]::Show("$testo`n`nSei sicuro?", "Sei sicuro?", "YesNo", "Warning") -eq "Yes")
}

# Avvia un programma, aspetta che finisca e restituisce il codice di uscita (0 = ok)
function Avvia-Attendi($file, $argomenti, $stile = "Normal") {
    $p = Start-Process -FilePath $file -ArgumentList $argomenti -PassThru -WindowStyle $stile -ErrorAction Stop
    $null = $p.Handle
    while (-not $p.HasExited) { Aggiorna-UI; Start-Sleep -Milliseconds 100 }
    return $p.ExitCode
}

# Crea un punto di ripristino. Se fallisce, chiede se continuare lo stesso
function Crea-PuntoRipristino {
    Scrivi-Log "Creo il punto di ripristino (puo' richiedere un minuto)..."
    $percorso = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SystemRestore"
    $nome = "SystemRestorePointCreationFrequency"
    $vecchio = (Get-ItemProperty $percorso -Name $nome -ErrorAction SilentlyContinue).$nome
    $codice = 1
    try {
        # Windows permette un solo punto ogni 24 ore: togliamo il limite per un momento
        Set-ItemProperty $percorso -Name $nome -Value 0 -Type DWord -ErrorAction Stop
        $comando = "try { Enable-ComputerRestore -Drive '$env:SystemDrive\' -ErrorAction Stop; Checkpoint-Computer -Description 'GAS-TOOL' -RestorePointType MODIFY_SETTINGS -ErrorAction Stop; exit 0 } catch { exit 1 }"
        $codice = Avvia-Attendi "powershell.exe" "-NoProfile -Command `"$comando`"" "Hidden"
    } catch {
        Scrivi-Log "Errore: $($_.Exception.Message)"
    } finally {
        if ($null -eq $vecchio) { Remove-ItemProperty $percorso -Name $nome -ErrorAction SilentlyContinue }
        else { Set-ItemProperty $percorso -Name $nome -Value $vecchio -Type DWord }
    }
    if ($codice -eq 0) { Scrivi-Log "Punto di ripristino creato."; return $true }
    Scrivi-Log "ATTENZIONE: punto di ripristino NON creato."
    return (Chiedi-Conferma "Non sono riuscito a creare il punto di ripristino. Continuare senza?")
}

# Cambia un valore del registro, salvando prima quello originale
function Imposta-Reg($percorso, $nome, $valore, $tipo = "DWord", $gruppo = "tweak") {
    $gia = $script:Stato.Reg | Where-Object { $_.Percorso -eq $percorso -and $_.Nome -eq $nome }
    if (-not $gia) {
        $voce = @{ Percorso = $percorso; Nome = $nome; Esisteva = $false; Valore = $null; Tipo = ""; Gruppo = $gruppo }
        $chiave = Get-Item -Path $percorso -ErrorAction SilentlyContinue
        if ($chiave -and ($chiave.GetValueNames() -contains $nome)) {
            $voce.Esisteva = $true
            $voce.Valore = $chiave.GetValue($nome, $null, "DoNotExpandEnvironmentNames")
            $voce.Tipo = "$($chiave.GetValueKind($nome))"
        }
        $script:Stato.Reg = @($script:Stato.Reg) + [pscustomobject]$voce
        Salva-Stato
    }
    if (-not (Test-Path $percorso)) { New-Item -Path $percorso -Force -ErrorAction Stop | Out-Null }
    New-ItemProperty -Path $percorso -Name $nome -Value $valore -PropertyType $tipo -Force -ErrorAction Stop | Out-Null
}

# Rimette i valori del registro di un gruppo ("*" = tutti)
function Ripristina-Reg($gruppo) {
    $rimasti = @()
    foreach ($v in $script:Stato.Reg) {
        if ($gruppo -ne "*" -and $v.Gruppo -ne $gruppo) { $rimasti += $v; continue }
        try {
            if ($v.Esisteva) {
                $valore = $v.Valore
                if ($v.Tipo -eq "Binary") { $valore = [byte[]]@($v.Valore) }
                if ($v.Tipo -eq "MultiString") { $valore = [string[]]@($v.Valore) }
                if (-not (Test-Path $v.Percorso)) { New-Item -Path $v.Percorso -Force | Out-Null }
                New-ItemProperty -Path $v.Percorso -Name $v.Nome -Value $valore -PropertyType $v.Tipo -Force -ErrorAction Stop | Out-Null
            } elseif ((Get-Item $v.Percorso -ErrorAction SilentlyContinue).Property -contains $v.Nome) {
                Remove-ItemProperty -Path $v.Percorso -Name $v.Nome -ErrorAction Stop
            }
            Scrivi-Log "Ripristinato: $($v.Nome)"
        } catch {
            $rimasti += $v
            Scrivi-Log "Non ripristinato $($v.Nome): $($_.Exception.Message)"
        }
    }
    $script:Stato.Reg = $rimasti
    Salva-Stato
}

# ---------- 5. PIANI ENERGETICI ----------
function Piano-Attivo {
    if ((powercfg /getactivescheme) -match "([0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12})") { return $Matches[1] }
    return ""
}

function Attiva-Piano($guid) {
    if (-not $script:Stato.Piano) { $script:Stato.Piano = Piano-Attivo; Salva-Stato }
    powercfg /setactive $guid | Out-Null
    return ($LASTEXITCODE -eq 0)
}

function Prestazioni-Massime {
    if (-not $script:Stato.PianoCreato) {
        $uscita = powercfg -duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61
        if ("$uscita" -match "([0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12})") { $script:Stato.PianoCreato = $Matches[1]; Salva-Stato }
    }
    if ($script:Stato.PianoCreato -and (Attiva-Piano $script:Stato.PianoCreato)) { Scrivi-Log "Prestazioni Massime attivate." }
    else { Scrivi-Log "Questo PC non supporta il piano Prestazioni Massime." }
}

# ---------- 6. INSTALLAZIONE PROGRAMMI ----------
$Programmi = @(
    @("Google Chrome", "Google.Chrome", "winget"),
    @("Discord", "Discord.Discord", "winget"),
    @("Spotify", "9NCBCSZSJRSB", "msstore"),
    @("Steam", "Valve.Steam", "winget"),
    @("Roblox", "Roblox.Roblox", "winget"),
    @("Minecraft Launcher", "Mojang.MinecraftLauncher", "winget"),
    @("VLC", "VideoLAN.VLC", "winget"),
    @("7-Zip", "7zip.7zip", "winget"),
    @("OBS Studio", "OBSProject.OBSStudio", "winget"),
    @("Visual Studio Code", "Microsoft.VisualStudioCode", "winget")
)
$script:Spunte = @()

function Installa-Pacchetto($id, $fonte) {
    return (Avvia-Attendi "winget.exe" "install --id $id -e --source $fonte --accept-package-agreements --accept-source-agreements")
}

function Installa-Selezionati {
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
        Scrivi-Log "winget non trovato: installa 'Programma di installazione app' dal Microsoft Store."
        return
    }
    $scelti = @($script:Spunte | Where-Object { $_.IsChecked })
    if ($scelti.Count -eq 0) { Scrivi-Log "Non hai selezionato nessun programma."; return }
    $n = 0
    foreach ($c in $scelti) {
        Scrivi-Log "Installo $($c.Content)..."
        $codice = Installa-Pacchetto $c.Tag[1] $c.Tag[2]
        if ($codice -eq 0) { Scrivi-Log "$($c.Content): installato." }
        else { Scrivi-Log "$($c.Content): non installato o gia' presente (codice $codice)." }
        $n++; $Barra.Value = 100 * $n / $scelti.Count
    }
}

# ---------- 7. DEBLOAT E TWEAKS ----------
function Rimuovi-App($nome, $filtro, $idReinstalla) {
    $pacchetti = @(Get-AppxPackage -AllUsers -Name $filtro)
    if ($pacchetti.Count -eq 0) { Scrivi-Log "${nome}: non presente."; return }
    foreach ($p in $pacchetti) {
        try {
            Remove-AppxPackage -Package $p.PackageFullName -AllUsers -ErrorAction Stop
            Scrivi-Log "${nome}: rimosso ($($p.Name))."
            if (-not ($script:Stato.Rimosse | Where-Object { $_.Nome -eq $nome })) {
                $script:Stato.Rimosse = @($script:Stato.Rimosse) + [pscustomobject]@{ Nome = $nome; Id = $idReinstalla }
                Salva-Stato
            }
        } catch { Scrivi-Log "${nome}: errore - $($_.Exception.Message)" }
    }
}

function Rimuovi-Bloatware {
    Rimuovi-App "Candy Crush" "*CandyCrush*" ""
    Rimuovi-App "TikTok" "*TikTok*" ""
    Rimuovi-App "Clipchamp" "Clipchamp.Clipchamp" "9P1J8S7CCWWT"
    Rimuovi-App "Copilot" "Microsoft.Copilot" "9NHT9RB2F4HD"
}

function Rimuovi-OneDrive {
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) { Scrivi-Log "winget non trovato."; return }
    $codice = Avvia-Attendi "winget.exe" "uninstall --id Microsoft.OneDrive -e --accept-source-agreements"
    if ($codice -ne 0) { Scrivi-Log "OneDrive non rimosso (codice $codice)."; return }
    if (-not ($script:Stato.Rimosse | Where-Object { $_.Nome -eq "OneDrive" })) {
        $script:Stato.Rimosse = @($script:Stato.Rimosse) + [pscustomobject]@{ Nome = "OneDrive"; Id = "Microsoft.OneDrive" }
        Salva-Stato
    }
    Scrivi-Log "OneDrive rimosso."
}

function Disattiva-Telemetria {
    Imposta-Reg "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection" "AllowTelemetry" 0
    $s = Get-CimInstance Win32_Service -Filter "Name='DiagTrack'"
    if ($s) {
        if (-not ($script:Stato.Servizi | Where-Object { $_.Nome -eq "DiagTrack" })) {
            $script:Stato.Servizi = @($script:Stato.Servizi) + [pscustomobject]@{ Nome = "DiagTrack"; Avvio = $s.StartMode; Attivo = ($s.State -eq "Running") }
            Salva-Stato
        }
        Stop-Service DiagTrack -Force -ErrorAction SilentlyContinue
        Set-Service DiagTrack -StartupType Disabled
    }
    Scrivi-Log "Telemetria ridotta al minimo."
}

function Disattiva-Pubblicita {
    $p = "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager"
    foreach ($n in "SubscribedContent-338388Enabled", "SystemPaneSuggestionsEnabled", "SilentInstalledAppsEnabled") { Imposta-Reg $p $n 0 }
    Imposta-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "Start_IrisRecommendations" 0
    Scrivi-Log "Pubblicita' del menu Start disattivata."
}

function Disattiva-Bing {
    Imposta-Reg "HKCU:\Software\Policies\Microsoft\Windows\Explorer" "DisableSearchBoxSuggestions" 1
    Imposta-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Search" "BingSearchEnabled" 0
    Scrivi-Log "Bing nella ricerca disattivato (riavvia il PC)."
}

function Disattiva-Background {
    Imposta-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" "GlobalUserDisabled" 1
    Imposta-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Search" "BackgroundAppGlobalToggle" 0
    Scrivi-Log "App in background disattivate (su Windows 11 l'effetto puo' essere limitato)."
}

function Attiva-GodMode {
    $cartella = Join-Path ([Environment]::GetFolderPath("Desktop")) "GodMode.{ED7BA470-8E54-465E-825C-99712043E01C}"
    if (Test-Path -LiteralPath $cartella) { Scrivi-Log "God Mode e' gia' sul Desktop."; return }
    New-Item -ItemType Directory -Path $cartella -ErrorAction Stop | Out-Null
    $script:Stato.GodMode = $cartella; Salva-Stato
    Scrivi-Log "God Mode creata sul Desktop."
}

# ---------- 8. GAMING MODE ----------
# Disattiva l'avvio automatico come fa Gestione attivita' (reversibile)
function Disattiva-Avvio {
    $inutili = "Spotify|Discord|Steam|EpicGamesLauncher|OneDrive|Teams|MicrosoftEdgeAutoLaunch"
    $trovate = 0
    foreach ($radice in "HKCU:", "HKLM:") {
        $run = Get-Item "$radice\Software\Microsoft\Windows\CurrentVersion\Run" -ErrorAction SilentlyContinue
        if (-not $run) { continue }
        foreach ($n in $run.GetValueNames()) {
            if ($n -match $inutili) {
                $dest = "$radice\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run"
                Imposta-Reg $dest $n ([byte[]](3,0,0,0,0,0,0,0,0,0,0,0)) "Binary" "avvio"
                Scrivi-Log "Avvio automatico disattivato: $n"
                $trovate++
            }
        }
    }
    if ($trovate -eq 0) { Scrivi-Log "Nessuna app inutile trovata nell'avvio." }
}

# Chiede a Windows di liberare la memoria non usata dai programmi
function Pulisci-RAM {
    if (-not ("GasTool.Memoria" -as [type])) {
        Add-Type -Namespace GasTool -Name Memoria -MemberDefinition '[DllImport("psapi.dll")] public static extern bool EmptyWorkingSet(IntPtr h);'
    }
    foreach ($p in Get-Process) {
        try { [void][GasTool.Memoria]::EmptyWorkingSet($p.Handle) } catch { }
    }
    Scrivi-Log "RAM ottimizzata."
}

# La priorita' vale solo finche' il gioco resta aperto
function Priorita-Giochi {
    $giochi = "RobloxPlayerBeta", "Minecraft.Windows", "javaw", "FortniteClient-Win64-Shipping", "cs2", "RocketLeague", "GTA5"
    $aperti = @(Get-Process -Name $giochi -ErrorAction SilentlyContinue)
    if ($aperti.Count -eq 0) { Scrivi-Log "Nessun gioco aperto: aprilo e premi 'Priorita' alta ai giochi'."; return }
    foreach ($g in $aperti) {
        try { $g.PriorityClass = "High"; Scrivi-Log "Priorita' alta: $($g.ProcessName)" }
        catch { Scrivi-Log "$($g.ProcessName) non permette di cambiare priorita'." }
    }
}

# Mette in pausa Windows Update per 1 giorno (poi riparte da solo)
function Pausa-Aggiornamenti {
    $p = "HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings"
    $inizio = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
    $fine = (Get-Date).ToUniversalTime().AddDays(1).ToString("yyyy-MM-ddTHH:mm:ssZ")
    foreach ($n in "PauseUpdatesStartTime", "PauseFeatureUpdatesStartTime", "PauseQualityUpdatesStartTime") { Imposta-Reg $p $n $inizio "String" "game" }
    foreach ($n in "PauseUpdatesExpiryTime", "PauseFeatureUpdatesEndTime", "PauseQualityUpdatesEndTime") { Imposta-Reg $p $n $fine "String" "game" }
    Scrivi-Log "Aggiornamenti in pausa per 24 ore."
}

function Attiva-GameMode {
    if (-not $script:Stato.PianoGame) { $script:Stato.PianoGame = Piano-Attivo; Salva-Stato }
    if (Attiva-Piano "8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c") { Scrivi-Log "Piano Prestazioni Elevate attivato." }
    else { Scrivi-Log "Piano Prestazioni Elevate non disponibile su questo PC." }
    $Barra.Value = 17
    Imposta-Reg "HKCU:\System\GameConfigStore" "GameDVR_Enabled" 0 "DWord" "game"
    Imposta-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR" "AppCaptureEnabled" 0 "DWord" "game"
    Imposta-Reg "HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR" "AllowGameDVR" 0 "DWord" "game"
    Scrivi-Log "Game DVR disattivato."
    $Barra.Value = 33; Disattiva-Avvio
    $Barra.Value = 50; Pulisci-RAM
    $Barra.Value = 67; Priorita-Giochi
    $Barra.Value = 83; Pausa-Aggiornamenti
    $Barra.Value = 100
    Scrivi-Log "MODALITA' GAME ATTIVA!"
}

function Disattiva-GameMode {
    Ripristina-Reg "game"
    if ($script:Stato.PianoGame) {
        powercfg /setactive $script:Stato.PianoGame | Out-Null
        $script:Stato.PianoGame = ""; Salva-Stato
    }
    Scrivi-Log "Modalita' game spenta. Le app in avvio tornano con ANNULLA TUTTO."
}

# ---------- 9. PULIZIA ----------
# Cancella il contenuto di una cartella e restituisce i byte liberati.
# Salta i collegamenti, per non cancellare file che stanno altrove.
function Svuota-Cartella($cartella, $filtro = "*") {
    $liberati = [long]0
    foreach ($f in @(Get-ChildItem -LiteralPath $cartella -Force -ErrorAction SilentlyContinue)) {
        if ($f.Attributes -band [IO.FileAttributes]::ReparsePoint) { continue }
        if ($f.PSIsContainer) {
            $liberati += Svuota-Cartella $f.FullName $filtro
            if (@(Get-ChildItem -LiteralPath $f.FullName -Force -ErrorAction SilentlyContinue).Count -eq 0) {
                try { [IO.Directory]::Delete($f.FullName) } catch { }
            }
        } elseif ($f.Name -like $filtro) {
            $peso = $f.Length
            try { Remove-Item -LiteralPath $f.FullName -Force -ErrorAction Stop; $liberati += $peso } catch { }
        }
        Aggiorna-UI
    }
    return $liberati
}

$script:SpuntePulizia = @()

function Esegui-Pulizia {
    $scelte = @($script:SpuntePulizia | Where-Object { $_.IsChecked })
    if ($scelte.Count -eq 0) { Scrivi-Log "Non hai selezionato niente."; return }
    $totale = [long]0; $n = 0
    foreach ($c in $scelte) {
        Scrivi-Log "Pulisco: $($c.Content)..."
        $b = [long]0
        switch ($c.Tag) {
            "temp"     { $b += Svuota-Cartella $env:TEMP; $b += Svuota-Cartella "$env:WINDIR\Temp" }
            "prefetch" { $b += Svuota-Cartella "$env:WINDIR\Prefetch" }
            "cache"    {
                $b += Svuota-Cartella "$env:LOCALAPPDATA\Microsoft\Windows\INetCache"
                $b += Svuota-Cartella "$env:LOCALAPPDATA\Microsoft\Windows\Explorer" "thumbcache_*.db"
            }
            "cestino"  {
                foreach ($i in @((New-Object -ComObject Shell.Application).Namespace(10).Items())) { $b += [long]$i.Size }
                try { Clear-RecycleBin -Force -ErrorAction Stop } catch { $b = 0; Scrivi-Log "Cestino gia' vuoto o non svuotabile." }
            }
            "update"   {
                $accesi = @(Get-Service wuauserv, bits | Where-Object { $_.Status -eq "Running" })
                try {
                    Stop-Service wuauserv, bits -Force -ErrorAction Stop
                    $b += Svuota-Cartella "$env:WINDIR\SoftwareDistribution\Download"
                } finally {
                    $accesi | ForEach-Object { Start-Service $_.Name -ErrorAction SilentlyContinue }
                }
            }
        }
        $totale += $b; $n++
        $Barra.Value = 100 * $n / $scelte.Count
        $Spazio.Text = "Spazio liberato: {0:N1} MB" -f ($totale / 1MB)
        Scrivi-Log ("{0}: {1:N1} MB" -f $c.Content, ($b / 1MB))
    }
    Scrivi-Log ("TOTALE LIBERATO: {0:N1} MB" -f ($totale / 1MB))
}

# ---------- 10. SISTEMA ----------
function Info-PC {
    $cpu = (Get-CimInstance Win32_Processor | Select-Object -First 1).Name
    $ram = (Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB
    $gpu = (Get-CimInstance Win32_VideoController).Name -join ", "
    $dischi = Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" | ForEach-Object {
        "Disco {0}  liberi {1:N0} GB su {2:N0} GB" -f $_.DeviceID, ($_.FreeSpace / 1GB), ($_.Size / 1GB)
    }
    return "CPU: $cpu`nRAM: {0:N1} GB`nGPU: $gpu`n$($dischi -join "`n")" -f $ram
}

# Apre una finestra nera dove si vede l'avanzamento del comando
function Apri-Comando($comando) {
    Start-Process cmd.exe -ArgumentList "/k $comando"
    Scrivi-Log "Avviato in una nuova finestra: $comando (aspetta che finisca)."
}

function Aggiorna-Driver {
    pnputil /scan-devices | Out-Null
    Start-Process "ms-settings:windowsupdate"
    Scrivi-Log "Vai in Opzioni avanzate > Aggiornamenti facoltativi per i driver."
    Scrivi-Log "Per la scheda video usa l'app ufficiale NVIDIA, AMD o Intel."
}

# ---------- 11. ANNULLA TUTTO ----------
function Annulla-Tutto {
    Ripristina-Reg "*"
    $rimasti = @()
    foreach ($s in $script:Stato.Servizi) {
        try {
            $tipo = if ($s.Avvio -eq "Auto") { "Automatic" } else { $s.Avvio }
            Set-Service $s.Nome -StartupType $tipo -ErrorAction Stop
            if ($s.Attivo) { Start-Service $s.Nome -ErrorAction Stop }
            Scrivi-Log "Servizio ripristinato: $($s.Nome)"
        } catch { $rimasti += $s; Scrivi-Log "Servizio non ripristinato: $($s.Nome)" }
    }
    $script:Stato.Servizi = $rimasti

    if ($script:Stato.Piano) {
        powercfg /setactive $script:Stato.Piano | Out-Null
        if ($LASTEXITCODE -eq 0) {
            if ($script:Stato.PianoCreato) { powercfg /delete $script:Stato.PianoCreato | Out-Null }
            $script:Stato.Piano = ""; $script:Stato.PianoGame = ""; $script:Stato.PianoCreato = ""
            Scrivi-Log "Piano energetico originale ripristinato."
        }
    }

    if ($script:Stato.GodMode -and (Test-Path -LiteralPath $script:Stato.GodMode)) {
        try { [IO.Directory]::Delete($script:Stato.GodMode); $script:Stato.GodMode = ""; Scrivi-Log "God Mode rimossa." }
        catch { Scrivi-Log "Elimina a mano l'icona God Mode dal Desktop." }
    }

    $mancanti = @()
    foreach ($a in $script:Stato.Rimosse) {
        $ok = $false
        if ($a.Id -and (Get-Command winget -ErrorAction SilentlyContinue)) {
            $fonte = if ($a.Id -like "*.*") { "winget" } else { "msstore" }
            $ok = (Installa-Pacchetto $a.Id $fonte) -eq 0
        }
        if ($ok) { Scrivi-Log "Reinstallato: $($a.Nome)" }
        else { $mancanti += $a; Scrivi-Log "Reinstalla a mano dal Microsoft Store: $($a.Nome)" }
    }
    $script:Stato.Rimosse = $mancanti
    Salva-Stato
    Scrivi-Log "Annullamento finito. Riavvia il PC."
}

# ---------- 12. ESECUZIONE DELLE AZIONI ----------
# Ogni bottone passa da qui: conferma, punto di ripristino, azione, log
function Esegui-Azione($a) {
    if ($script:Occupato) { return }
    if ($a.Conferma -and -not (Chiedi-Conferma $a.Conferma)) { Scrivi-Log "Annullato: $($a.Nome)"; return }
    $script:Occupato = $true
    $Pagine.IsEnabled = $false; $BtnAnnulla.IsEnabled = $false
    $Barra.Value = 0; $Spazio.Text = "Sto lavorando: $($a.Nome)..."
    try {
        Scrivi-Log ">> $($a.Nome)"
        if ($a.Modifica -and -not (Crea-PuntoRipristino)) { Scrivi-Log "Operazione fermata."; return }
        $Spazio.Text = "Sto lavorando: $($a.Nome)..."
        & $a.Azione
        $Barra.Value = 100
        Scrivi-Log "<< Finito: $($a.Nome)"
    } catch {
        Scrivi-Log "ERRORE: $($_.Exception.Message)"
    } finally {
        $script:Occupato = $false
        $Pagine.IsEnabled = $true; $BtnAnnulla.IsEnabled = $true
        if ($Spazio.Text -like "Sto lavorando*") { $Spazio.Text = "Pronto." }
    }
}

# ---------- 13. COSTRUZIONE DI MENU E BOTTONI ----------
$script:Sezioni = @{}

function Nuova-Pagina($nome) {
    $pagina = New-Object Windows.Controls.StackPanel
    $pagina.Visibility = "Collapsed"
    [void]$Pagine.Children.Add($pagina)
    $script:Sezioni[$nome] = $pagina
    $voce = New-Object Windows.Controls.Button
    $voce.Content = $nome; $voce.Tag = $nome; $voce.ToolTip = "Apri la sezione $nome"
    $voce.Add_Click({
        foreach ($s in $script:Sezioni.Values) { $s.Visibility = "Collapsed" }
        $script:Sezioni[$this.Tag].Visibility = "Visible"
    })
    [void]$Menu.Children.Add($voce)
    return $pagina
}

function Aggiungi-Bottone($pagina, $nome, $descrizione, [scriptblock]$azione, $modifica = $true, $conferma = "") {
    $b = New-Object Windows.Controls.Button
    $b.Content = $nome; $b.ToolTip = $descrizione
    $b.Tag = @{ Nome = $nome; Azione = $azione; Modifica = $modifica; Conferma = $conferma }
    $b.Add_Click({ Esegui-Azione $this.Tag })
    [void]$pagina.Children.Add($b)
}

function Aggiungi-Spunta($pagina, $testo, $dati, $descrizione, $attiva = $false) {
    $c = New-Object Windows.Controls.CheckBox
    $c.Content = $testo; $c.Tag = $dati; $c.ToolTip = $descrizione; $c.IsChecked = $attiva
    [void]$pagina.Children.Add($c)
    return $c
}

# --- INSTALL ---
$pInstall = Nuova-Pagina "INSTALL"
foreach ($p in $Programmi) { $script:Spunte += Aggiungi-Spunta $pInstall $p[0] $p "Installa $($p[0]) con winget" }
Aggiungi-Bottone $pInstall "Installa Selezionati" "Installa tutti i programmi con la spunta" { Installa-Selezionati }

# --- DEBLOAT / TWEAKS ---
$pDeb = Nuova-Pagina "DEBLOAT / TWEAKS"
Aggiungi-Bottone $pDeb "Rimuovi bloatware" "Candy Crush, TikTok, Clipchamp, Copilot" { Rimuovi-Bloatware } $true "Rimuovo Candy Crush, TikTok, Clipchamp e Copilot per tutti gli utenti. I dati dentro queste app possono andare persi."
Aggiungi-Bottone $pDeb "Rimuovi OneDrive" "Disinstalla OneDrive" { Rimuovi-OneDrive } $true "PRIMA controlla che i tuoi file (anche Desktop e Documenti) siano scaricati sul PC. Rimuovo OneDrive."
Aggiungi-Bottone $pDeb "Disattiva telemetria" "Riduce i dati inviati a Microsoft" { Disattiva-Telemetria } $true "Modifico un servizio di sistema."
Aggiungi-Bottone $pDeb "Disattiva pubblicita' Start" "Toglie suggerimenti e app consigliate" { Disattiva-Pubblicita }
Aggiungi-Bottone $pDeb "Disattiva Bing nella ricerca" "La ricerca di Start non mostra risultati web" { Disattiva-Bing }
Aggiungi-Bottone $pDeb "Prestazioni Massime" "Piano energetico piu' potente (consuma di piu')" { Prestazioni-Massime } $true "Il PC consumera' e scaldera' di piu'."
Aggiungi-Bottone $pDeb "Disattiva app in background" "Meno app attive di nascosto" { Disattiva-Background } $true "Alcune notifiche potrebbero non arrivare."
Aggiungi-Bottone $pDeb "Attiva God Mode" "Cartella sul Desktop con tutte le impostazioni" { Attiva-GodMode }

# --- GAMING MODE ---
$pGame = Nuova-Pagina "GAMING MODE"
Aggiungi-Bottone $pGame "ATTIVA MODALITA' GAME" "Energia, Game DVR, avvio, RAM, priorita' e pausa aggiornamenti" { Attiva-GameMode } $true "Cambio piano energetico, disattivo Game DVR, tolgo dall'avvio Spotify, Discord, Steam, Epic, OneDrive, Teams ed Edge e metto in pausa gli aggiornamenti per 24 ore."
Aggiungi-Bottone $pGame "Priorita' alta ai giochi" "Premilo DOPO aver aperto il gioco" { Priorita-Giochi }
Aggiungi-Bottone $pGame "Disattiva modalita' game" "Rimette energia, Game DVR e aggiornamenti" { Disattiva-GameMode }

# --- PULIZIA ---
$pPul = Nuova-Pagina "PULIZIA"
$script:SpuntePulizia += Aggiungi-Spunta $pPul "File temporanei" "temp" "Cartelle Temp" $true
$script:SpuntePulizia += Aggiungi-Spunta $pPul "Prefetch" "prefetch" "Windows lo ricrea: i primi avvii saranno piu' lenti"
$script:SpuntePulizia += Aggiungi-Spunta $pPul "Cache di Windows" "cache" "Cache internet di Windows e miniature" $true
$script:SpuntePulizia += Aggiungi-Spunta $pPul "Cestino" "cestino" "Cancella per sempre i file nel Cestino"
$script:SpuntePulizia += Aggiungi-Spunta $pPul "Vecchi download di Windows Update" "update" "File di aggiornamento gia' scaricati"
Aggiungi-Bottone $pPul "PULISCI SELEZIONATI" "Cancella e mostra lo spazio liberato" { Esegui-Pulizia } $true "I file cancellati NON si possono recuperare, nemmeno con ANNULLA TUTTO."

# --- SISTEMA ---
$pSis = Nuova-Pagina "SISTEMA"
$script:TestoInfo = New-Object Windows.Controls.TextBlock
$script:TestoInfo.Margin = "6"; $script:TestoInfo.FontSize = 14; $script:TestoInfo.TextWrapping = "Wrap"
[void]$pSis.Children.Add($script:TestoInfo)
Aggiungi-Bottone $pSis "Aggiorna info PC" "Rilegge CPU, RAM, GPU e dischi" { $script:TestoInfo.Text = Info-PC } $false
Aggiungi-Bottone $pSis "SFC /scannow" "Controlla e ripara i file di Windows" { Apri-Comando "sfc /scannow" }
Aggiungi-Bottone $pSis "DISM" "Ripara l'immagine di Windows" { Apri-Comando "DISM /Online /Cleanup-Image /RestoreHealth" }
Aggiungi-Bottone $pSis "Controllo Disco" "Cerca errori sul disco di sistema" { Apri-Comando "chkdsk $env:SystemDrive /scan" }
Aggiungi-Bottone $pSis "Aggiorna Driver" "Cerca dispositivi e apre Windows Update" { Aggiorna-Driver }
Aggiungi-Bottone $pSis "Crea Punto di Ripristino" "Salva lo stato attuale di Windows" { if (Crea-PuntoRipristino) { Scrivi-Log "Fatto." } } $false

# ---------- 14. AVVIO ----------
$BtnAnnulla.Add_Click({
    Esegui-Azione @{ Nome = "ANNULLA TUTTO"; Azione = { Annulla-Tutto }; Modifica = $true
        Conferma = "Ripristino le impostazioni e provo a reinstallare le app rimosse. NON recupero file cancellati e NON disinstallo i programmi aggiunti." }
})

# Impedisce di chiudere la finestra a meta' di un'operazione
$finestra.Add_Closing({ if ($script:Occupato) { $_.Cancel = $true } })

$pInstall.Visibility = "Visible"
try { $script:TestoInfo.Text = Info-PC } catch { $script:TestoInfo.Text = "Info PC non disponibili." }
Scrivi-Log "GAS-TOOL ULTIMATE 2.0 pronto. Passa il mouse sui bottoni per le descrizioni."
[void]$finestra.ShowDialog()
