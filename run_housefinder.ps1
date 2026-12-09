param(
  [Parameter(Position = 0, ValueFromRemainingArguments = $true)]
  [string[]] $FlutterArgs
)

$ErrorActionPreference = 'Stop'
$configPath = Join-Path $PSScriptRoot '.env.supabase.json'

if (-not (Test-Path -LiteralPath $configPath)) {
  throw "Falta .env.supabase.json. Cópialo desde .env.supabase.example.json y agrega la URL y la clave publishable de tu proyecto."
}

$config = Get-Content -LiteralPath $configPath -Raw | ConvertFrom-Json
$url = [string] $config.url
$publishableKey = [string] $config.publishableKey
if (-not $url.StartsWith('https://') -or
    [string]::IsNullOrWhiteSpace($publishableKey) -or
    $url.Contains('YOUR_PROJECT_REF') -or
    $publishableKey.Contains('REPLACE_WITH_PROJECT_KEY')) {
  throw 'Completa una URL Supabase HTTPS y una clave publishable válida en .env.supabase.json.'
}

if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
  throw 'Flutter no está disponible en PATH. Abre la terminal configurada con Flutter y vuelve a ejecutar el comando.'
}

$defines = @(
  "--dart-define=SUPABASE_URL=$url",
  "--dart-define=SUPABASE_PUBLISHABLE_KEY=$publishableKey"
)
& flutter @defines @FlutterArgs
exit $LASTEXITCODE
