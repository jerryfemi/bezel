# Builds the whole site into build/site, which Firebase Hosting serves:
#   /       the landing page (Jaspr, landing/)
#   /app/   the studio (this Flutter app)
# Run from anywhere:  powershell -File tool/build_site.ps1
# It only builds. Deploying stays a separate, manual step.

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot

Write-Host '1/4  Landing page (jaspr build)'
$old = Join-Path $root 'landing/build/jaspr'
if (Test-Path $old) { Remove-Item $old -Recurse -Force }
Push-Location (Join-Path $root 'landing')
dart pub get
jaspr build
if ($LASTEXITCODE -ne 0) { Pop-Location; throw 'jaspr build failed' }
Pop-Location
# jaspr can print a server error yet still exit 0, so check the output exists.
if (-not (Test-Path (Join-Path $root 'landing/build/jaspr/index.html'))) {
  throw 'jaspr build made no index.html (is something else using port 8080?)'
}

Write-Host '2/4  Studio (flutter build web, under /app/)'
Push-Location $root
flutter build web --release --base-href /app/
if ($LASTEXITCODE -ne 0) { Pop-Location; throw 'flutter build failed' }
Pop-Location

Write-Host '3/4  Bundling the Three.js scene'
Push-Location (Join-Path $root 'tool/scene_bundle')
npm ci
npm run build
if ($LASTEXITCODE -ne 0) { Pop-Location; throw 'scene bundle failed' }
Pop-Location

Write-Host '4/4  Putting them together in build/site'
$site = Join-Path $root 'build/site'
if (Test-Path $site) { Remove-Item $site -Recurse -Force }
Copy-Item (Join-Path $root 'landing/build/jaspr') $site -Recurse
Copy-Item (Join-Path $root 'build/web') (Join-Path $site 'app') -Recurse

Write-Host "Done: $site"
