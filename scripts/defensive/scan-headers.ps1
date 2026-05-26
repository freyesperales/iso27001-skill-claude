<#
.SYNOPSIS
  Verifica headers de seguridad HTTP de una URL.

.PARAMETER Url
  URL a auditar (debe estar en scope autorizado).
#>
param(
  [Parameter(Mandatory=$true)]
  [string]$Url
)

# Validar scope (solo localhost o dominios .test/.local/.dev)
$uri = [Uri]$Url
$allowed = @('localhost', '127.0.0.1', '::1')
$isAllowed = $allowed -contains $uri.Host -or $uri.Host -match '\.(test|local|dev)$'

if (-not $isAllowed) {
  Write-Host "⚠️  URL fuera de scope automático: $($uri.Host). Requiere confirmación explícita." -ForegroundColor Yellow
  Write-Host "Si tienes autorización, ejecuta con -Confirm o añade el dominio a ROE." -ForegroundColor Yellow
  return
}

$findings = @()
$id = 0

try {
  $response = Invoke-WebRequest -Uri $Url -Method Head -ErrorAction Stop -SkipCertificateCheck
} catch {
  Write-Host "[scan-headers] Error: $_" -ForegroundColor Red
  return
}

$expectedHeaders = @{
  "strict-transport-security" = @{
    Severity = "high"
    Title = "Falta HSTS (Strict-Transport-Security)"
    Fix = "Añadir: Strict-Transport-Security: max-age=63072000; includeSubDomains; preload"
    MinValue = "max-age=31536000"
  }
  "x-content-type-options" = @{
    Severity = "medium"
    Title = "Falta X-Content-Type-Options"
    Fix = "Añadir: X-Content-Type-Options: nosniff"
    MinValue = "nosniff"
  }
  "x-frame-options" = @{
    Severity = "medium"
    Title = "Falta X-Frame-Options"
    Fix = "Añadir: X-Frame-Options: SAMEORIGIN (o usar CSP frame-ancestors)"
  }
  "referrer-policy" = @{
    Severity = "low"
    Title = "Falta Referrer-Policy"
    Fix = "Añadir: Referrer-Policy: strict-origin-when-cross-origin"
  }
  "content-security-policy" = @{
    Severity = "high"
    Title = "Falta CSP (Content-Security-Policy)"
    Fix = "Definir CSP estricta. Ver templates/htaccess-hardened.txt"
  }
  "permissions-policy" = @{
    Severity = "low"
    Title = "Falta Permissions-Policy"
    Fix = "Añadir: Permissions-Policy: geolocation=(), camera=(), microphone=()"
  }
}

foreach ($h in $expectedHeaders.Keys) {
  $present = $response.Headers.Keys | Where-Object { $_.ToLower() -eq $h }
  if (-not $present) {
    $id++
    $findings += [PSCustomObject]@{
      id = "HDR-{0:D3}" -f $id
      severity = $expectedHeaders[$h].Severity
      title = $expectedHeaders[$h].Title
      file = $Url
      line = 0
      snippet = ""
      category = "http-headers"
      controls = @{
        iso27001 = @("A.8.9", "A.8.24")
        owasp = "A05:2021"
      }
      fix = @{ description = $expectedHeaders[$h].Fix }
      effort = "S"
    }
  }
}

# Headers que NO deberían estar
$leakyHeaders = @{
  "server" = "Revela versión del servidor"
  "x-powered-by" = "Revela tecnología (PHP version, framework)"
  "x-aspnet-version" = "Revela versión .NET"
}

foreach ($h in $leakyHeaders.Keys) {
  $present = $response.Headers[$h]
  if ($present) {
    $id++
    $findings += [PSCustomObject]@{
      id = "HDR-{0:D3}" -f $id
      severity = "low"
      title = "Header informativo expuesto: $h = $present"
      file = $Url
      line = 0
      snippet = $present
      category = "info-disclosure"
      controls = @{ iso27001 = @("A.8.9") }
      fix = @{ description = "Quitar header con: Header unset $h (Apache) o ocultar con `server_tokens off` (Nginx)" }
      effort = "S"
    }
  }
}

$findings | ConvertTo-Json -Depth 5
Write-Host "[scan-headers] Encontrados: $($findings.Count) hallazgos para $Url" -ForegroundColor Yellow
