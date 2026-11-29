# CyberShield build helper.
# WinTuner.Proxy.Client generates its REST client at build time from the upstream proxy's
# OpenAPI document (https://proxy.wintuner.app/api/swagger.json). That service can be asleep
# when CI starts, which makes `kiota generate` fail and breaks the whole build.
# Upstream works around this with a separate "wake api" job; this script does it inline:
# it wakes the service, downloads the spec with retries, and generates the client into
# ./src/WinTuner.Proxy.Client/Generated so the csproj skips its own generation step.
# Run after `dotnet tool install --global Microsoft.OpenApi.Kiota` and before `dotnet restore`.

$ErrorActionPreference = 'Stop'
$projectDir = Join-Path $PSScriptRoot '..' 'src' 'WinTuner.Proxy.Client'
$generated = Join-Path $projectDir 'Generated'
$specPath = Join-Path ([IO.Path]::GetTempPath()) 'wintuner-proxy-swagger.json'
$baseUrl = 'https://proxy.wintuner.app'

if (Test-Path (Join-Path $generated 'WinTunerProxyClient.cs')) {
    Write-Host 'Proxy client already generated, skipping.'
    return
}

$ok = $false
for ($attempt = 1; $attempt -le 8 -and -not $ok; $attempt++) {
    try {
        Write-Host "Attempt $attempt`: waking $baseUrl and downloading OpenAPI spec"
        try { Invoke-WebRequest -Uri $baseUrl -TimeoutSec 60 -UseBasicParsing | Out-Null } catch { Write-Host "  wake request: $($_.Exception.Message)" }
        Invoke-WebRequest -Uri "$baseUrl/api/swagger.json" -OutFile $specPath -TimeoutSec 90 -UseBasicParsing
        $json = Get-Content $specPath -Raw | ConvertFrom-Json
        if (-not $json.paths) { throw 'Downloaded spec has no paths' }
        $ok = $true
    }
    catch {
        Write-Host "  failed: $($_.Exception.Message)"
        Start-Sleep -Seconds ([Math]::Min(15 * $attempt, 60))
    }
}
if (-not $ok) { throw "Could not download $baseUrl/api/swagger.json after retries" }

kiota generate --ll Warning -l CSharp -c WinTunerProxyClient -n Svrooij.WinTuner.Proxy.Client `
    -d $specPath -o $generated `
    --serializer Microsoft.Kiota.Serialization.Json.JsonSerializationWriterFactory `
    --deserializer Microsoft.Kiota.Serialization.Json.JsonParseNodeFactory
if ($LASTEXITCODE -ne 0) { throw "kiota generate failed with exit code $LASTEXITCODE" }
if (-not (Test-Path (Join-Path $generated 'WinTunerProxyClient.cs'))) { throw 'kiota ran but WinTunerProxyClient.cs was not created' }
Write-Host 'Proxy client generated.'
