<#
.SYNOPSIS
  Detecta uso de eval(), unserialize() y similares peligrosos en PHP.
#>
param([string]$Path = ".")

$findings = @()
$id = 0

$patterns = @(
  @{
    Name = "eval-call"
    Regex = '(?<![a-zA-Z_])eval\s*\('
    Severity = "critical"
    Title = "eval() usado — RCE potencial"
    Fix = "Eliminar. Si necesitas evaluación dinámica, usar arrays o switch."
  },
  @{
    Name = "assert-string"
    Regex = '(?<![a-zA-Z_])assert\s*\(\s*[\$"' + "'" + ']'
    Severity = "critical"
    Title = "assert() con string — equivalente a eval"
    Fix = "Usar assert(condition) booleana, no string"
  },
  @{
    Name = "create-function"
    Regex = '(?<![a-zA-Z_])create_function\s*\('
    Severity = "critical"
    Title = "create_function() — deprecated y peligroso"
    Fix = "Usar closures: `$fn = function() {}"
  },
  @{
    Name = "unserialize-user-input"
    Regex = '(?<![a-zA-Z_])unserialize\s*\(\s*\$_(GET|POST|REQUEST|COOKIE)'
    Severity = "critical"
    Title = "unserialize() con input HTTP — gadget chain RCE"
    Fix = "Usar json_decode con JSON_THROW_ON_ERROR"
  },
  @{
    Name = "unserialize-any"
    Regex = '(?<![a-zA-Z_])unserialize\s*\('
    Severity = "medium"
    Title = "unserialize() — revisar fuente de datos"
    Fix = "Si la fuente es externa o no confiable, migrar a JSON"
  },
  @{
    Name = "preg-replace-e-modifier"
    Regex = "preg_replace\s*\(\s*['""][^'""]*\/[a-z]*e[a-z]*['""]"
    Severity = "critical"
    Title = "preg_replace con modificador /e — equivalente a eval"
    Fix = "Usar preg_replace_callback"
  },
  @{
    Name = "system-exec-input"
    Regex = '(system|exec|shell_exec|passthru|popen|proc_open)\s*\([^)]*\$_(GET|POST|REQUEST|COOKIE)'
    Severity = "critical"
    Title = "Ejecución de comando con input HTTP — RCE"
    Fix = "escapeshellarg() + whitelist; mejor evitar shell completamente"
  },
  @{
    Name = "backtick-operator"
    Regex = "``[^``]*\\\$[a-zA-Z_]"
    Severity = "high"
    Title = "Operador backtick con variable — ejecución shell"
    Fix = "Usar funciones específicas con validación"
  }
)

Get-ChildItem -Path $Path -Recurse -Include *.php -ErrorAction SilentlyContinue |
  Where-Object { $_.FullName -notmatch '\\(vendor|node_modules)\\' } |
  ForEach-Object {
    $file = $_.FullName
    $relPath = $file.Substring($Path.Length).TrimStart('\','/')
    $lineNum = 0

    Get-Content $file -ErrorAction SilentlyContinue | ForEach-Object {
      $lineNum++
      $line = $_
      if ($line -match '^\s*//' -or $line -match '^\s*\*' -or $line -match 'secure-audit:ignore') { return }

      foreach ($p in $patterns) {
        if ($line -match $p.Regex) {
          $id++
          $findings += [PSCustomObject]@{
            id = "EXE-{0:D3}" -f $id
            severity = $p.Severity
            title = $p.Title
            file = $relPath
            line = $lineNum
            snippet = $line.Trim().Substring(0, [Math]::Min(200, $line.Trim().Length))
            category = "code-execution"
            controls = @{
              iso27001 = @("A.8.28")
              owasp = "A08:2021"
              incibe_decalogo = "p.6"
              rgpd = "Art. 32"
            }
            fix = @{ description = $p.Fix }
            effort = if ($p.Severity -eq "critical") { "M" } else { "S" }
          }
        }
      }
    }
  }

$findings | ConvertTo-Json -Depth 5
Write-Host "[scan-eval-deserialize] Encontrados: $($findings.Count) hallazgos" -ForegroundColor Yellow
