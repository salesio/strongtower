param(
    [string]$BaseHref = "/strongtower/"
)

$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

$remote = git remote get-url origin
$name = (git config user.name); if (-not $name) { $name = "Strong Tower" }
$email = (git config user.email); if (-not $email) { $email = "dev@strongtower.local" }

Write-Host "A compilar web (base-href $BaseHref)..." -ForegroundColor Cyan
flutter build web --release --base-href $BaseHref

$tmp = Join-Path $env:TEMP "strongtower-pages"
if (Test-Path $tmp) { Remove-Item -Recurse -Force $tmp }
New-Item -ItemType Directory -Path $tmp | Out-Null

Copy-Item -Path "build\web\*" -Destination $tmp -Recurse -Force
New-Item -ItemType File -Path (Join-Path $tmp ".nojekyll") -Force | Out-Null

Push-Location $tmp
try {
    git init -q
    git checkout -q -b gh-pages
    git add -A
    git -c user.name=$name -c user.email=$email commit -q -m "Deploy web $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
    git push -f $remote "HEAD:gh-pages"
} finally {
    Pop-Location
    Remove-Item -Recurse -Force $tmp
}

Write-Host "Publicado. Aguarde 1-2 minutos: https://salesio.github.io/strongtower/" -ForegroundColor Green
