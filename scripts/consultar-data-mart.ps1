$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$sql = Join-Path $repo 'backend/sql'

function Invoke-Compose {
    docker compose -f (Join-Path $repo 'compose.yaml') @args
    if ($LASTEXITCODE -ne 0) {
        throw "Docker Compose falhou na operacao $($args[0])."
    }
}

$temporario = Invoke-Compose exec -T db mktemp -d
try {
    foreach ($arquivo in 'criar-data-mart.sql', 'consultar-data-mart.sql') {
        Invoke-Compose cp (Join-Path $sql $arquivo) "db:${temporario}/$arquivo"
        Invoke-Compose exec -T db psql -X -U movieflix -d movieflix -v ON_ERROR_STOP=1 -f "$temporario/$arquivo"
    }
} finally {
    Invoke-Compose exec -T -w $temporario db rm -f -- criar-data-mart.sql consultar-data-mart.sql
    Invoke-Compose exec -T db rmdir -- $temporario
}
