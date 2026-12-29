param(
    [string]$Cli = ".\llama-cli.exe",
    [string]$ModelDir = "models",
    [string]$EvalFile = "eval\eval.txt",
    [string]$LogDir = "results\raw"
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $Cli)) { throw "llama-cli not found: $Cli" }
if (-not (Test-Path $EvalFile)) { throw "Eval file not found: $EvalFile" }

New-Item -ItemType Directory -Force -Path $LogDir | Out-Null
$models = @("cmp_q4_0", "cmp_q4km", "cmp_custom")

foreach ($model in $models) {
    $modelPath = Join-Path $ModelDir "$model.gguf"
    if (-not (Test-Path $modelPath)) { throw "Model not found: $modelPath" }

    $logFile = Join-Path $LogDir "$model.log"
    Write-Host "=== Evaluating $model ==="

    & $Cli -m $modelPath -f $EvalFile -n 1536 -c 4096 -t 8 --temp 0.7 --seed 42 -st 2>&1 |
        Tee-Object -FilePath $logFile

    if ($LASTEXITCODE -ne 0) { throw "Evaluation failed for $model" }
}
