<#
.SYNOPSIS
  Prueba IDOR (Insecure Direct Object Reference) — requiere dos sesiones de prueba.

.PARAMETER Endpoint
  Plantilla del endpoint con {id} a sustituir. Ej: "http://localhost:8080/api/orders/{id}"

.PARAMETER CookieA
  Cookie de sesión del usuario A.

.PARAMETER CookieB
  Cookie de sesión del usuario B.

.PARAMETER IdsA
  IDs que pertenecen al usuario A (recursos propios). Lista separada por comas.

.PARAMETER IdsB
  IDs que pertenecen al usuario B.
#>
param(
  [Parameter(Mandatory=$true)]
  [string]$Endpoint,
  [Parameter(Mandatory=$true)]
  [string]$CookieA,
  [Parameter(Mandatory=$true)]
  [string]$CookieB,
  [Parameter(Mandatory=$true)]
  [string]$IdsA,
  [Parameter(Mandatory=$true)]
  [string]$IdsB
)

$uri = [Uri]($Endpoint -replace '\{id\}','1')
$allowed = @('localhost', '127.0.0.1', '::1')
$isAllowed = $allowed -contains $uri.Host -or $uri.Host -match '\.(test|local|dev)$'
if (-not $isAllowed) {
  Write-Host "⚠️  Host fuera de scope: $($uri.Host)" -ForegroundColor Yellow
  return
}

$findings = @()
$id = 0

$idsAList = $IdsA -split ',' | ForEach-Object { $_.Trim() }
$idsBList = $IdsB -split ',' | ForEach-Object { $_.Trim() }

Write-Host "[probe-idor] Probando acceso cruzado entre usuario A y B..." -ForegroundColor Cyan

# Como usuario A intentar acceder a recursos de B
foreach ($bid in $idsBList) {
  $url = $Endpoint -replace '\{id\}', $bid
  try {
    $resp = Invoke-WebRequest -Uri $url -Headers @{ Cookie = $CookieA } -SkipHttpErrorCheck -TimeoutSec 5 -ErrorAction SilentlyContinue
    if ($resp.StatusCode -eq 200 -and $resp.Content.Length -gt 50) {
      $id++
      $findings += [PSCustomObject]@{
        id = "IDOR-{0:D3}" -f $id
        severity = "critical"
        title = "IDOR confirmado — usuario A accede a recurso de B"
        file = $url
        line = 0
        snippet = "ID $bid (de usuario B) accesible con sesión de usuario A"
        category = "idor"
        controls = @{
          iso27001 = @("A.8.3")
          owasp = "A01:2021"
          rgpd = "Art. 32"
        }
        fix = @{
          description = "Verificar ownership en cada endpoint: WHERE id = ? AND user_id = current_user_id"
        }
        effort = "M"
      }
    }
  } catch {}
}

# Como usuario B intentar acceder a recursos de A
foreach ($aid in $idsAList) {
  $url = $Endpoint -replace '\{id\}', $aid
  try {
    $resp = Invoke-WebRequest -Uri $url -Headers @{ Cookie = $CookieB } -SkipHttpErrorCheck -TimeoutSec 5 -ErrorAction SilentlyContinue
    if ($resp.StatusCode -eq 200 -and $resp.Content.Length -gt 50) {
      $id++
      $findings += [PSCustomObject]@{
        id = "IDOR-{0:D3}" -f $id
        severity = "critical"
        title = "IDOR confirmado — usuario B accede a recurso de A"
        file = $url
        line = 0
        snippet = "ID $aid (de usuario A) accesible con sesión de usuario B"
        category = "idor"
        controls = @{
          iso27001 = @("A.8.3")
          owasp = "A01:2021"
          rgpd = "Art. 32"
        }
        fix = @{ description = "Verificar ownership en cada endpoint" }
        effort = "M"
      }
    }
  } catch {}
}

# Bonus: probar IDs no listados (¿hay enumeración?)
$enumIds = @(1, 2, 999, 9999, 99999)
foreach ($eid in $enumIds) {
  if ($eid -in ($idsAList + $idsBList)) { continue }
  $url = $Endpoint -replace '\{id\}', $eid
  try {
    $resp = Invoke-WebRequest -Uri $url -Headers @{ Cookie = $CookieA } -SkipHttpErrorCheck -TimeoutSec 5 -ErrorAction SilentlyContinue
    if ($resp.StatusCode -eq 200 -and $resp.Content.Length -gt 50) {
      $id++
      $findings += [PSCustomObject]@{
        id = "IDOR-{0:D3}" -f $id
        severity = "high"
        title = "Posible enumeración: ID $eid accesible (no era de A ni B)"
        file = $url
        line = 0
        snippet = "Endpoint devuelve datos para ID arbitrario"
        category = "idor-enumeration"
        controls = @{ iso27001 = @("A.8.3"); owasp = "A01:2021" }
        fix = @{ description = "Verificar ownership; considerar UUIDs en lugar de IDs incrementales" }
        effort = "M"
      }
    }
  } catch {}
}

$findings | ConvertTo-Json -Depth 5
Write-Host "[probe-idor] Encontrados: $($findings.Count) hallazgos" -ForegroundColor Yellow
