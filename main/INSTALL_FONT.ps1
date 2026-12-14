param(
    [string]$FontRoot = '',
    [switch]$PauseAtEnd
)
$ErrorActionPreference = 'Stop'

# Tu dong tim thu muc FONT CAD HUY HIEU LEE o thu muc cha cua main
if ([string]::IsNullOrWhiteSpace($FontRoot)) {
    $parent = Split-Path -Parent $PSScriptRoot
    $FontRoot = Join-Path $parent 'FONT CAD HUY HIEU LEE'
}

$winFontSrc = Join-Path $FontRoot '01. FONT TONG HOP_Huy Hieu Lee (window)'
$cadFontSrc = Join-Path $FontRoot '02. FONT CAD_Huy Hieu Lee'

# Kiem tra quyen Administrator
$id = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = New-Object Security.Principal.WindowsPrincipal($id)
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'Can chay voi quyen Administrator (nhap dup INSTALL_FONT.cmd va chon Yes).' -ForegroundColor Red
    if ($PauseAtEnd) { [void](Read-Host 'Nhan Enter de dong') }
    exit 1
}

if (-not (Test-Path -LiteralPath $winFontSrc -PathType Container) -or -not (Test-Path -LiteralPath $cadFontSrc -PathType Container)) {
    Write-Host "Khong tim thay 2 thu muc font trong: $FontRoot" -ForegroundColor Red
    Write-Host "Can co:" -ForegroundColor Yellow
    Write-Host "  - $winFontSrc"
    Write-Host "  - $cadFontSrc"
    if ($PauseAtEnd) { [void](Read-Host 'Nhan Enter de dong') }
    exit 1
}

# Win32 API de Windows nhan font moi ngay lap tuc
Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public static class InPdfFontApi {
    [DllImport("gdi32.dll", CharSet = CharSet.Unicode)]
    public static extern int AddFontResourceW(string lpszFilename);
    [DllImport("user32.dll", CharSet = CharSet.Auto)]
    public static extern IntPtr SendMessageTimeout(IntPtr hWnd, uint Msg, UIntPtr wParam, IntPtr lParam, uint fuFlags, uint uTimeout, out UIntPtr lpdwResult);
}
"@

function Get-AutoCadFontDirs {
    $dirs = New-Object System.Collections.Generic.HashSet[string] ([StringComparer]::OrdinalIgnoreCase)
    foreach ($view in @([Microsoft.Win32.RegistryView]::Registry64, [Microsoft.Win32.RegistryView]::Registry32)) {
        if ($view -eq [Microsoft.Win32.RegistryView]::Registry64 -and -not [Environment]::Is64BitOperatingSystem) { continue }
        $base = [Microsoft.Win32.RegistryKey]::OpenBaseKey([Microsoft.Win32.RegistryHive]::LocalMachine, $view)
        try {
            $root = $base.OpenSubKey('SOFTWARE\Autodesk\AutoCAD')
            if (-not $root) { continue }
            try {
                foreach ($rel in $root.GetSubKeyNames()) {
                    $rk = $root.OpenSubKey($rel)
                    if (-not $rk) { continue }
                    try {
                        foreach ($prod in $rk.GetSubKeyNames()) {
                            if ($prod -notmatch '^ACAD-') { continue }
                            $pk = $rk.OpenSubKey($prod)
                            if (-not $pk) { continue }
                            try {
                                foreach ($field in @('AcadLocation','Location','InstallLocation')) {
                                    $loc = [string]$pk.GetValue($field)
                                    if ([string]::IsNullOrWhiteSpace($loc)) { continue }
                                    $loc = [Environment]::ExpandEnvironmentVariables($loc).Trim('"')
                                    $fdir = Join-Path $loc 'Fonts'
                                    if (Test-Path -LiteralPath $fdir -PathType Container) {
                                        [void]$dirs.Add($fdir)
                                        break
                                    }
                                }
                            } finally { $pk.Dispose() }
                        }
                    } finally { $rk.Dispose() }
                }
            } finally { $root.Dispose() }
        } finally { $base.Dispose() }
    }
    @($dirs)
}

try {
    Write-Host '============================================================' -ForegroundColor Cyan
    Write-Host '  CAI DAT FONT CHO WINDOWS & AUTOCAD (BO FONT HUY HIEU LEE)' -ForegroundColor Cyan
    Write-Host '============================================================' -ForegroundColor Cyan

    # ------------------------------------------------------------------
    # 1. Cai font Windows (.ttf, .otf, .ttc, .fon) tu ca 2 thu muc
    # ------------------------------------------------------------------
    $sysFontsDir = Join-Path $env:WINDIR 'Fonts'
    $regFontsPath = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts'
    $winExts = @('.ttf', '.otf', '.ttc', '.fon')

    $winFiles = @()
    $winFiles += Get-ChildItem -LiteralPath $winFontSrc -File | Where-Object { $winExts -contains $_.Extension.ToLowerInvariant() }
    $winFiles += Get-ChildItem -LiteralPath $cadFontSrc -File | Where-Object { $winExts -contains $_.Extension.ToLowerInvariant() }

    # Loai trung ten file (uu tien thu muc 01)
    $seen = @{}
    $uniqueWinFiles = @()
    foreach ($f in $winFiles) {
        $k = $f.Name.ToLowerInvariant()
        if (-not $seen.ContainsKey($k)) {
            $seen[$k] = $true
            $uniqueWinFiles += $f
        }
    }

    Write-Host "`n[1/3] Dang cai font Windows (.TTF/.FON) vao $sysFontsDir ..." -ForegroundColor Yellow
    $winInstalled = 0
    $winSkipped = 0
    $winFailed = 0
    foreach ($f in $uniqueWinFiles) {
        $dest = Join-Path $sysFontsDir $f.Name
        if (Test-Path -LiteralPath $dest -PathType Leaf) {
            $winSkipped++
            continue
        }
        try {
            Copy-Item -LiteralPath $f.FullName -Destination $dest -Force
            $ext = $f.Extension.ToLowerInvariant()
            $suffix = if ($ext -eq '.fon') { '' } elseif ($ext -eq '.otf') { ' (OpenType)' } else { ' (TrueType)' }
            $regName = $f.BaseName + $suffix
            Set-ItemProperty -Path $regFontsPath -Name $regName -Value $f.Name -Type String -ErrorAction SilentlyContinue
            [void][InPdfFontApi]::AddFontResourceW($dest)
            $winInstalled++
        } catch {
            $winFailed++
        }
    }

    if ($winInstalled -gt 0) {
        $res = [UIntPtr]::Zero
        [void][InPdfFontApi]::SendMessageTimeout([IntPtr]0xFFFF, 0x001D, [UIntPtr]::Zero, [IntPtr]::Zero, 2, 2000, [ref]$res)
    }
    Write-Host ("  -> Da cai moi: {0} | Da co san: {1} | Bo qua/loi: {2}" -f $winInstalled, $winSkipped, $winFailed) -ForegroundColor Green

    # ------------------------------------------------------------------
    # 2. Copy font AutoCAD (.shx, .pfb, .pfm) vao thu muc Fonts cua CAD
    # ------------------------------------------------------------------
    $cadExts = @('.shx', '.pfb', '.pfm')
    $cadFiles = @(Get-ChildItem -LiteralPath $cadFontSrc -File | Where-Object { $cadExts -contains $_.Extension.ToLowerInvariant() })
    $acadFontDirs = @(Get-AutoCadFontDirs)

    Write-Host "`n[2/3] Dang copy font AutoCAD (.SHX/.PFB/.PFM) vao thu muc Fonts cua AutoCAD..." -ForegroundColor Yellow
    if ($acadFontDirs.Count -eq 0) {
        Write-Host '  -> Khong tim thay thu muc AutoCAD tu Registry. Se chi dang ky Support Path cho INPDF.lsp.' -ForegroundColor DarkYellow
    } else {
        foreach ($dir in $acadFontDirs) {
            $cNew = 0; $cSkip = 0; $cErr = 0
            foreach ($f in $cadFiles) {
                $dest = Join-Path $dir $f.Name
                if (Test-Path -LiteralPath $dest -PathType Leaf) {
                    $cSkip++
                    continue
                }
                try {
                    Copy-Item -LiteralPath $f.FullName -Destination $dest -Force
                    $cNew++
                } catch {
                    $cErr++
                }
            }
            Write-Host ("  -> {0} : moi={1}, da co={2}, loi={3}" -f $dir, $cNew, $cSkip, $cErr) -ForegroundColor Green
        }
    }

    # ------------------------------------------------------------------
    # 3. Luu duong dan thu muc font SHX de INPDF.lsp tu them vao Support Path
    # ------------------------------------------------------------------
    Write-Host "`n[3/3] Dang ky thu muc font CAD cho INPDF.lsp..." -ForegroundColor Yellow
    $inpdfReg = 'HKCU:\Software\INPDF_FREE'
    if (-not (Test-Path -LiteralPath $inpdfReg)) {
        New-Item -Path $inpdfReg -Force | Out-Null
    }
    Set-ItemProperty -Path $inpdfReg -Name 'fontdir_shx' -Value $cadFontSrc -Type String
    Write-Host "  -> Da luu fontdir_shx = $cadFontSrc" -ForegroundColor Green

    Write-Host "`nHOAN TAT! Hay dong va mo lai AutoCAD de nhan day du font moi." -ForegroundColor Cyan
} catch {
    Write-Host ('LOI: ' + $_.Exception.Message) -ForegroundColor Red
    if ($PauseAtEnd) { [void](Read-Host 'Nhan Enter de dong') }
    exit 1
}

if ($PauseAtEnd) { [void](Read-Host 'Nhan Enter de dong') }
exit 0

