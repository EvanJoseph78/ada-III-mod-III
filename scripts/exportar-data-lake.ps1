param(
    [switch]$PopularDemonstracao,
    [string]$Destino = (Join-Path $PSScriptRoot '../data/lake')
)

$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$sql = Join-Path $repo 'backend/sql'
$destinoCompleto = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Destino)

function Invoke-Compose {
    docker compose -f (Join-Path $repo 'compose.yaml') @args
    if ($LASTEXITCODE -ne 0) {
        throw "Docker Compose falhou na operacao $($args[0])."
    }
}

$temporario = Invoke-Compose exec -T db mktemp -d
try {
    if ($PopularDemonstracao) {
        foreach ($arquivo in 'usuarios-demonstracao.sql', 'catalogo-demonstracao.sql') {
            Invoke-Compose cp (Join-Path $sql $arquivo) "db:${temporario}/$arquivo"
            Invoke-Compose exec -T db psql -X -U movieflix -d movieflix -v ON_ERROR_STOP=1 -f "$temporario/$arquivo"
        }
    }

    Invoke-Compose cp (Join-Path $sql 'exportar-data-lake.sql') "db:${temporario}/exportar-data-lake.sql"
    Invoke-Compose exec -T -w $temporario db psql -X -U movieflix -d movieflix -v ON_ERROR_STOP=1 -f exportar-data-lake.sql
    New-Item -ItemType Directory -Path $destinoCompleto -Force | Out-Null
    foreach ($arquivo in 'movies.csv', 'users.csv', 'ratings.csv') {
        Invoke-Compose cp "db:${temporario}/$arquivo" (Join-Path $destinoCompleto $arquivo)
    }
    Write-Output "CSVs exportados para $destinoCompleto"
} finally {
    Invoke-Compose exec -T -w $temporario db rm -f -- usuarios-demonstracao.sql catalogo-demonstracao.sql exportar-data-lake.sql movies.csv users.csv ratings.csv
    Invoke-Compose exec -T db rmdir -- $temporario
}
