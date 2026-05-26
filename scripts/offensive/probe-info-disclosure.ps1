<#
.SYNOPSIS
  Solicita rutas comunes de exposición de información en una URL local autorizada.
#>
param(
  [Parameter(Mandatory=$true)]
  [string]$BaseUrl
)

$uri = [Uri]$BaseUrl
$allowed = @('localhost', '127.0.0.1', '::1')
$isAllowed = $allowed -contains $uri.Host -or $uri.Host -match '\.(test|local|dev)$'

if (-not $isAllowed) {
  Write-Host "⚠️  Host fuera de scope automático: $($uri.Host)" -ForegroundColor Yellow
  return
}

$findings = @()
$id = 0

$paths = @(
  @{ P = '/.env'; S = 'critical'; T = '.env accesible' }
  @{ P = '/.env.local'; S = 'critical'; T = '.env.local accesible' }
  @{ P = '/.env.production'; S = 'critical'; T = '.env.production accesible' }
  @{ P = '/.env.bak'; S = 'critical'; T = '.env.bak accesible' }
  @{ P = '/.env.old'; S = 'critical'; T = '.env.old accesible' }
  @{ P = '/.git/HEAD'; S = 'critical'; T = '.git/HEAD accesible — repo recuperable' }
  @{ P = '/.git/config'; S = 'critical'; T = '.git/config accesible' }
  @{ P = '/.git/index'; S = 'critical'; T = '.git/index accesible' }
  @{ P = '/wp-config.php'; S = 'high'; T = 'wp-config.php directo (debe dar PHP procesado o 403)' }
  @{ P = '/wp-config.php.bak'; S = 'critical'; T = 'wp-config.php.bak accesible' }
  @{ P = '/wp-config.old'; S = 'critical'; T = 'wp-config.old accesible' }
  @{ P = '/composer.json'; S = 'medium'; T = 'composer.json accesible (info disclosure deps)' }
  @{ P = '/composer.lock'; S = 'medium'; T = 'composer.lock accesible' }
  @{ P = '/package.json'; S = 'medium'; T = 'package.json accesible' }
  @{ P = '/package-lock.json'; S = 'low'; T = 'package-lock.json accesible' }
  @{ P = '/backup.sql'; S = 'critical'; T = 'backup.sql accesible' }
  @{ P = '/db.sql'; S = 'critical'; T = 'db.sql accesible' }
  @{ P = '/dump.sql'; S = 'critical'; T = 'dump.sql accesible' }
  @{ P = '/database.sql'; S = 'critical'; T = 'database.sql accesible' }
  @{ P = '/phpinfo.php'; S = 'high'; T = 'phpinfo.php accesible' }
  @{ P = '/info.php'; S = 'high'; T = 'info.php accesible' }
  @{ P = '/test.php'; S = 'medium'; T = 'test.php accesible' }
  @{ P = '/server-status'; S = 'medium'; T = 'Apache server-status expuesto' }
  @{ P = '/server-info'; S = 'medium'; T = 'Apache server-info expuesto' }
  @{ P = '/.DS_Store'; S = 'low'; T = '.DS_Store accesible' }
  @{ P = '/_profiler/'; S = 'high'; T = 'Symfony profiler expuesto' }
  @{ P = '/sitemap.xml'; S = 'info'; T = 'sitemap.xml (normal, sin severidad)' }
  @{ P = '/robots.txt'; S = 'info'; T = 'robots.txt (normal)' }
  @{ P = '/.htaccess'; S = 'high'; T = '.htaccess accesible (debe dar 403)' }
  @{ P = '/.htpasswd'; S = 'critical'; T = '.htpasswd accesible' }
)

Write-Host "[probe-info-disclosure] Probando $($paths.Count) rutas en $BaseUrl..." -ForegroundColor Cyan

$baseUri = $BaseUrl.TrimEnd('/')

foreach ($p in $paths) {
  $fullUrl = $baseUri + $p.P
  try {
    $resp = Invoke-WebRequest -Uri $fullUrl -Method Get -SkipHttpErrorCheck -ErrorAction SilentlyContinue -TimeoutSec 5 -MaximumRedirection 0
    $status = $resp.StatusCode

    # Solo reportar si responde 200 con contenido (no redirect ni 403/404)
    if ($status -eq 200 -and $resp.Content -and $resp.Content.Length -gt 50) {
      # Algunas rutas son aceptables (sitemap, robots)
      if ($p.S -eq 'info') { continue }

      $id++
      $findings += [PSCustomObject]@{
        id = "INFO-{0:D3}" -f $id
        severity = $p.S
        title = $p.T
        file = $fullUrl
        line = 0
        snippet = "HTTP 200, length=$($resp.Content.Length) bytes"
        category = "info-disclosure"
        controls = @{
          iso27001 = @("A.8.9", "A.8.4")
          owasp = "A05:2021"
        }
        fix = @{
          description = "Bloquear en .htaccess/nginx.conf. Ver templates/htaccess-hardened.txt"
        }
        effort = "S"
      }
    }
  } catch {
    # silenciar errores de red
  }
}

$findings | ConvertTo-Json -Depth 5
Write-Host "[probe-info-disclosure] Encontrados: $($findings.Count) hallazgos en $BaseUrl" -ForegroundColor Yellow
