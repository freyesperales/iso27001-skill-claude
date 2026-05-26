<#
.SYNOPSIS
  Detecta posibles SQL injections en código PHP/JS.

.DESCRIPTION
  Busca patrones de concatenación SQL: $wpdb->query("...$var"), mysqli_query con
  variables interpoladas, $pdo->query() con concatenación. Emite JSON a stdout.

.PARAMETER Path
  Ruta del proyecto a escanear. Default: cwd.

.EXAMPLE
  pwsh scan-sql-injection.ps1 -Path C:\Users\freye\Desktop\Node-WP\web
#>
param(
  [string]$Path = "."
)

$findings = @()
$id = 0

# Patrones vulnerables (regex)
$patterns = @(
  @{
    Name = "wpdb-query-concat"
    Regex = '\$wpdb->query\s*\(\s*"[^"]*\$[a-zA-Z_]'
    Severity = "critical"
    Title = "wpdb->query con concatenación (SQLi)"
    Fix = "Usar `$wpdb->prepare('... %s ...', `$var)"
  },
  @{
    Name = "wpdb-getvar-concat"
    Regex = '\$wpdb->(get_var|get_row|get_results)\s*\(\s*"[^"]*\$[a-zA-Z_]'
    Severity = "critical"
    Title = "wpdb get_var/get_row/get_results con concatenación"
    Fix = "Usar wpdb->prepare(...) antes"
  },
  @{
    Name = "mysqli-query-var"
    Regex = 'mysqli_query\s*\([^,]+,\s*"[^"]*\$[a-zA-Z_]'
    Severity = "critical"
    Title = "mysqli_query con variable interpolada"
    Fix = "Usar mysqli_prepare + bind_param"
  },
  @{
    Name = "pdo-query-concat"
    Regex = '->query\s*\(\s*"[^"]*\$[a-zA-Z_]|->query\s*\(\s*"[^"]*\.\s*\$[a-zA-Z_]'
    Severity = "critical"
    Title = "PDO query con concatenación"
    Fix = "Usar `$pdo->prepare(...) y execute([])"
  },
  @{
    Name = "mysqli-real-query-var"
    Regex = 'mysqli_real_query\s*\([^,]+,\s*"[^"]*\$'
    Severity = "high"
    Title = "mysqli_real_query con variable"
    Fix = "Migrar a prepared statements"
  },
  @{
    Name = "raw-sql-concat-input"
    Regex = '"SELECT .*"\s*\.\s*\$_(GET|POST|REQUEST|COOKIE)'
    Severity = "critical"
    Title = "Concatenación directa de input HTTP en query"
    Fix = "Usar prepared statements SIEMPRE con input externo"
  }
)

# Buscar en PHP
Get-ChildItem -Path $Path -Recurse -Include *.php -ErrorAction SilentlyContinue |
  Where-Object { $_.FullName -notmatch '\\(vendor|node_modules|wp-includes|wp-admin|wp-content\\plugins)\\' } |
  ForEach-Object {
    $file = $_.FullName
    $relPath = $file.Substring($Path.Length).TrimStart('\','/')
    $lineNum = 0

    Get-Content $file -ErrorAction SilentlyContinue | ForEach-Object {
      $lineNum++
      $line = $_

      # Skip si comentario o ignore
      if ($line -match '^\s*//' -or $line -match 'secure-audit:ignore') { return }

      foreach ($p in $patterns) {
        if ($line -match $p.Regex) {
          $id++
          $findings += [PSCustomObject]@{
            id = "SQL-{0:D3}" -f $id
            severity = $p.Severity
            title = $p.Title
            file = $relPath
            line = $lineNum
            snippet = $line.Trim().Substring(0, [Math]::Min(200, $line.Trim().Length))
            category = "injection"
            controls = @{
              iso27001 = @("A.8.27", "A.8.28")
              owasp = "A03:2021"
              incibe_decalogo = "p.6"
              rgpd = "Art. 32"
            }
            fix = @{
              description = $p.Fix
            }
            effort = "S"
          }
        }
      }
    }
  }

# Output JSON
$findings | ConvertTo-Json -Depth 5
Write-Host "[scan-sql-injection] Encontrados: $($findings.Count) hallazgos" -ForegroundColor Yellow
