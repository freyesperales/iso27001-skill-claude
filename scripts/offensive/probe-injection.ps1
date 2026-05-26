<#
.SYNOPSIS
  Prueba SQLi en parámetros GET de una URL local autorizada.

.PARAMETER Url
  URL base con parámetros para probar (debe estar en scope).
#>
param(
  [Parameter(Mandatory=$true)]
  [string]$Url
)

$uri = [Uri]$Url
$allowed = @('localhost', '127.0.0.1', '::1')
$isAllowed = $allowed -contains $uri.Host -or $uri.Host -match '\.(test|local|dev)$'

if (-not $isAllowed) {
  Write-Host "⚠️  Host fuera de scope automático: $($uri.Host)" -ForegroundColor Yellow
  return
}

$findings = @()
$id = 0

# Payloads no destructivos
$payloads = @(
  @{ P = "'"; Type = "error-based"; Sig = "SQL syntax|mysql_fetch|mysqli_|pg_query|ORA-" }
  @{ P = "''"; Type = "balance" }
  @{ P = "' OR '1'='1"; Type = "boolean-true" }
  @{ P = "' AND '1'='2"; Type = "boolean-false" }
  @{ P = "'; SELECT SLEEP(3)-- -"; Type = "time-based"; Delay = 3 }
)

# Extraer query params
$queryString = $uri.Query
if (-not $queryString) {
  Write-Host "[probe-injection] URL sin query string. Pasar ?param=value para probar." -ForegroundColor Yellow
  return
}

$queryParams = [System.Web.HttpUtility]::ParseQueryString($queryString)
$baseUrl = $uri.Scheme + "://" + $uri.Authority + $uri.AbsolutePath

# Baseline (request sin alterar)
$baseline = Invoke-WebRequest -Uri $Url -SkipHttpErrorCheck -TimeoutSec 10 -ErrorAction SilentlyContinue
$baselineStatus = $baseline.StatusCode
$baselineLength = if ($baseline.Content) { $baseline.Content.Length } else { 0 }

Write-Host "[probe-injection] Baseline: status=$baselineStatus, length=$baselineLength" -ForegroundColor Cyan

foreach ($paramName in $queryParams.AllKeys) {
  $originalValue = $queryParams[$paramName]
  Write-Host "  Probando parámetro: $paramName" -ForegroundColor Gray

  foreach ($pay in $payloads) {
    $testParams = [System.Web.HttpUtility]::ParseQueryString($queryString)
    $testParams[$paramName] = $originalValue + $pay.P
    $testUrl = $baseUrl + "?" + $testParams.ToString()

    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    try {
      $resp = Invoke-WebRequest -Uri $testUrl -SkipHttpErrorCheck -TimeoutSec 15 -ErrorAction SilentlyContinue
    } catch {
      $sw.Stop()
      continue
    }
    $sw.Stop()
    $duration = $sw.Elapsed.TotalSeconds

    # Detección error-based
    if ($pay.Sig -and $resp.Content -match $pay.Sig) {
      $id++
      $findings += [PSCustomObject]@{
        id = "SQLI-PROBE-{0:D3}" -f $id
        severity = "critical"
        title = "SQL Injection confirmado (error-based) en parámetro '$paramName'"
        file = $testUrl
        line = 0
        snippet = "Payload: $($pay.P) — Patrón error detectado en respuesta"
        category = "sqli-confirmed"
        controls = @{ iso27001 = @("A.8.27","A.8.28"); owasp = "A03:2021" }
        fix = @{ description = "PDO prepared statement obligatorio. Ver references/owasp-php-wordpress.md sección SQLi" }
        effort = "S"
      }
    }

    # Detección time-based
    if ($pay.Delay -and $duration -gt ($pay.Delay - 0.5)) {
      $id++
      $findings += [PSCustomObject]@{
        id = "SQLI-PROBE-{0:D3}" -f $id
        severity = "critical"
        title = "SQL Injection confirmado (time-based) en parámetro '$paramName'"
        file = $testUrl
        line = 0
        snippet = "Payload: $($pay.P) — Delay observado: $([math]::Round($duration,2))s vs baseline"
        category = "sqli-confirmed"
        controls = @{ iso27001 = @("A.8.27","A.8.28"); owasp = "A03:2021" }
        fix = @{ description = "PDO prepared statement obligatorio" }
        effort = "S"
      }
    }

    # Boolean differential
    if ($pay.Type -eq "boolean-true") {
      $trueLen = if ($resp.Content) { $resp.Content.Length } else { 0 }
      # Comparar con baseline; diferencia > 10% es señal
      if ([math]::Abs($trueLen - $baselineLength) -lt ($baselineLength * 0.1)) {
        # Test boolean-false
        $testParams[$paramName] = $originalValue + "' AND '1'='2"
        $falseUrl = $baseUrl + "?" + $testParams.ToString()
        $falseResp = Invoke-WebRequest -Uri $falseUrl -SkipHttpErrorCheck -TimeoutSec 10 -ErrorAction SilentlyContinue
        $falseLen = if ($falseResp.Content) { $falseResp.Content.Length } else { 0 }

        if ([math]::Abs($trueLen - $falseLen) -gt ($baselineLength * 0.2)) {
          $id++
          $findings += [PSCustomObject]@{
            id = "SQLI-PROBE-{0:D3}" -f $id
            severity = "critical"
            title = "SQL Injection confirmado (boolean blind) en parámetro '$paramName'"
            file = $testUrl
            line = 0
            snippet = "Respuesta true-payload (len=$trueLen) != false-payload (len=$falseLen)"
            category = "sqli-confirmed"
            controls = @{ iso27001 = @("A.8.27","A.8.28"); owasp = "A03:2021" }
            fix = @{ description = "PDO prepared statement obligatorio" }
            effort = "S"
          }
        }
      }
    }

    Start-Sleep -Milliseconds 200  # no martillear
  }
}

$findings | ConvertTo-Json -Depth 5
Write-Host "[probe-injection] Encontrados: $($findings.Count) hallazgos confirmados" -ForegroundColor Yellow
