$ErrorActionPreference = 'Stop'
$Root = $PSScriptRoot
$KeyStore = Join-Path $Root 'app/src/main/java/inc/fun/joyride/GeminiApiKeyStore.kt'
if (Test-Path $KeyStore) {
    Write-Host 'Gemini migration is already applied.'
    exit 0
}

git -C $Root submodule update --init --depth 1 upstream
if ($LASTEXITCODE -ne 0) { throw 'Could not initialize the pinned Joyride upstream submodule.' }

Get-ChildItem -Force (Join-Path $Root 'upstream') |
    Where-Object { $_.Name -ne '.git' } |
    ForEach-Object { Copy-Item $_.FullName -Destination $Root -Recurse -Force }

$Parts = Get-ChildItem -Path $Root -Filter 'Gemini-Joyride.patch.b64.*' | Sort-Object Name
if ($Parts.Count -ne 5) { throw "Expected 5 migration patch parts; found $($Parts.Count)." }
$Builder = [System.Text.StringBuilder]::new()
foreach ($Part in $Parts) {
    [void]$Builder.Append([System.IO.File]::ReadAllText($Part.FullName))
}
$Compressed = [Convert]::FromBase64String($Builder.ToString())
$InputStream = [System.IO.MemoryStream]::new($Compressed)
$Gzip = [System.IO.Compression.GzipStream]::new($InputStream, [System.IO.Compression.CompressionMode]::Decompress)
$OutputStream = [System.IO.MemoryStream]::new()
try {
    $Gzip.CopyTo($OutputStream)
    $PatchPath = Join-Path $env:TEMP ('gemini-joyride-' + [guid]::NewGuid().ToString() + '.patch')
    [System.IO.File]::WriteAllBytes($PatchPath, $OutputStream.ToArray())
    git -C $Root apply --check $PatchPath
    if ($LASTEXITCODE -ne 0) { throw 'Gemini patch verification failed.' }
    git -C $Root apply $PatchPath
    if ($LASTEXITCODE -ne 0) { throw 'Gemini patch application failed.' }
    Write-Host 'Gemini migration applied. Open this folder in Android Studio.'
}
finally {
    $Gzip.Dispose()
    $InputStream.Dispose()
    $OutputStream.Dispose()
    if ($PatchPath -and (Test-Path $PatchPath)) { Remove-Item $PatchPath -Force }
}
