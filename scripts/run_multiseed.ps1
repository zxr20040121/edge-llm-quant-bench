param(
    [string]$Cli = ".\llama-cli.exe",
    [string]$ModelDir = "models",
    [string]$Prompt = "在十进制数字下，比较 9.9 和 9.11 的大小，请说明原因。",
    [string]$LogFile = "results\multi_seed_raw.log"
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $Cli)) { throw "llama-cli not found: $Cli" }

New-Item -ItemType Directory -Force -Path (Split-Path $LogFile -Parent) | Out-Null
$models = @("cmp_q4_0", "cmp_q4km", "cmp_custom")
$seeds = @(1, 42, 123)

foreach ($model in $models) {
    $modelPath = Join-Path $ModelDir "$model.gguf"
    if (-not (Test-Path $modelPath)) { throw "Model not found: $modelPath" }

    foreach ($seed in $seeds) {
        Write-Host "=== $model seed=$seed ==="
        & $Cli -m $modelPath -p $Prompt -n 256 -c 512 -t 8 --temp 0.7 --seed $seed -st 2>&1 |
            Tee-Object -FilePath $LogFile -Append

        if ($LASTEXITCODE -ne 0) { throw "Multi-seed evaluation failed for $model seed=$seed" }
    }
}
