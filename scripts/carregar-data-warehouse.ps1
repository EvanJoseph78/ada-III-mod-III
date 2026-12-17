param(
    [string]$Origem = (Join-Path $PSScriptRoot '../data/lake')
)

$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$aCopiar = @(
    (Join-Path $Origem 'movies.csv')
    (Join-Path $Origem 'users.csv')
    (Join-Path $Origem 'ratings.csv')
    (Join-Path $repo 'backend/sql/carregar-data-warehouse.sql')
)
foreach ($arquivo in $aCopiar) {
    if (-not (Test-Path -LiteralPath $arquivo -PathType Leaf)) {
        throw "Arquivo nao encontrado: $arquivo"
    }
}

function Invoke-Compose {
    docker compose -f (Join-Path $repo 'compose.yaml') @args
    if ($LASTEXITCODE -ne 0) {
        throw "Docker Compose falhou na operacao $($args[0])."
    }
}

$temporario = Invoke-Compose exec -T db mktemp -d
try {
    foreach ($arquivo in $aCopiar) {
        $caminho = (Resolve-Path -LiteralPath $arquivo).Path
        Invoke-Compose cp $caminho "db:${temporario}/"
    }
    Invoke-Compose exec -T -w $temporario db psql -X -U movieflix -d movieflix -v ON_ERROR_STOP=1 -f carregar-data-warehouse.sql
} finally {
    Invoke-Compose exec -T -w $temporario db rm -f -- movies.csv users.csv ratings.csv carregar-data-warehouse.sql
    Invoke-Compose exec -T db rmdir -- $temporario
}
