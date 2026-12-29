param(
    [string]$PerplexityExe = ".\llama-perplexity.exe",
    [string]$ModelDir = "models",
    [string]$EvalFile = "eval\eval.txt",
    [int]$ContextSize = 64,
    [string]$LogDir = "results\raw"
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $PerplexityExe)) { throw "llama-perplexity not found: $PerplexityExe" }
if (-not (Test-Path $EvalFile)) { throw "Eval file not found: $EvalFile" }

New-Item -ItemType Directory -Force -Path $LogDir | Out-Null
$models = @("cmp_q4_0", "cmp_q4km", "cmp_custom")

foreach ($model in $models) {
    $modelPath = Join-Path $ModelDir "$model.gguf"
    if (-not (Test-Path $modelPath)) { throw "Model not found: $modelPath" }

    $logFile = Join-Path $LogDir "$model.ppl.log"
    Write-Host "=== PPL: $model ==="

    & $PerplexityExe -m $modelPath -f $EvalFile -c $ContextSize -t 8 2>&1 |
        Tee-Object -FilePath $logFile

    if ($LASTEXITCODE -ne 0) { throw "PPL evaluation failed for $model" }
}
