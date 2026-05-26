<#
.SYNOPSIS
  Ejecuta composer audit y npm audit, parsea salida y emite findings JSON.
#>
param([string]$Path = ".")

$findings = @()
$id = 0

# Composer
if (Test-Path "$Path\composer.json") {
  Write-Host "[scan-deps] Ejecutando composer audit..." -ForegroundColor Cyan

  Push-Location $Path
  try {
    $auditOutput = composer audit --format=json 2>&1 | Out-String
    if ($LASTEXITCODE -ne 0 -and $auditOutput) {
      try {
        $audit = $auditOutput | ConvertFrom-Json
        if ($audit.advisories) {
          foreach ($pkg in $audit.advisories.PSObject.Properties) {
            foreach ($adv in $pkg.Value) {
              $id++
              $sev = switch ($adv.severity) {
                "critical" { "critical" }
                "high" { "high" }
                "medium" { "medium" }
                default { "low" }
              }
              $findings += [PSCustomObject]@{
                id = "DEP-{0:D3}" -f $id
                severity = $sev
                title = "Composer: $($adv.title)"
                file = "composer.lock"
                line = 0
                snippet = "$($pkg.Name) ($($adv.affectedVersions))"
                category = "vulnerable-dependency"
                controls = @{
                  iso27001 = @("A.8.8", "A.8.19")
                  owasp = "A06:2021"
                  incibe_decalogo = "p.5"
                }
                fix = @{
                  description = "Actualizar `$($pkg.Name)`. CVE: $($adv.cve). Más info: $($adv.link)"
                }
                effort = "S"
              }
            }
          }
        }
      } catch {
        Write-Host "[scan-deps] composer audit no devolvió JSON parseable" -ForegroundColor Yellow
      }
    }
  } catch {
    Write-Host "[scan-deps] composer no disponible o falló: $_" -ForegroundColor Yellow
  } finally {
    Pop-Location
  }
}

# NPM
if (Test-Path "$Path\package.json") {
  Write-Host "[scan-deps] Ejecutando npm audit..." -ForegroundColor Cyan
  Push-Location $Path
  try {
    $auditOutput = npm audit --json 2>&1 | Out-String
    try {
      $audit = $auditOutput | ConvertFrom-Json
      if ($audit.vulnerabilities) {
        foreach ($v in $audit.vulnerabilities.PSObject.Properties) {
          $pkg = $v.Value
          if ($pkg.severity -in @('critical','high','moderate')) {
            $id++
            $sev = switch ($pkg.severity) {
              "critical" { "critical" }
              "high" { "high" }
              "moderate" { "medium" }
              default { "low" }
            }
            $findings += [PSCustomObject]@{
              id = "DEP-{0:D3}" -f $id
              severity = $sev
              title = "npm: $($v.Name) — $($pkg.severity)"
              file = "package-lock.json"
              line = 0
              snippet = "$($v.Name)@$($pkg.range)"
              category = "vulnerable-dependency"
              controls = @{
                iso27001 = @("A.8.8")
                owasp = "A06:2021"
              }
              fix = @{ description = "npm audit fix; revisar breaking changes" }
              effort = "S"
            }
          }
        }
      }
    } catch {
      Write-Host "[scan-deps] npm audit no devolvió JSON parseable" -ForegroundColor Yellow
    }
  } catch {
    Write-Host "[scan-deps] npm no disponible: $_" -ForegroundColor Yellow
  } finally {
    Pop-Location
  }
}

# PHP version check
$composerJson = Test-Path "$Path\composer.json"
if ($composerJson) {
  $cj = Get-Content "$Path\composer.json" -Raw | ConvertFrom-Json
  $phpReq = $cj.require.php
  if ($phpReq) {
    $minPhp = $phpReq -replace '[^\d.]', ''
    if ([version]$minPhp -lt [version]"8.1") {
      $id++
      $findings += [PSCustomObject]@{
        id = "DEP-{0:D3}" -f $id
        severity = "high"
        title = "PHP requerido por proyecto < 8.1 (versiones inferiores en EOL)"
        file = "composer.json"
        line = 0
        snippet = "php: $phpReq"
        category = "outdated-runtime"
        controls = @{ iso27001 = @("A.8.8"); owasp = "A06:2021" }
        fix = @{ description = "Actualizar a PHP 8.2+ y probar compatibilidad" }
        effort = "M"
      }
    }
  }
}

$findings | ConvertTo-Json -Depth 5
Write-Host "[scan-deps] Encontrados: $($findings.Count) hallazgos" -ForegroundColor Yellow
