# install_claude.ps1 - Wrapper del instalador OFICIAL de Claude Code (Anthropic) en Windows.
#
# Filosofia (igual que el repo antigravity-installer): NO reimplementamos la descarga.
# El instalador oficial baja UN binario nativo autocontenido a %USERPROFILE%\.local\bin,
# NO necesita Node.js, y se auto-actualiza. Este wrapper solo delega en el oficial y
# asegura el PATH de usuario. No requiere permisos de administrador.
#
# Instalacion minima por diseno: solo claude.exe. Sin suites de herramientas.

$ErrorActionPreference = "Stop"
$BinDir  = Join-Path $env:USERPROFILE ".local\bin"
$BinPath = Join-Path $BinDir "claude.exe"

Write-Host "=== Instalador Claude Code para Windows ===" -ForegroundColor Cyan

# 1) Idempotencia: si ya existe, no reinstalar (se auto-actualiza solo).
if (Test-Path $BinPath) {
    Write-Host "OK 'claude.exe' ya esta instalado en $BinPath (se auto-actualiza en background)." -ForegroundColor Green
} else {
    Write-Host "Ejecutando el instalador oficial de Claude Code..." -ForegroundColor Yellow
    Invoke-RestMethod -Uri "https://claude.ai/install.ps1" | Invoke-Expression
}

# Comprobar el ejecutable instalado antes de persistir cambios de PATH.
if (!(Test-Path -LiteralPath $BinPath -PathType Leaf)) { throw "Falta el cliente en $BinPath." }
$version = & $BinPath --version
if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace(($version -join ''))) {
    throw "Fallo al ejecutar $BinPath --version. Revisa la instalacion."
}

# 2) Persistir el PATH de USUARIO de forma idempotente (red de seguridad).
$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
if (($userPath -split ';') -notcontains $BinDir) {
    $newPath = if ([string]::IsNullOrEmpty($userPath)) { $BinDir } else { "$BinDir;$userPath" }
    [Environment]::SetEnvironmentVariable("Path", $newPath, "User")
    Write-Host "OK Anadido $BinDir al PATH de usuario." -ForegroundColor Green
} else {
    Write-Host "OK $BinDir ya estaba en el PATH de usuario." -ForegroundColor Green
}
# Cargar en la sesion actual de PowerShell.
$env:Path = "$BinDir;$env:Path"

# 3) Verificar.
$client = Get-Command claude -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
if ($client) {
    if ($client.Source -ne $BinPath) {
        throw "El PATH selecciona $($client.Source). Pon $BinDir antes de esa carpeta y repite."
    }
    Write-Host "`n=== Claude Code lista ===" -ForegroundColor Green
    Write-Host "Version: $version"
    Write-Host "`n Para empezar: abre una terminal NUEVA, entra a un proyecto y ejecuta:  claude" -ForegroundColor Cyan
    Write-Host " La primera vez se abrira el navegador para iniciar sesion (Pro/Max/Team/Enterprise o Console API)."
    Write-Host " Diagnostico:  claude doctor"
} else {
    Write-Host "Error: 'claude' no quedo en el PATH. Abre una terminal NUEVA de PowerShell." -ForegroundColor Red
    exit 1
}
