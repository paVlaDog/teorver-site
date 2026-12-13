# Локальный запуск плана практик: .\serve.ps1
$ErrorActionPreference = "Stop"
Set-Location -LiteralPath $PSScriptRoot

$port = 8000
$venvPython = Join-Path $PSScriptRoot ".venv\Scripts\python.exe"

if (-not (Test-Path -LiteralPath $venvPython)) {
    $launcher = $null
    foreach ($name in @("python", "py")) {
        $cmd = Get-Command $name -ErrorAction SilentlyContinue
        if ($cmd) {
            $launcher = $cmd.Source
            break
        }
    }
    if (-not $launcher) {
        throw "Не найден Python. Нужен Python 3.10 или новее в PATH."
    }
    & $launcher -m venv (Join-Path $PSScriptRoot ".venv")
    if ($LASTEXITCODE -ne 0) {
        throw "Не удалось создать виртуальное окружение."
    }
}

$prev = $ErrorActionPreference
$ErrorActionPreference = "Continue"
& $venvPython -c "import mkdocs" 2>$null
$needInstall = $LASTEXITCODE -ne 0
$ErrorActionPreference = $prev

if ($needInstall) {
    & $venvPython -m pip install -r (Join-Path $PSScriptRoot "requirements.txt")
    if ($LASTEXITCODE -ne 0) {
        throw "Не удалось установить зависимости."
    }
}

Write-Host "План практик: http://127.0.0.1:$port/teorver-site/"
& $venvPython -m mkdocs serve --dev-addr "127.0.0.1:$port"
exit $LASTEXITCODE
