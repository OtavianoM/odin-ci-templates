<#
.SYNOPSIS
    Bloco F - Onboarding completo do pipeline ODIN CI/CD em qualquer repositorio local.
.EXAMPLE
    .\scripts\onboard-repo.ps1 -ProjectPath "f:\workspace\meu-novo-projeto"
#>
param(
    [Parameter(Mandatory = $true)]
    [string]$ProjectPath,

    [switch]$Force,

    [bool]$InstallPrePushHook = $true
)

$ErrorActionPreference = "Stop"
$TemplateRoot = Split-Path -Parent $PSScriptRoot

if (-not (Test-Path $ProjectPath)) {
    throw "Diretorio nao encontrado: $ProjectPath"
}
if (-not (Test-Path (Join-Path $ProjectPath ".git"))) {
    throw "O diretorio '$ProjectPath' nao parece ser um repositorio Git (.git ausente)."
}

# 1. Criar estrutura de pastas
$dirs = @(
    (Join-Path $ProjectPath ".github\workflows"),
    (Join-Path $ProjectPath ".gemini"),
    (Join-Path $ProjectPath "k6")
)
foreach ($d in $dirs) {
    New-Item -ItemType Directory -Force -Path $d | Out-Null
}

# 2. Copiar arquivos de template
$files = @(
    @{ Src = "examples\caller-ci.yml"; Dst = ".github\workflows\ci.yml" },
    @{ Src = ".gemini\styleguide.md";  Dst = ".gemini\styleguide.md" },
    @{ Src = "examples\k6-smoke.js";   Dst = "k6\smoke.js" }
)

foreach ($f in $files) {
    $srcPath = Join-Path $TemplateRoot $f.Src
    $dstPath = Join-Path $ProjectPath $f.Dst
    if ((Test-Path $dstPath) -and (-not $Force)) {
        Write-Host "[SKIP] Ja existe (use -Force para sobrescrever): $($f.Dst)" -ForegroundColor Yellow
    } else {
        Copy-Item -Path $srcPath -Destination $dstPath -Force
        Write-Host "[OK] Copiado: $($f.Dst)" -ForegroundColor Green
    }
}

# 3. Instalar hook local pre-push (bloqueio gratuito de push direto na main)
if ($InstallPrePushHook) {
    $hookSrc = Join-Path $TemplateRoot "scripts\pre-push"
    $hookDst = Join-Path $ProjectPath ".git\hooks\pre-push"
    $content = [System.IO.File]::ReadAllText($hookSrc) -replace "`r`n", "`n"
    [System.IO.File]::WriteAllText($hookDst, $content, (New-Object System.Text.UTF8Encoding($false)))
    Write-Host "[OK] Hook pre-push instalado em .git/hooks/pre-push (LF)" -ForegroundColor Green
}

# 4. Exibir proximos passos prontos para copiar e colar
Write-Host ""
Write-Host "=== PROXIMOS PASSOS (BLOCO F) ===" -ForegroundColor Cyan
Write-Host "1. Ajuste os jobs de stack (Java/Node/Python) em: $ProjectPath\.github\workflows\ci.yml"
Write-Host "2. Execute o bloco abaixo para abrir o PR no GitHub:"
Write-Host ""
Write-Host "cd `"$ProjectPath`""
Write-Host "git checkout -b ci/setup-odin-pipeline"
Write-Host "git add .github/workflows/ci.yml .gemini/styleguide.md k6/smoke.js"
Write-Host "git commit -m `"ci: connect ODIN reusable CI/CD pipeline, k6 smoke test and Gemini styleguide`""
Write-Host "git push -u origin ci/setup-odin-pipeline"
Write-Host ""
