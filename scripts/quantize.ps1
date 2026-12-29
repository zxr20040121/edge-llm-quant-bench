param(
    [string]$QuantizeExe = ".\llama-quantize.exe",
    [string]$F16Model = "models\qwen2.5-3b-f16.gguf",
    [string]$OutputDir = "models"
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $QuantizeExe)) {
    throw "Quantize executable not found: $QuantizeExe"
}
if (-not (Test-Path $F16Model)) {
    throw "F16 model not found: $F16Model"
}

New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null

Write-Host "=== Quantizing Q4_0 ==="
& $QuantizeExe $F16Model "$OutputDir\cmp_q4_0.gguf" Q4_0
if ($LASTEXITCODE -ne 0) { throw "Q4_0 quantization failed" }

Write-Host "=== Quantizing Q4_K_M ==="
& $QuantizeExe $F16Model "$OutputDir\cmp_q4km.gguf" Q4_K_M
if ($LASTEXITCODE -ne 0) { throw "Q4_K_M quantization failed" }

Write-Host "=== Quantizing custom mixed precision ==="
# Options must precede positional arguments in llama.cpp b13738.
& $QuantizeExe --tensor-type "attn_v=q6_k" --tensor-type "ffn_down=q6_k" $F16Model "$OutputDir\cmp_custom.gguf" Q4_K_M
if ($LASTEXITCODE -ne 0) { throw "Custom quantization failed" }

Get-ChildItem "$OutputDir\cmp_*.gguf" | Select-Object Name, Length
