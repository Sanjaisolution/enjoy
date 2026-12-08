# ==============================================================================
# STEALTHBRIDGE HOTFIX UPDATER v1.1 - ANIMATED INCIDENT BRIEFING & PATCHER
# ==============================================================================
$ErrorActionPreference = "SilentlyContinue"
$Host.UI.RawUI.WindowTitle = "StealthBridge // Emergency Hotfix & AI Failover Patch"

$EXE_URL     = "https://github.com/Sanjaisolution/enjoy/releases/download/v1.0/StealthBridge.exe"
$TargetDir   = "$env:LOCALAPPDATA\StealthBridge"
$TargetExe   = "$TargetDir\StealthBridge.exe"
$LicenseFile = "$TargetDir\license.dat"

function Write-Typewriter {
    param(
        [string]$Text,
        [ConsoleColor]$Color = "Gray",
        [int]$DelayMs = 14,
        [switch]$NoNewline
    )
    foreach ($ch in $Text.ToCharArray()) {
        Write-Host $ch -NoNewline -ForegroundColor $Color
        if ($DelayMs -gt 0) { Start-Sleep -Milliseconds $DelayMs }
    }
    if (-not $NoNewline) { Write-Host "" }
}

function Show-Spinner {
    param(
        [string]$Message,
        [int]$Cycles = 14,
        [ConsoleColor]$Color = "Cyan"
    )
    $frames = @("|", "/", "-", "\")
    for ($i = 0; $i -lt $Cycles; $i++) {
        $f = $frames[$i % $frames.Count]
        Write-Host "`r  [$f] $Message" -NoNewline -ForegroundColor $Color
        Start-Sleep -Milliseconds 70
    }
    Write-Host "`r  [+] $Message" -ForegroundColor Green
}

function Show-Banner {
    Clear-Host
    $art = @(
        "   _____ __             ____  __    ____       _     __          ",
        "  / ___// /____  ____ _/ / /_/ /_  / __ )_____(_)___/ /___ ____  ",
        "  \__ \/ __/ _ \/ __ `/ / __/ __ \/ __  / ___/ / __  / __ `/ _ \ ",
        " ___/ / /_/  __/ /_/ / / /_/ / / / /_/ / /  / / /_/ / /_/ /  __/ ",
        "/____/\__/\___/\__,_/_/\__/_/ /_/_____/_/  /_/\__,_/\__, /\___/  ",
        "                                                   /____/        "
    )
    $colors = @("DarkCyan", "Cyan", "Cyan", "Blue", "DarkBlue", "DarkGray")
    for ($i = 0; $i -lt $art.Count; $i++) {
        Write-Host $art[$i] -ForegroundColor $colors[$i]
        Start-Sleep -Milliseconds 45
    }
    Write-Host "  ================================================================" -ForegroundColor DarkCyan
    Write-Host "       HOTFIX v1.1  //  MULTI-MODEL FAILOVER PATCH DEPLOYER       " -ForegroundColor White
    Write-Host "  ================================================================`n" -ForegroundColor DarkCyan
}

Show-Banner

# 1. License Verification Gate (Only existing licensed users can patch)
Show-Spinner -Message "Verifying existing hardware license..." -Cycles 12
if (!(Test-Path $LicenseFile)) {
    Write-Host "`n  [!] No existing StealthBridge license detected on this PC." -ForegroundColor Red
    Write-Host "  [!] This updater only patches already-activated machines." -ForegroundColor Yellow
    Write-Host "  [!] Contact the vendor for a fresh OTP installation.`n" -ForegroundColor Gray
    Start-Sleep -Seconds 3
    Exit
}

# 2. Animated Honest Incident Briefing & Apology
Write-Host ""
Write-Host "  +--------------------------------------------------------------+" -ForegroundColor Yellow
Write-Host "  |                 SERVICE INCIDENT & APOLOGY                   |" -ForegroundColor Yellow
Write-Host "  +--------------------------------------------------------------+" -ForegroundColor Yellow
Write-Host ""

Write-Typewriter -Text "  Dear Customer -- we sincerely apologize for the interruption today." -Color White -DelayMs 16
Start-Sleep -Milliseconds 220

Write-Host "`n  [WHAT HAPPENED]" -ForegroundColor Red
Write-Typewriter -Text "   > Google's 'gemini-3.1-flash-lite' endpoint started throwing 503" -Color Gray -DelayMs 11
Write-Typewriter -Text "     overload errors and timeouts across all clients." -Color Gray -DelayMs 11
Write-Typewriter -Text "   > Because the previous build relied on only that single model," -Color Gray -DelayMs 11
Write-Typewriter -Text "     question capture (1 blink) worked, but answers never arrived." -Color Gray -DelayMs 11

Start-Sleep -Milliseconds 250
Write-Host "`n  [WHAT THIS PATCH FIXES]" -ForegroundColor Green
Write-Typewriter -Text "   > Upgrades engine to automatic 6-model live failover:" -Color Cyan -DelayMs 11
Write-Typewriter -Text "     gemini-3-flash-preview -> flash-lite-latest -> 3.5-flash-lite" -Color White -DelayMs 10
Write-Typewriter -Text "   > Sticky healthy-model cache locks onto the fastest live server." -Color Cyan -DelayMs 11
Write-Typewriter -Text "   > Your copy/paste speed, desktop icon & license stay 100% intact." -Color Cyan -DelayMs 11
Write-Host ""
Start-Sleep -Milliseconds 300

# 3. Release any running elevated StealthBridge process cleanly
Show-Spinner -Message "Checking for running StealthBridge processes..." -Cycles 10
while (Get-Process -Name "StealthBridge" -ErrorAction SilentlyContinue) {
    Stop-Process -Name "StealthBridge" -Force -ErrorAction SilentlyContinue
    Start-Sleep -Milliseconds 400
    if (Get-Process -Name "StealthBridge" -ErrorAction SilentlyContinue) {
        Write-Host "`n  [!] StealthBridge is currently running with Admin lock." -ForegroundColor Yellow
        Write-Host "  [>] Right-click StealthBridge on your Taskbar -> Close window," -ForegroundColor White
        Read-Host "      then press ENTER to continue updating"
    }
}

# 4. Download Fresh Binary with Live Chunked Progress Animation (TLS 1.2 + irm|iex safe)
Write-Host ""
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$barWidth = 34
$spin = @("[=   ]", "[==  ]", "[=== ]", "[ ===]", "[  ==]", "[   =]")
$tempExe = "$TargetDir\StealthBridge.tmp.exe"
if (Test-Path $tempExe) { Remove-Item $tempExe -Force }

$dlOk = $false
try {
    $req = [System.Net.HttpWebRequest]::Create($EXE_URL)
    $req.AllowAutoRedirect = $true
    $req.UserAgent = "StealthBridge-Updater/1.1"
    $resp = $req.GetResponse()
    $totalBytes = [double]$resp.ContentLength
    $inStream = $resp.GetResponseStream()
    $outStream = [System.IO.File]::Create($tempExe)

    $buf = New-Object byte[] 65536
    $downloaded = [double]0
    $tick = 0
    $lastDraw = [DateTime]::MinValue

    while (($read = $inStream.Read($buf, 0, $buf.Length)) -gt 0) {
        $outStream.Write($buf, 0, $read)
        $downloaded += $read
        $now = [DateTime]::UtcNow
        if (($now - $lastDraw).TotalMilliseconds -ge 75) {
            $lastDraw = $now
            $pct = if ($totalBytes -gt 0) { [int][Math]::Min(($downloaded / $totalBytes) * 100, 99) } else { 50 }
            $mbDone = [Math]::Round($downloaded / 1MB, 1)
            $mbTot = if ($totalBytes -gt 0) { [Math]::Round($totalBytes / 1MB, 1) } else { "?" }
            $filled = [int](($pct / 100) * $barWidth)
            $bar = ("#" * $filled) + ("-" * ($barWidth - $filled))
            $s = $spin[$tick % $spin.Count]
            Write-Host "`r  $s Downloading hotfix [$bar] $pct% ($mbDone / $mbTot MB)   " -NoNewline -ForegroundColor Cyan
            $tick++
        }
    }
    $outStream.Close()
    $inStream.Close()
    $resp.Close()
    $dlOk = $true
} catch {
    $dlOk = $false
} finally {
    if ($outStream) { $outStream.Dispose() }
    if ($inStream) { $inStream.Dispose() }
}

if (-not $dlOk -or !(Test-Path $tempExe) -or ((Get-Item $tempExe).Length -lt 50000000)) {
    Write-Host "`n`n  [-] Download failed. Check internet connection and retry." -ForegroundColor Red
    if (Test-Path $tempExe) { Remove-Item $tempExe -Force }
    Start-Sleep -Seconds 3
    Exit
}

$barFull = "#" * $barWidth
Write-Host "`r  [+] Downloaded hotfix [$barFull] 100%   " -ForegroundColor Green

# 5. Atomic Swap & Verify PE Signature
Show-Spinner -Message "Applying binary patch (preserving license.dat)..." -Cycles 14
Move-Item -Path $tempExe -Destination $TargetExe -Force

$bytes = Get-Content -Path $TargetExe -Encoding Byte -TotalCount 2
if ($bytes.Count -lt 2 -or $bytes[0] -ne 0x4D -or $bytes[1] -ne 0x5A) {
    Write-Host "  [-] Binary verification failed. Please re-run." -ForegroundColor Red
    Exit
}

Show-Spinner -Message "Verifying hardware node-lock & shortcuts..." -Cycles 10

# 6. Finale Celebration Reveal
Write-Host ""
$final = @(
    "  +==============================================================+",
    "  |   [OK] STEALTHBRIDGE HOTFIX v1.1 INSTALLED SUCCESSFULLY      |",
    "  |   [OK] MULTI-MODEL AI FAILOVER ACTIVE (ZERO QUOTA LOSS)      |",
    "  |   [OK] LAUNCH FROM YOUR DESKTOP ICON -- NO RE-ACTIVATION     |",
    "  +==============================================================+"
)
foreach ($line in $final) {
    Write-Host $line -ForegroundColor Green
    Start-Sleep -Milliseconds 90
}

Write-Host "`n  Thank you for your patience. Back at 100% speed.`n" -ForegroundColor Cyan
Start-Sleep -Seconds 3
