<#
.SYNOPSIS
  Hunting de secretos en historial completo de Git.

.DESCRIPTION
  Analiza commits, archivos borrados, branches abandonadas en busca de secretos
  que hayan sido borrados de la versión actual pero permanecen en historial.

.NOTES
  No requiere herramientas externas. Para análisis serio usar gitleaks --log-opts="--all".
#>
param([string]$Path = ".")

if (-not (Test-Path "$Path\.git")) {
  Write-Host "[git-history-hunter] No es un repo git." -ForegroundColor Gray
  "[]" | Write-Output
  return
}

$findings = @()
$id = 0

Push-Location $Path
try {
  # 1. Buscar archivos sospechosos en historial completo
  $sensitiveFiles = @('\.env', '\.env\.', 'config\.php', '\.pem', '\.p12', '\.pfx', 'id_rsa', 'private_key', 'secrets\.', 'credentials\.', 'service-account', 'database\.yml')

  foreach ($pattern in $sensitiveFiles) {
    $logOutput = git log --all --pretty=format:"%H|%ai|%s" --name-only --diff-filter=A | Out-String
    $blocks = $logOutput -split "\r?\n\r?\n"
    foreach ($block in $blocks) {
      $lines = $block -split "\r?\n" | Where-Object { $_ }
      if ($lines.Count -lt 2) { continue }
      $meta = $lines[0]
      $files = $lines[1..($lines.Count-1)]

      foreach ($f in $files) {
        if ($f -match $pattern) {
          $parts = $meta -split '\|', 3
          $id++
          $findings += [PSCustomObject]@{
            id = "GHH-{0:D3}" -f $id
            severity = "high"
            title = "Archivo sensible en historial git: $f"
            file = $f
            line = 0
            snippet = "commit $($parts[0].Substring(0,8)) ($($parts[1])): $($parts[2])"
            category = "git-history"
            controls = @{
              iso27001 = @("A.8.4", "A.8.24")
              owasp = "A05:2021"
            }
            fix = @{
              description = "Rotar credenciales contenidas. Si crítico, reescribir historia con git-filter-repo y force-push (asumir comprometido)."
            }
            effort = "M"
          }
        }
      }
    }
  }

  # 2. Buscar palabras sospechosas en mensajes de commit
  $suspiciousCommitWords = @('password', 'secret', 'apikey', 'api_key', 'token', 'private_key', 'remove credentials', 'hardcoded', 'TODO.*secret', 'FIXME.*pass')
  $allCommits = git log --all --pretty=format:"%H|%ai|%s" 2>$null
  foreach ($commit in $allCommits) {
    foreach ($word in $suspiciousCommitWords) {
      if ($commit -match $word) {
        $parts = $commit -split '\|', 3
        $id++
        $findings += [PSCustomObject]@{
          id = "GHH-{0:D3}" -f $id
          severity = "low"
          title = "Commit mensaje sospechoso: contiene '$word'"
          file = "(git history)"
          line = 0
          snippet = "$($parts[0].Substring(0,8)): $($parts[2])"
          category = "git-history-message"
          controls = @{ iso27001 = @("A.8.4") }
          fix = @{ description = "Revisar commit, posible exposición o intento de remediar exposición previa" }
          effort = "S"
        }
        break
      }
    }
  }

  # 3. Branches abandonadas (no merged)
  $unmerged = git branch -a --no-merged main 2>$null
  if ($unmerged) {
    $unmergedCount = ($unmerged | Where-Object { $_ -and $_ -notmatch 'HEAD' -and $_ -notmatch '^\*' }).Count
    if ($unmergedCount -gt 5) {
      $id++
      $findings += [PSCustomObject]@{
        id = "GHH-{0:D3}" -f $id
        severity = "low"
        title = "Múltiples branches no merged ($unmergedCount) — posibles secretos abandonados"
        file = "(branches)"
        line = 0
        snippet = ""
        category = "git-hygiene"
        controls = @{ iso27001 = @("A.5.10") }
        fix = @{ description = "Revisar branches viejas, mergear o eliminar" }
        effort = "S"
      }
    }
  }

  # 4. Buscar contenido sensible en archivos del historial usando git grep -all
  $contentPatterns = @(
    @{ R = 'AKIA[0-9A-Z]{16}'; T = 'AWS Access Key en historial' }
    @{ R = 'AIza[0-9A-Za-z\-_]{35}'; T = 'Google API Key en historial' }
    @{ R = '-----BEGIN.*PRIVATE KEY-----'; T = 'Clave privada en historial' }
  )

  foreach ($p in $contentPatterns) {
    $results = git log --all -p --pickaxe-regex -S "$($p.R)" --pretty=format:"%H|%ai" 2>$null
    if ($results) {
      $commits = ($results -split "\r?\n" | Where-Object { $_ -match '^[0-9a-f]{40}\|' }) | Select-Object -First 5
      foreach ($c in $commits) {
        $parts = $c -split '\|'
        $id++
        $findings += [PSCustomObject]@{
          id = "GHH-{0:D3}" -f $id
          severity = "critical"
          title = $p.T
          file = "(git history)"
          line = 0
          snippet = "commit $($parts[0].Substring(0,8)) ($($parts[1]))"
          category = "git-history-secret"
          controls = @{ iso27001 = @("A.8.4", "A.8.24"); owasp = "A05:2021" }
          fix = @{ description = "ROTAR el secreto inmediatamente. Reescribir historia con git-filter-repo. Force-push tras coordinar con el equipo." }
          effort = "L"
        }
      }
    }
  }

} finally {
  Pop-Location
}

$findings | ConvertTo-Json -Depth 5
Write-Host "[git-history-hunter] Encontrados: $($findings.Count) hallazgos" -ForegroundColor Yellow
