param([string]$root = '')
$ErrorActionPreference = 'Stop'
if (-not $root) { $root = (Get-Location).Path }
$enc = New-Object System.Text.UTF8Encoding($false)
$src = Join-Path $root 'src'

function Read-Text([string]$path) {
    $t = [System.IO.File]::ReadAllText($path, [System.Text.Encoding]::UTF8)
    return $t.Replace("`r`n", "`n")
}

function Write-Text([string]$path, [string]$text) {
    $dir = Split-Path -Parent $path
    if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
    [System.IO.File]::WriteAllText($path, $text, $enc)
}

function Prefix-Lines([string]$text, [string]$prefix) {
    return (($text -split "`n" | ForEach-Object { $prefix + $_ }) -join "`n")
}

function Replace-First([string]$text, [string]$needle, [string]$replacement) {
    $i = $text.IndexOf($needle, [System.StringComparison]::Ordinal)
    if ($i -lt 0) { throw "marker not found: $needle" }
    return $text.Substring(0, $i) + $replacement + $text.Substring($i + $needle.Length)
}

function Bundle-UI([string]$guiPath, [string]$name, [string]$outName, [string]$destRoot) {
    $assetPath = Join-Path $guiPath 'assets'
    $componentPath = Join-Path $guiPath 'components'
    $libraryPath = Join-Path $guiPath 'libraries'
    $overlayPath = Join-Path $guiPath 'overlays'

    if (Test-Path -LiteralPath $assetPath) {
        $assetDest = Join-Path $destRoot ("assets\" + $outName)
        if (-not (Test-Path -LiteralPath $assetDest)) { New-Item -ItemType Directory -Force -Path $assetDest | Out-Null }
        Get-ChildItem -LiteralPath $assetPath -File | ForEach-Object {
            Copy-Item -LiteralPath $_.FullName -Destination (Join-Path $assetDest $_.Name) -Force
        }
    }

    $libraries = @()
    if (Test-Path -LiteralPath $libraryPath) {
        foreach ($f in Get-ChildItem -LiteralPath $libraryPath -File) {
            $libraries += [pscustomobject]@{ name = $f.Name.Substring(0, $f.Name.Length - 4); data = Read-Text $f.FullName }
        }
    }
    $libraries = @($libraries | Sort-Object -Property @{ Expression = { $_.name } })

    $overlays = @()
    if (Test-Path -LiteralPath $overlayPath) {
        foreach ($f in Get-ChildItem -LiteralPath $overlayPath -File) {
            $overlays += [pscustomobject]@{ name = $f.Name.Substring(0, $f.Name.Length - 4); data = Read-Text $f.FullName }
        }
    }
    $overlays = @($overlays | Sort-Object -Property @{ Expression = { $_.name } } -Descending)

    $components = @()
    if (Test-Path -LiteralPath $componentPath) {
        foreach ($f in Get-ChildItem -LiteralPath $componentPath -File) {
            $data = Prefix-Lines (Read-Text $f.FullName) "`t`t"
            $components += [pscustomobject]@{ name = $f.Name.Substring(0, $f.Name.Length - 4); data = $data }
        }
    }
    $components = @($components | Sort-Object -Property @{ Expression = { $_.name } })

    $initData = Read-Text (Join-Path $guiPath 'init.lua')
    $baseData = Read-Text (Join-Path $guiPath 'base.lua')

    $overlayText = ($overlays | ForEach-Object {
        "run(function()`n" + (Prefix-Lines $_.data "`t") + "`nend)"
    }) -join "`n`n"
    $initData = Replace-First $initData '--Overlays' $overlayText
    $initData = Prefix-Lines $initData "`t"

    $libraryText = (($libraries | ForEach-Object { $_.data }) -join "`n`n")
    $libraryText += "`n`nlarp.Libraries = {`n"
    $libraryText += (($libraries | ForEach-Object { "`t" + $_.name + " = " + $_.name + "," }) -join "`n")
    $libraryText += "`n}"
    $baseData = Replace-First $baseData '--Libraries' $libraryText

    $componentText = "components = {`n"
    $componentText += (($components | ForEach-Object {
        "`t" + $_.name + " = function(props, children, api)`n" + $_.data + "`n`tend,"
    }) -join "`n")
    $componentText += "`n}"
    $baseData = Replace-First $baseData '--Components' $componentText

    $baseData = Replace-First $baseData '--Init' $initData

    Write-Text (Join-Path $destRoot ("guis\" + $outName + ".lua")) $baseData
    Write-Output ("built guis\" + $outName + ".lua")
}

function Bundle-Game([string]$productPath, [string]$name, [string]$destRoot) {
    $gameName = ($name -split ' - ')[0]
    if ($name.EndsWith('.lua')) {
        Write-Text (Join-Path $destRoot ("games\" + $gameName + ".lua")) (Read-Text $productPath)
        Write-Output ("built games\" + $gameName + ".lua")
        return
    }

    $baseData = Read-Text (Join-Path $productPath 'base.lua')
    $append = @('')
    foreach ($category in 'Combat','Blatant','Render','Utility','World','Inventory','Legit') {
        $catPath = Join-Path $productPath $category
        if (Test-Path -LiteralPath $catPath) {
            $files = @(Get-ChildItem -LiteralPath $catPath -File | Where-Object { $_.Name -notlike '*- dev*' } | Sort-Object -Property Name)
            foreach ($f in $files) {
                $data = Read-Text $f.FullName
                if (-not $data.Contains('run(')) {
                    $append += "run(function()`n" + (Prefix-Lines $data "`t") + "`nend)"
                } else {
                    $append += $data
                }
            }
        }
    }
    $out = $baseData + ($append -join "`n`n")
    Write-Text (Join-Path $destRoot ("games\" + $gameName + ".lua")) $out
    Write-Output ("built games\" + $gameName + ".lua")
}

$guiRoot = Join-Path $src 'guis'
foreach ($guiDir in Get-ChildItem -LiteralPath $guiRoot -Directory) {
    Bundle-UI $guiDir.FullName $guiDir.Name 'larp2' $root
}

$gamesRoot = Join-Path $src 'games'
foreach ($entry in Get-ChildItem -LiteralPath $gamesRoot) {
    if ($entry.PSIsContainer -and $entry.Name -notmatch ' - ') {
        foreach ($sub in Get-ChildItem -LiteralPath $entry.FullName) {
            Bundle-Game $sub.FullName $sub.Name $root
        }
    } elseif ($entry.PSIsContainer) {
        Bundle-Game $entry.FullName $entry.Name $root
    } else {
        Bundle-Game $entry.FullName $entry.Name $root
    }
}

$libSrc = Join-Path $src 'libraries'
$libDest = Join-Path $root 'libraries'
if (-not (Test-Path -LiteralPath $libDest)) { New-Item -ItemType Directory -Force -Path $libDest | Out-Null }
foreach ($f in Get-ChildItem -LiteralPath $libSrc -File) {
    Copy-Item -LiteralPath $f.FullName -Destination (Join-Path $libDest $f.Name) -Force
}
Write-Output 'bundle complete'
