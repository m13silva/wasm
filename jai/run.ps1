param(
    [Parameter(Mandatory=$true)][string]$Artifacts,
    [string]$Jai = 'C:/dev/jai/bin/jai.exe'
)
$ErrorActionPreference = 'Stop'
$Artifacts = (Resolve-Path -LiteralPath $Artifacts).Path
$Jai = (Get-Command $Jai -ErrorAction Stop).Source
$jaiRoot = Split-Path -Parent (Split-Path -Parent $Jai)
Push-Location $PSScriptRoot
try {
    New-Item -ItemType Directory -Force -Path out,inputs | Out-Null
    if (Test-Path -LiteralPath out/test.ok) { Remove-Item -LiteralPath out/test.ok }
    # Only generated local destinations. C/C++ compilation happened in Actions.
    Copy-Item -LiteralPath "$Artifacts/lib/libbox2d.a" -Destination out/box2d.so
    Copy-Item -LiteralPath "$Artifacts/lib/libjai_abi.a" -Destination out/jai_abi.so
    Copy-Item -LiteralPath "$Artifacts/lib/libjai_support.a" -Destination inputs/libjai_support.a
    Copy-Item -LiteralPath "$Artifacts/lib/libjai_sjlj.a" -Destination inputs/libjai_sjlj.a
    Copy-Item -LiteralPath "$Artifacts/lib/libjai_freetype_test.a" -Destination inputs/libjai_freetype_test.a
    Copy-Item -LiteralPath "$Artifacts/lib/libfreetype.a" -Destination inputs/libfreetype.a
    New-Item -ItemType Directory -Force -Path inputs/assets | Out-Null
    Copy-Item -LiteralPath "$Artifacts/assets/LatoLatin-Regular.ttf" -Destination inputs/assets/LatoLatin-Regular.ttf
    Copy-Item -LiteralPath "$jaiRoot/examples/wasm/walloc.o" -Destination inputs/walloc.o
    & $Jai build.jai -no_cwd -no_color
    if ($LASTEXITCODE -ne 0) { throw 'Jai compilation/link failed' }
    & node test.mjs
    if ($LASTEXITCODE -ne 0) { throw 'The Jai WASM executable failed' }
} finally {
    Pop-Location
}
