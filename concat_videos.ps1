param([Parameter(ValueFromRemainingArguments=$true)] [string[]]$Inputs)

# Losslessly concatenate multiple videos into one.
# Usage 1: drag video files onto "拼接视频.bat" icon
# Usage 2: double-click "拼接视频.bat", pick files in the dialog
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ffmpeg = Join-Path $scriptDir 'ffmpeg_bin\ffmpeg.exe'
if (-not (Test-Path -LiteralPath $ffmpeg)) {
    Write-Host "[ERROR] ffmpeg not found: $ffmpeg" -ForegroundColor Red
    Read-Host "Press Enter to exit"; exit 1
}

$videoExt = '.mkv','.mp4','.mov','.flv','.avi','.ts','.wmv','.webm'

# ---- Get file list: dragged args first, otherwise show dialog ----
if ($Inputs -and $Inputs.Count -gt 0) {
    $files = @($Inputs | Where-Object { Test-Path -LiteralPath $_ } |
        Where-Object { $videoExt -contains ([IO.Path]::GetExtension($_).ToLower()) })
    if ($files.Count -eq 0) { Write-Host "[ERROR] No recognizable video in dropped files." -ForegroundColor Red; Read-Host "Press Enter to exit"; exit 1 }
} else {
    $dlg = New-Object System.Windows.Forms.OpenFileDialog
    $dlg.Title = 'Select multiple videos (hold Ctrl / Shift)'
    $dlg.Filter = 'Video|*.mkv;*.mp4;*.mov;*.flv;*.avi;*.ts;*.wmv;*.webm|All files|*.*'
    $dlg.Multiselect = $true
    if ($dlg.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { Write-Host "Cancelled."; exit 0 }
    $files = @($dlg.FileNames)
}

# ---- Natural sort by filename (P2 < P10) ----
$files = @($files | Sort-Object { [regex]::Replace([IO.Path]::GetFileName($_), '\d+', { $args[0].Value.PadLeft(10,'0') }) })

Write-Host "Merge order:" -ForegroundColor Cyan
$i = 0
foreach ($f in $files) { $i++; Write-Host ("  [{0}] {1}" -f $i, (Split-Path -Leaf $f)) }
if ($files.Count -lt 2) { Write-Host "[ERROR] Need at least 2 videos." -ForegroundColor Red; Read-Host "Press Enter to exit"; exit 1 }

# ---- Build concat list as UTF-8 WITHOUT BOM (ffmpeg requires no BOM) ----
$listFile = Join-Path $env:TEMP ("concat_{0}.txt" -f (Get-Random))
$lines = foreach ($f in $files) { "file '" + ((Resolve-Path -LiteralPath $f).Path -replace "'", "'\''") + "'" }
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllLines($listFile, $lines, $utf8NoBom)

# ---- Output to first file's folder ----
$outDir = Split-Path -Parent (Resolve-Path -LiteralPath $files[0]).Path
$out = Join-Path $outDir ('merged_' + (Get-Date -Format 'yyyyMMdd_HHmmss') + '.mkv')

Write-Host "`nConcatenating (lossless) -> $out" -ForegroundColor Yellow
& $ffmpeg -f concat -safe 0 -i $listFile -c copy $out -y -loglevel error
if ($LASTEXITCODE -ne 0) {
    Write-Host "Lossless failed (codecs differ), re-encoding (slower)..." -ForegroundColor Yellow
    & $ffmpeg -f concat -safe 0 -i $listFile -c:v libx264 -crf 18 -preset veryfast -c:a aac $out -y -loglevel error
}
Remove-Item -LiteralPath $listFile -ErrorAction SilentlyContinue

if ($LASTEXITCODE -eq 0) { Write-Host "`n[OK] Output: $out" -ForegroundColor Green }
else { Write-Host "`n[FAILED] Concatenation failed." -ForegroundColor Red }
Read-Host "Press Enter to close"
