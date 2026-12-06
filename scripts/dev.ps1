$ErrorActionPreference = 'Stop'

function Invoke-Checked {
    param([string]$File, [string[]]$Arguments)

    & $File @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "$File terminou com codigo $LASTEXITCODE."
    }
}

function Wait-Http {
    param([string]$Uri, [System.Diagnostics.Process]$Process)

    for ($attempt = 0; $attempt -lt 60; $attempt++) {
        if ($Process.HasExited) {
            throw "O processo encerrou antes de disponibilizar $Uri."
        }
        try {
            $response = Invoke-WebRequest -Uri $Uri -UseBasicParsing -TimeoutSec 2
            if ($response.StatusCode -eq 200) { return }
        } catch {
            Start-Sleep -Seconds 1
        }
    }
    throw "Tempo de espera excedido para $Uri."
}

function Assert-PortAvailable {
    param([int]$Port)

    $listener = [Net.Sockets.TcpListener]::new([Net.IPAddress]::Loopback, $Port)
    try {
        $listener.Start()
    } catch {
        throw "A porta $Port esta em uso. Encerre o servico que a utiliza e tente novamente."
    } finally {
        $listener.Stop()
    }
}

$root = Split-Path -Parent $PSScriptRoot
$frontend = Join-Path $root 'frontend'
$seed = Join-Path $root 'backend/sql/usuarios-demonstracao.sql'
$compose = @('compose', '-f', (Join-Path $PSScriptRoot 'compose.dev.yaml'))
$backendProcess = $null
$frontendProcess = $null
$startedDatabase = $false
$originalEnvironment = @{}

foreach ($command in @('java.exe', 'mvn.cmd', 'node.exe', 'npm.cmd', 'docker.exe')) {
    if (-not (Get-Command $command -ErrorAction SilentlyContinue)) {
        throw "Comando ausente: $command. Confira os requisitos no README."
    }
}

Assert-PortAvailable 8080
Assert-PortAvailable 4200
Invoke-Checked 'docker.exe' @('info', '--format', '{{.ServerVersion}}')

Push-Location $root
try {
    Write-Host 'Preparando o backend e o frontend...'
    Invoke-Checked 'mvn.cmd' @('-B', '-ntp', 'package')
    Push-Location $frontend
    try {
        Invoke-Checked 'npm.cmd' @('install', '--prefer-offline', '--no-audit', '--no-fund')
    } finally {
        Pop-Location
    }

    Write-Host 'Iniciando o PostgreSQL de desenvolvimento...'
    $running = Invoke-Checked 'docker.exe' ($compose + @('ps', '--status', 'running', '--quiet', 'db'))
    $startedDatabase = -not $running
    Invoke-Checked 'docker.exe' ($compose + @('up', '--detach', '--wait', '--wait-timeout', '60', 'db'))
    $binding = Invoke-Checked 'docker.exe' ($compose + @('port', 'db', '5432'))
    if ($binding -notmatch '^127\.0\.0\.1:(\d+)$') {
        throw 'O Docker nao informou a porta local do PostgreSQL.'
    }
    $databasePort = $Matches[1]

    $databaseEnvironment = @{
        MOVIEFLIX_DB_URL = "jdbc:postgresql://127.0.0.1:$databasePort/movieflix"
        MOVIEFLIX_DB_USER = 'movieflix'
        MOVIEFLIX_DB_PASSWORD = 'movieflix_dev_local'
    }
    foreach ($key in $databaseEnvironment.Keys) {
        $originalEnvironment[$key] = [Environment]::GetEnvironmentVariable($key)
        [Environment]::SetEnvironmentVariable($key, $databaseEnvironment[$key])
    }

    $jar = Get-ChildItem -LiteralPath (Join-Path $root 'backend/target') -Filter 'movieflix-*.jar' |
        Sort-Object LastWriteTime -Descending | Select-Object -First 1
    if (-not $jar) { throw 'O build Maven nao gerou o JAR do backend.' }
    $backendProcess = Start-Process java.exe -ArgumentList @(
        '-jar', ('"' + $jar.FullName + '"'), '--server.address=127.0.0.1', '--server.port=8080'
    ) -WorkingDirectory $root -NoNewWindow -PassThru
    Wait-Http 'http://127.0.0.1:8080/actuator/health' $backendProcess

    Invoke-Checked 'docker.exe' ($compose + @('cp', $seed, 'db:/tmp/usuarios-demonstracao.sql'))
    Invoke-Checked 'docker.exe' ($compose + @(
        'exec', '-T', 'db', 'psql', '-U', 'movieflix', '-d', 'movieflix',
        '-v', 'ON_ERROR_STOP=1', '-f', '/tmp/usuarios-demonstracao.sql'
    ))

    $frontendProcess = Start-Process node.exe -ArgumentList @(
        'node_modules/@angular/cli/bin/ng.js', 'serve', '--host', '127.0.0.1', '--port', '4200'
    ) -WorkingDirectory $frontend -NoNewWindow -PassThru
    Wait-Http 'http://127.0.0.1:4200/api/usuarios' $frontendProcess

    Write-Host 'MovieFlix: http://localhost:4200'
    Write-Host 'Backend:  http://localhost:8080/actuator/health'
    Write-Host "Banco:    127.0.0.1:$databasePort"
    Write-Host 'Pressione Ctrl+C para encerrar.'
    while (-not $backendProcess.HasExited -and -not $frontendProcess.HasExited) {
        Start-Sleep -Seconds 1
    }
    throw 'Um dos servidores de desenvolvimento encerrou.'
} finally {
    foreach ($process in @($frontendProcess, $backendProcess)) {
        if ($process -and -not $process.HasExited) {
            Stop-Process -Id $process.Id -ErrorAction SilentlyContinue
        }
    }
    foreach ($key in $originalEnvironment.Keys) {
        [Environment]::SetEnvironmentVariable($key, $originalEnvironment[$key])
    }
    if ($startedDatabase) {
        & docker.exe @compose stop db
    }
    Pop-Location
}
