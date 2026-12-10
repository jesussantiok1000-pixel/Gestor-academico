param(
  [string]$XamppRoot = 'C:\xampp',
  [ValidateRange(1024, 65535)]
  [int]$Port = 8081
)

$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
$source = Join-Path $XamppRoot 'phpMyAdmin'
$php = Join-Path $XamppRoot 'php\php.exe'
$runtime = Join-Path $projectRoot '.runtime'
$documentRoot = Join-Path $runtime 'phpmyadmin'
$envFile = Join-Path $projectRoot '.env'

if (-not (Test-Path -LiteralPath $php -PathType Leaf) -or
    -not (Test-Path -LiteralPath (Join-Path $source 'index.php') -PathType Leaf)) {
  throw 'Indica la carpeta de XAMPP con -XamppRoot. Debe contener PHP y phpMyAdmin.'
}
if (-not (Test-Path -LiteralPath $envFile -PathType Leaf)) {
  throw 'Crea .env con la configuración local de MySQL.'
}

$settings = & node "--env-file=$envFile" -e 'const {DB_HOST, DB_PORT, DB_NAME} = process.env; console.log(JSON.stringify({host: DB_HOST, port: DB_PORT, name: DB_NAME}));'
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
$database = $settings | ConvertFrom-Json
if ($database.host -notin @('localhost', '127.0.0.1') -or -not $database.name -or
    $database.port -notmatch '^\d{1,5}$' -or [int]$database.port -lt 1 -or [int]$database.port -gt 65535) {
  throw 'Configura DB_HOST (bucle local), DB_PORT y DB_NAME en .env.'
}

if (-not (Test-Path -LiteralPath (Join-Path $documentRoot 'index.php') -PathType Leaf)) {
  New-Item -ItemType Directory -Path $runtime -Force | Out-Null
  Copy-Item -LiteralPath $source -Destination $documentRoot -Recurse
}
$cookieKey = Join-Path $runtime 'phpmyadmin-cookie.key'
if (-not (Test-Path -LiteralPath $cookieKey -PathType Leaf)) {
  $random = [System.Security.Cryptography.RandomNumberGenerator]::Create()
  try {
    $bytes = New-Object byte[] 32
    $random.GetBytes($bytes)
    [System.IO.File]::WriteAllBytes($cookieKey, $bytes)
  } finally {
    $random.Dispose()
  }
}
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'phpmyadmin.config.php') -Destination (Join-Path $documentRoot 'config.inc.php') -Force
$env:AULA_PMA_PORT = $database.port
$env:AULA_PMA_DATABASE = $database.name

Write-Output "phpMyAdmin de Aula en http://127.0.0.1:$Port"
& $php -S "127.0.0.1:$Port" -t $documentRoot
exit $LASTEXITCODE
