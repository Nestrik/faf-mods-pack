param(
    [uri]$Service = 'http://127.0.0.1:8420/',
    [string]$Reference = (Join-Path $PSScriptRoot 'turret_reference.png'),
    [string]$Output = (Join-Path $PSScriptRoot 'mymeshy_turret.glb'),
    [ValidateRange(100, 20000)][int]$TargetTriangles = 500
)

$ErrorActionPreference = 'Stop'
$referenceFile = Get-Item -LiteralPath $Reference
$status = Invoke-RestMethod -Uri ([uri]::new($Service, 'api/system')) -TimeoutSec 5
$adapter = $status.adapters.image_to_3d | Where-Object { $_.name -eq 'hunyuan3d' }
if (!$adapter.available) {
    throw "Hunyuan3D is unavailable on $Service"
}
$options = @{
    adapter = 'hunyuan3d'
    target_polycount = $TargetTriangles
    seed = 37
    texture_size = 256
    generate_pbr = $false
    decimate = $true
} | ConvertTo-Json -Compress
$job = Invoke-RestMethod -Uri ([uri]::new($Service, 'api/jobs/image-to-3d')) -Method Post -Form @{
    images = $referenceFile
    options = $options
} -TimeoutSec 30
Write-Output "MyMeshy job $($job.id)"
$deadline = [DateTime]::UtcNow.AddMinutes(8)
do {
    Start-Sleep -Seconds 3
    $job = Invoke-RestMethod -Uri ([uri]::new($Service, "api/jobs/$($job.id)")) -TimeoutSec 20
    if ($job.status -in @('error', 'cancelled')) {
        throw "MyMeshy job $($job.id) ended with $($job.status). $($job.error)"
    }
} until ($job.status -eq 'done' -or [DateTime]::UtcNow -ge $deadline)
if ($job.status -ne 'done' -or !$job.asset_id) {
    throw "MyMeshy job $($job.id) has no finished asset, status $($job.status)"
}
Invoke-WebRequest -Uri ([uri]::new($Service, "api/assets/$($job.asset_id)/model.glb")) -OutFile $Output -TimeoutSec 30
Write-Output "Saved MyMeshy asset $($job.asset_id) to $Output"
