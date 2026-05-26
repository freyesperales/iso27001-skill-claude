<#
.SYNOPSIS
  Prueba bypass de autenticación en endpoints comunes de una URL local autorizada.
#>
param(
  [Parameter(Mandatory=$true)]
  [string]$BaseUrl
)

$uri = [Uri]$BaseUrl
$allowed = @('localhost', '127.0.0.1', '::1')
$isAllowed = $allowed -contains $uri.Host -or $uri.Host -match '\.(test|local|dev)$'
if (-not $isAllowed) {
  Write-Host "⚠️  Host fuera de scope: $($uri.Host)" -ForegroundColor Yellow
  return
}

$findings = @()
$id = 0
$baseUrl = $BaseUrl.TrimEnd('/')

# Endpoints típicamente admin
$adminPaths = @(
  '/admin', '/admin/', '/administrator', '/wp-admin/', '/wp-admin/admin-ajax.php',
  '/dashboard', '/manage', '/console', '/api/admin', '/api/v1/admin',
  '/wp-json/wp/v2/users', '/wp-json/wp/v2/users/me',
  '/api/users', '/api/v1/users', '/users.json'
)

Write-Host "[probe-auth-bypass] Probando $($adminPaths.Count) endpoints administrativos..." -ForegroundColor Cyan

foreach ($p in $adminPaths) {
  $fullUrl = $baseUrl + $p
  try {
    $resp = Invoke-WebRequest -Uri $fullUrl -Method Get -SkipHttpErrorCheck -TimeoutSec 5 -MaximumRedirection 0 -ErrorAction SilentlyContinue
    $status = $resp.StatusCode

    # 200 sin auth = vulnerable
    if ($status -eq 200 -and $resp.Content -and $resp.Content.Length -gt 100) {
      # Verificar que parece contenido admin (heurístico)
      $looksAdmin = $resp.Content -match '(?i)admin|dashboard|users|manage|settings|panel'
      if ($looksAdmin) {
        $id++
        $findings += [PSCustomObject]@{
          id = "AUTH-{0:D3}" -f $id
          severity = "critical"
          title = "Endpoint admin accesible sin autenticación: $p"
          file = $fullUrl
          line = 0
          snippet = "HTTP 200, contenido administrativo detectado"
          category = "auth-bypass"
          controls = @{
            iso27001 = @("A.8.3","A.8.5")
            owasp = "A01:2021"
            incibe_decalogo = "p.2"
          }
          fix = @{
            description = "Implementar autenticación. Si WordPress REST: permission_callback estricto. Si REST custom: middleware auth."
          }
          effort = "M"
        }
      }
    }
  } catch {
    # silenciar errores
  }
}

# Test JWT alg:none (si endpoint acepta JWT)
$jwtTests = @(
  '/api/auth/me', '/api/me', '/api/v1/me', '/api/profile', '/api/user'
)

foreach ($p in $jwtTests) {
  $fullUrl = $baseUrl + $p
  # JWT con alg:none: {"alg":"none","typ":"JWT"}.{"sub":"admin","role":"admin"}.
  $headerB64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes('{"alg":"none","typ":"JWT"}')) -replace '=+$', '' -replace '\+','-' -replace '/','_'
  $payloadB64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes('{"sub":"admin","role":"admin","user_id":1}')) -replace '=+$', '' -replace '\+','-' -replace '/','_'
  $jwtNone = "$headerB64.$payloadB64."

  try {
    $resp = Invoke-WebRequest -Uri $fullUrl -Headers @{ Authorization = "Bearer $jwtNone" } -SkipHttpErrorCheck -TimeoutSec 5 -ErrorAction SilentlyContinue
    if ($resp.StatusCode -eq 200 -and $resp.Content -match '(?i)admin|user_id|sub') {
      $id++
      $findings += [PSCustomObject]@{
        id = "AUTH-{0:D3}" -f $id
        severity = "critical"
        title = "JWT alg:none aceptado — auth bypass total"
        file = $fullUrl
        line = 0
        snippet = "Endpoint acepta JWT con header alg:none, permitiendo forjar cualquier identidad"
        category = "auth-bypass-jwt"
        controls = @{
          iso27001 = @("A.8.5")
          owasp = "A07:2021"
        }
        fix = @{
          description = "Whitelistear algoritmos en validación: solo HS256 o RS256. Rechazar `alg:none` siempre."
        }
        effort = "S"
      }
    }
  } catch {}
}

# Test enumeración usuarios via WP REST
$wpUsersTest = "$baseUrl/wp-json/wp/v2/users"
try {
  $resp = Invoke-WebRequest -Uri $wpUsersTest -SkipHttpErrorCheck -TimeoutSec 5 -ErrorAction SilentlyContinue
  if ($resp.StatusCode -eq 200 -and $resp.Content -match '"slug"') {
    $id++
    $findings += [PSCustomObject]@{
      id = "AUTH-{0:D3}" -f $id
      severity = "medium"
      title = "WordPress REST API enumera usuarios sin auth"
      file = $wpUsersTest
      line = 0
      snippet = "GET /wp-json/wp/v2/users devuelve lista usuarios (slugs útiles para brute force)"
      category = "info-disclosure"
      controls = @{
        iso27001 = @("A.8.3")
        owasp = "A01:2021"
      }
      fix = @{
        description = "Restringir endpoint con filter rest_endpoints o capability check. Plugin 'Disable User Enumeration'."
      }
      effort = "S"
    }
  }
} catch {}

$findings | ConvertTo-Json -Depth 5
Write-Host "[probe-auth-bypass] Encontrados: $($findings.Count) hallazgos" -ForegroundColor Yellow
