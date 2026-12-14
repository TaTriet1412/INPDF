param([ValidateSet('Install','Remove')][string]$Action='Install',[switch]$PauseAtEnd)
$ErrorActionPreference='Stop'
$script:Owner='LISPHUB-INPDF-COMM-20261122'
$programRoot=if ($env:ProgramW6432) {$env:ProgramW6432} else {$env:ProgramFiles}
$script:Root=Join-Path $programRoot 'LISPHUB\INPDF'
$script:AppKey='LISPHUB_INPDF'

function Open-InstallBase([string]$Arch) {
    $view=if ($Arch -eq 'x64') { [Microsoft.Win32.RegistryView]::Registry64 } else { [Microsoft.Win32.RegistryView]::Registry32 }
    [Microsoft.Win32.RegistryKey]::OpenBaseKey([Microsoft.Win32.RegistryHive]::LocalMachine,$view)
}
function Get-Snapshot($Key) {
    $values=@(); $children=@()
    foreach ($name in $Key.GetValueNames()) {
        $values+=@{Name=$name;Kind=[string]$Key.GetValueKind($name);Value=$Key.GetValue($name,$null,[Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)}
    }
    foreach ($name in $Key.GetSubKeyNames()) {
        $child=$Key.OpenSubKey($name)
        try { $children+=@{Name=$name;Tree=(Get-Snapshot $child)} } finally { $child.Dispose() }
    }
    @{Values=$values;Children=$children}
}
function Set-Snapshot($Key,$Tree) {
    foreach ($v in $Tree.Values) {
        $kind=[Microsoft.Win32.RegistryValueKind][Enum]::Parse([Microsoft.Win32.RegistryValueKind],$v.Kind)
        $Key.SetValue([string]$v.Name,$v.Value,$kind)
    }
    foreach ($child in $Tree.Children) {
        $k=$Key.CreateSubKey([string]$child.Name)
        try { Set-Snapshot $k $child.Tree } finally { $k.Dispose() }
    }
}
function Get-InstallHash([string]$Text) {
    $hash=[Security.Cryptography.SHA256]::Create()
    try { ([BitConverter]::ToString($hash.ComputeHash([Text.Encoding]::UTF8.GetBytes($Text)))).Replace('-','').Substring(0,20) }
    finally { $hash.Dispose() }
}
function Get-PeArch([string]$File) {
    $stream=[IO.File]::OpenRead($File); $reader=New-Object IO.BinaryReader($stream)
    try {
        if ($reader.ReadUInt16() -ne 0x5A4D) { return 'unknown' }
        $stream.Position=0x3C; $offset=$reader.ReadInt32()
        $stream.Position=$offset
        if ($reader.ReadUInt32() -ne 0x4550) { return 'unknown' }
        switch ($reader.ReadUInt16()) { 0x8664 { return 'x64' }; 0x14C { return 'x86' }; default { return 'unknown' } }
    } finally { $reader.Dispose(); $stream.Dispose() }
}
function Get-Runtime([string]$Directory,[int]$Year) {
    if ($Year -lt 2025) { return 'framework' }
    $module=Join-Path $Directory 'AcMgd.dll'
    if (-not (Test-Path -LiteralPath $module -PathType Leaf)) { return 'unknown' }
    $text=[Text.Encoding]::ASCII.GetString([IO.File]::ReadAllBytes($module))
    if ($text.Contains('.NETCoreApp,Version=v10.0')) { return 'net10' }
    if ($text.Contains('.NETCoreApp,Version=v8.0')) { return 'net8' }
    return 'unknown'
}
function Get-CadTargets($Manifest) {
    $years=@{'R17.0'=2007;'R17.1'=2008;'R17.2'=2009;'R18.0'=2010;'R18.1'=2011;'R18.2'=2012;'R19.0'=2013;'R19.1'=2014;'R20.0'=2015;'R20.1'=2016;'R21.0'=2017;'R22.0'=2018;'R23.0'=2019;'R23.1'=2020;'R24.0'=2021;'R24.1'=2022;'R24.2'=2023;'R24.3'=2024;'R25.0'=2025;'R25.1'=2026;'R26.0'=2027}
    $result=@();$seen=@{}
    foreach ($view in @([Microsoft.Win32.RegistryView]::Registry64,[Microsoft.Win32.RegistryView]::Registry32)) {
        if ($view -eq [Microsoft.Win32.RegistryView]::Registry64 -and -not [Environment]::Is64BitOperatingSystem) { continue }
        $base=[Microsoft.Win32.RegistryKey]::OpenBaseKey([Microsoft.Win32.RegistryHive]::LocalMachine,$view)
        try {
            $rootKey=$base.OpenSubKey('SOFTWARE\Autodesk\AutoCAD')
            if (-not $rootKey) { continue }
            try {
                foreach ($release in $rootKey.GetSubKeyNames()) {
                    if (-not $years.ContainsKey($release)) { continue }
                    $rk=$rootKey.OpenSubKey($release)
                    try {
                        foreach ($product in $rk.GetSubKeyNames()) {
                            if ($product -notmatch '^ACAD-') { continue }
                            $pk=$rk.OpenSubKey($product)
                            try {
                                $exe=$null
                                foreach ($field in @('AcadLocation','Location','InstallLocation')) {
                                    $location=[string]$pk.GetValue($field)
                                    if ([string]::IsNullOrWhiteSpace($location)) { continue }
                                    $location=[Environment]::ExpandEnvironmentVariables($location).Trim('"')
                                    $candidate=Join-Path $location 'acad.exe'
                                    if (Test-Path -LiteralPath $candidate -PathType Leaf) { $exe=$candidate;break }
                                }
                                if (-not $exe) { continue }
                                $arch=Get-PeArch $exe
                                $expected=if ($view -eq [Microsoft.Win32.RegistryView]::Registry64) {'x64'} else {'x86'}
                                if ($arch -ne $expected) { continue }
                                $year=[int]$years[$release];$dir=Split-Path $exe
                                $runtime=Get-Runtime $dir $year
                                $match=@($Manifest.Targets | Where-Object {$_.Year -eq $year -and $_.Arch -eq $arch -and $_.Runtime -eq $runtime})
                                $subPath="SOFTWARE\Autodesk\AutoCAD\$release\$product"
                                $id=Get-InstallHash "$arch|$subPath"
                                if ($seen.ContainsKey($id)) { continue };$seen[$id]=$true
                                $name=[string]$pk.GetValue('ProductName')
                                if (-not $name) { $name="AutoCAD $year" }
                                $result+=[PSCustomObject]@{Id=$id;Year=$year;Arch=$arch;Release=$release;Product=$product;Name=$name;Path=$dir;SubPath=$subPath;Runtime=$runtime;Payload=$(if ($match.Count -eq 1) {$match[0].Payload} else {''});Label="$name | $year | $arch | $runtime | $product"}
                            } finally { $pk.Dispose() }
                        }
                    } finally { $rk.Dispose() }
                }
            } finally { $rootKey.Dispose() }
        } finally { $base.Dispose() }
    }
    @($result | Sort-Object Year,Arch,Product)
}
function Install-One($Target,$Manifest) {
    $source=Join-Path $PSScriptRoot $Target.Payload
    $file=@($Manifest.Files | Where-Object {$_.Path -eq $Target.Payload})
    if ($file.Count -ne 1 -or -not (Test-Path -LiteralPath $source -PathType Leaf)) { throw 'Thieu DLL. Giai nen toan bo ZIP.' }
    if ((Get-FileHash -LiteralPath $source -Algorithm SHA256).Hash -ne $file[0].SHA256) { throw 'DLL nguon khong dung SHA256.' }
    $productDir=Join-Path $script:Root "Installed\$($Target.Id)"
    $versionDir=Join-Path $productDir ('Versions\'+[guid]::NewGuid().ToString('N'))
    $backupDir=Join-Path $script:Root ('Backups\'+[guid]::NewGuid().ToString('N'))
    $appPath=$Target.SubPath+'\Applications\'+$script:AppKey
    $base=Open-InstallBase $Target.Arch
    $old=$null;$touched=$false;$committed=$false
    $record=Join-Path $productDir 'Installed.json';$oldRecord=$null
    try {
        $apps=$base.OpenSubKey($Target.SubPath+'\Applications')
        if ($apps) {
            try {
                foreach ($name in $apps.GetSubKeyNames()) {
                    if ($name -eq $script:AppKey) {continue}
                    $other=$apps.OpenSubKey($name)
                    try {
                        $otherLoader=[string]$other.GetValue('LOADER')
                        if ($otherLoader -match '(?i)InPdf(?:Plugin|_)') {
                            throw "Phat hien bo tu nap INPDF khac: $name. Go bo nap do truoc de tranh nap hai lan."
                        }
                    } finally {$other.Dispose()}
                }
            } finally {$apps.Dispose()}
        }
        $key=$base.OpenSubKey($appPath)
        if ($key) {
            try {
                if ([string]$key.GetValue('InPdfInstallerId') -ne $script:Owner) { throw 'Registry key cung ten thuoc bo cai khac; dung lai de tranh ghi de.' }
                $old=Get-Snapshot $key
            } finally { $key.Dispose() }
        }
        if (Test-Path -LiteralPath $record) { $oldRecord=[IO.File]::ReadAllText($record) }
        New-Item -ItemType Directory -Path $versionDir -Force | Out-Null
        New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
        $loader=Join-Path $versionDir 'InPdfPlugin.dll'
        Copy-Item -LiteralPath $source -Destination $loader
        Unblock-File -LiteralPath $loader
        if ((Get-FileHash -LiteralPath $loader -Algorithm SHA256).Hash -ne $file[0].SHA256) { throw 'DLL da copy khong dung SHA256.' }
        @{Registry=$old;Record=$oldRecord;SubPath=$appPath;Arch=$Target.Arch} | ConvertTo-Json -Depth 30 | Set-Content -LiteralPath (Join-Path $backupDir 'Before.json') -Encoding UTF8
        $touched=$true
        $key=$base.CreateSubKey($appPath)
        try {
            $key.SetValue('DESCRIPTION','INPDF - Batch PDF Printer (Licensed)',[Microsoft.Win32.RegistryValueKind]::String)
            $key.SetValue('LOADCTRLS',14,[Microsoft.Win32.RegistryValueKind]::DWord)
            $key.SetValue('LOADER',$loader,[Microsoft.Win32.RegistryValueKind]::String)
            $key.SetValue('MANAGED',1,[Microsoft.Win32.RegistryValueKind]::DWord)
            $key.SetValue('InPdfInstallerId',$script:Owner,[Microsoft.Win32.RegistryValueKind]::String)
            $commands=$key.CreateSubKey('Commands')
            try {$commands.SetValue('INPDF','INPDF',[Microsoft.Win32.RegistryValueKind]::String); $commands.SetValue('INPDF_KEY','INPDF_KEY',[Microsoft.Win32.RegistryValueKind]::String)} finally {$commands.Dispose()}
        } finally {$key.Dispose()}
        $info=@{Owner=$script:Owner;Id=$Target.Id;Year=$Target.Year;Arch=$Target.Arch;SubPath=$appPath;Label=$Target.Label;Loader=$loader;Backup=$backupDir}
        $tempRecord=Join-Path $productDir 'Installed.tmp.json'
        $info | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $tempRecord -Encoding UTF8
        Move-Item -LiteralPath $tempRecord -Destination $record -Force
        $committed=$true
        Write-Host "DA CAI: $($Target.Label)" -ForegroundColor Green
    } catch {
        $reason=$_
        if (-not $committed) {
            try {
                if ($touched) {
                    $base.DeleteSubKeyTree($appPath,$false)
                    if ($old) {$key=$base.CreateSubKey($appPath);try {Set-Snapshot $key $old} finally {$key.Dispose()}}
                }
                if (Test-Path -LiteralPath $versionDir) {Remove-Item -LiteralPath $versionDir -Recurse -Force}
            } catch {Write-Host "Hoan tac chua day du. Ban sao luu: $backupDir" -ForegroundColor Red}
        }
        throw $reason
    } finally {$base.Dispose()}
}
function Get-Installed {
    $dir=Join-Path $script:Root 'Installed'
    if (-not (Test-Path -LiteralPath $dir)) {return @()}
    $result=@()
    foreach ($file in Get-ChildItem -LiteralPath $dir -Filter Installed.json -Recurse -File) {
        $record=Get-Content -LiteralPath $file.FullName -Raw | ConvertFrom-Json
        if ($record.Owner -eq $script:Owner) {$record | Add-Member -NotePropertyName RecordPath -NotePropertyValue $file.FullName;$result+=$record}
    }
    @($result | Sort-Object Year,Arch,Label)
}
function Remove-One($Target) {
    $base=Open-InstallBase $Target.Arch
    $backup=Join-Path $script:Root ('Backups\Remove_'+[guid]::NewGuid().ToString('N'))
    $snapshot=$null;$removed=$false;$payloadMoved=$false
    $productDir=Split-Path $Target.RecordPath
    try {
        $key=$base.OpenSubKey([string]$Target.SubPath)
        if ($key) {
            try {
                if ([string]$key.GetValue('InPdfInstallerId') -ne $script:Owner -or [string]$key.GetValue('LOADER') -ne [string]$Target.Loader) {throw 'Registry da thay doi; khong go tu dong.'}
                $snapshot=Get-Snapshot $key
            } finally {$key.Dispose()}
        }
        New-Item -ItemType Directory -Path $backup -Force | Out-Null
        @{Registry=$snapshot;Record=$Target;SubPath=$Target.SubPath;Arch=$Target.Arch} | ConvertTo-Json -Depth 30 | Set-Content -LiteralPath (Join-Path $backup 'Before.json') -Encoding UTF8
        if ($snapshot) {$base.DeleteSubKeyTree([string]$Target.SubPath,$false);$removed=$true}
        Move-Item -LiteralPath $Target.RecordPath -Destination (Join-Path $backup 'Installed.json')
        if (Test-Path -LiteralPath $productDir) {
            Move-Item -LiteralPath $productDir -Destination (Join-Path $backup 'Payload')
            $payloadMoved=$true
        }
        Write-Host "DA GO TU NAP: $($Target.Label)" -ForegroundColor Green
        Write-Host 'Da go tu nap va chuyen DLL vao ban sao luu; giu du lieu tuy chon/ban quyen.'
    } catch {
        if ($payloadMoved) {Move-Item -LiteralPath (Join-Path $backup 'Payload') -Destination $productDir}
        if (-not (Test-Path -LiteralPath $Target.RecordPath) -and (Test-Path -LiteralPath (Join-Path $backup 'Installed.json'))) {Move-Item -LiteralPath (Join-Path $backup 'Installed.json') -Destination $Target.RecordPath}
        if ($removed -and $snapshot) {$key=$base.CreateSubKey([string]$Target.SubPath);try {Set-Snapshot $key $snapshot} finally {$key.Dispose()}}
        throw
    } finally {$base.Dispose()}
}

try {
    $identity=[Security.Principal.WindowsIdentity]::GetCurrent()
    $principal=New-Object Security.Principal.WindowsPrincipal($identity)
    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {throw 'Hay chay INSTALL.cmd/UNINSTALL.cmd va chap nhan UAC.'}
    if ($PSVersionTable.PSVersion.Major -lt 5) {throw 'Bo cai can Windows PowerShell 5.1 tro len.'}
    if (@(Get-Process -Name acad,acadlt -ErrorAction SilentlyContinue).Count -gt 0) {throw 'Dong tat ca cua so CAD roi chay lai.'}
    Write-Host "INPDF 2007-2027 (Ban quyen theo may) - $Action" -ForegroundColor Cyan
    Write-Host 'Dang ky tu nap theo dung ban CAD ban chon, cho cac tai khoan Windows tren may nay.'
    Write-Host 'Cai dat INPDF (2007-2027).'
    if ($Action -eq 'Install') {
        $manifest=Get-Content -LiteralPath (Join-Path $PSScriptRoot 'Manifest.json') -Raw | ConvertFrom-Json
        $targets=@(Get-CadTargets $manifest)
    } else {$targets=@(Get-Installed)}
    if ($targets.Count -eq 0) {throw 'Khong tim thay ban CAD/ban INPDF phu hop (ho tro AutoCAD 2007-2027).'}
    for ($i=0;$i -lt $targets.Count;$i++) {
        $status=if ($Action -eq 'Install' -and -not $targets[$i].Payload) {' [CHUA NHAN DIEN RUNTIME/KHONG HO TRO]'} else {''}
        Write-Host ('[{0}] {1}{2}' -f ($i+1),$targets[$i].Label,$status)
        if ($Action -eq 'Install') {Write-Host ('    '+$targets[$i].Path)}
    }
    while ($true) {
        $inputText=Read-Host 'Nhap so (vd 1 hoac 1,3), Q de thoat'
        if ($inputText -match '^\s*[qQ]\s*$') {exit 0}
        $parts=@($inputText -split '[,;\s]+' | Where-Object {$_ -ne ''})
        $selected=@();$valid=$parts.Count -gt 0
        foreach ($part in $parts) {
            $number=0
            if (-not [int]::TryParse($part,[ref]$number) -or $number -lt 1 -or $number -gt $targets.Count) {$valid=$false;break}
            $target=$targets[$number-1]
            if ($Action -eq 'Install' -and -not $target.Payload) {$valid=$false;break}
            if ($selected.Id -notcontains $target.Id) {$selected+=$target}
        }
        if ($valid) {break}
        Write-Host 'Lua chon khong hop le. Chua thay doi gi.' -ForegroundColor Yellow
    }
    foreach ($target in $selected) {
        if ($Action -eq 'Install') {Install-One $target $manifest} else {Remove-One $target}
    }
    if ($Action -eq 'Install') {Write-Host 'Xong. Mo AutoCAD da chon (2007-2027), go INPDF de su dung. Go INPDF_KEY de nhap key khi can.' -ForegroundColor Green}
} catch {
    Write-Host ('LOI: '+$_.Exception.Message) -ForegroundColor Red
    Write-Host 'Neu da cai thanh cong mot so ban truoc loi, cac ban do van duoc giu.'
    exit 1
} finally {
    if ($PauseAtEnd) {[void](Read-Host 'Nhan Enter de dong cua so')}
}
