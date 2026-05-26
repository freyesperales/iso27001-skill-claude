<#
.SYNOPSIS
  Detecta XSS potencial en código PHP — output sin escape.

.EXAMPLE
  pwsh scan-xss.ps1 -Path .
#>
param([string]$Path = ".")

$findings = @()
$id = 0

$patterns = @(
  @{
    Name = "echo-direct-input"
    Regex = 'echo\s+\$_(GET|POST|REQUEST|COOKIE|SERVER)\['
    Severity = "high"
    Title = "echo directo de input HTTP (XSS reflejado)"
    Fix = "Envolver en htmlspecialchars(`$x, ENT_QUOTES|ENT_HTML5, 'UTF-8') o esc_html() en WP"
  },
  @{
    Name = "print-direct-input"
    Regex = 'print\s+\$_(GET|POST|REQUEST|COOKIE|SERVER)\['
    Severity = "high"
    Title = "print directo de input HTTP"
    Fix = "Usar htmlspecialchars / esc_html"
  },
  @{
    Name = "echo-no-escape-var"
    Regex = '<\?=\s*\$[a-zA-Z_][a-zA-Z0-9_]*\s*\?>'
    Severity = "medium"
    Title = "Short echo de variable sin escape evidente"
    Fix = "Revisar si la variable contiene input externo; usar htmlspecialchars o esc_html"
  },
  @{
    Name = "wp-echo-no-esc"
    Regex = 'echo\s+get_(post_meta|user_meta|option)\s*\('
    Severity = "medium"
    Title = "echo de meta/option WP sin escape"
    Fix = "Envolver en esc_html() o esc_attr() según contexto"
  },
  @{
    Name = "html-attr-no-esc"
    Regex = '\s(href|src|action|formaction)="<\?(=|php\s+echo)\s+\$'
    Severity = "high"
    Title = "Variable en atributo HTML sin escape"
    Fix = "Usar esc_attr() o esc_url() en WP, htmlspecialchars con ENT_QUOTES"
  },
  @{
    Name = "json-encode-missing-flags"
    Regex = 'json_encode\s*\(\s*\$[a-zA-Z_]+\s*\)(?!\s*,)'
    Severity = "low"
    Title = "json_encode sin flags de seguridad (XSS en contextos JS embebido)"
    Fix = "json_encode(`$x, JSON_HEX_TAG|JSON_HEX_AMP|JSON_HEX_APOS|JSON_HEX_QUOT)"
  },
  @{
    Name = "innerHTML-direct"
    Regex = '\.innerHTML\s*=\s*[^"`]*(\$_|input|location\.hash|document\.URL)'
    Severity = "high"
    Title = "innerHTML con input dinámico (XSS DOM-based)"
    Fix = "Usar textContent o sanitizar con DOMPurify"
  },
  @{
    Name = "document-write"
    Regex = 'document\.write\s*\('
    Severity = "medium"
    Title = "document.write — riesgo XSS si recibe input"
    Fix = "Reescribir con DOM manipulation segura"
  }
)

# PHP
Get-ChildItem -Path $Path -Recurse -Include *.php,*.phtml -ErrorAction SilentlyContinue |
  Where-Object { $_.FullName -notmatch '\\(vendor|node_modules|wp-includes|wp-admin)\\' } |
  ForEach-Object {
    $file = $_.FullName
    $relPath = $file.Substring($Path.Length).TrimStart('\','/')
    $lineNum = 0

    Get-Content $file -ErrorAction SilentlyContinue | ForEach-Object {
      $lineNum++
      $line = $_
      if ($line -match 'secure-audit:ignore') { return }

      foreach ($p in $patterns | Where-Object { $_.Name -notmatch 'innerHTML|document-write' }) {
        if ($line -match $p.Regex) {
          $id++
          $findings += [PSCustomObject]@{
            id = "XSS-{0:D3}" -f $id
            severity = $p.Severity
            title = $p.Title
            file = $relPath
            line = $lineNum
            snippet = $line.Trim().Substring(0, [Math]::Min(200, $line.Trim().Length))
            category = "xss"
            controls = @{
              iso27001 = @("A.8.27", "A.8.28")
              owasp = "A03:2021"
              incibe_decalogo = "p.6"
              rgpd = "Art. 32"
            }
            fix = @{ description = $p.Fix }
            effort = "S"
          }
        }
      }
    }
  }

# JS/TS para DOM XSS
Get-ChildItem -Path $Path -Recurse -Include *.js,*.ts,*.jsx,*.tsx -ErrorAction SilentlyContinue |
  Where-Object { $_.FullName -notmatch '\\(vendor|node_modules|\.next)\\' } |
  ForEach-Object {
    $file = $_.FullName
    $relPath = $file.Substring($Path.Length).TrimStart('\','/')
    $lineNum = 0

    Get-Content $file -ErrorAction SilentlyContinue | ForEach-Object {
      $lineNum++
      $line = $_

      foreach ($p in $patterns | Where-Object { $_.Name -match 'innerHTML|document-write' }) {
        if ($line -match $p.Regex) {
          $id++
          $findings += [PSCustomObject]@{
            id = "XSS-{0:D3}" -f $id
            severity = $p.Severity
            title = $p.Title
            file = $relPath
            line = $lineNum
            snippet = $line.Trim()
            category = "xss-dom"
            controls = @{
              iso27001 = @("A.8.28")
              owasp = "A03:2021"
            }
            fix = @{ description = $p.Fix }
            effort = "M"
          }
        }
      }
    }
  }

$findings | ConvertTo-Json -Depth 5
Write-Host "[scan-xss] Encontrados: $($findings.Count) hallazgos" -ForegroundColor Yellow
