<#
.SYNOPSIS
  Detecta secretos hardcoded en código (API keys, passwords, tokens).

.NOTES
  Fallback en PowerShell. Para uso serio integrar gitleaks o detect-secrets.
#>
param([string]$Path = ".")

$findings = @()
$id = 0

$patterns = @(
  @{
    Name = "aws-access-key"
    Regex = 'AKIA[0-9A-Z]{16}'
    Severity = "critical"
    Title = "AWS Access Key ID"
  },
  @{
    Name = "aws-secret"
    Regex = '(?i)aws_secret_access_key.*[A-Za-z0-9/+=]{40}'
    Severity = "critical"
    Title = "AWS Secret Access Key"
  },
  @{
    Name = "google-api"
    Regex = 'AIza[0-9A-Za-z\-_]{35}'
    Severity = "critical"
    Title = "Google API Key"
  },
  @{
    Name = "stripe-key"
    Regex = '(sk_live|rk_live|pk_live)_[0-9a-zA-Z]{24,}'
    Severity = "critical"
    Title = "Stripe Live Key"
  },
  @{
    Name = "github-token"
    Regex = '(ghp|gho|ghu|ghs|ghr)_[0-9A-Za-z]{36}'
    Severity = "critical"
    Title = "GitHub Personal Access Token"
  },
  @{
    Name = "slack-token"
    Regex = 'xox[baprs]-[0-9]+-[0-9]+-[0-9]+-[a-zA-Z0-9]+'
    Severity = "critical"
    Title = "Slack Token"
  },
  @{
    Name = "private-key-block"
    Regex = '-----BEGIN (RSA|EC|OPENSSH|DSA|PGP) PRIVATE KEY-----'
    Severity = "critical"
    Title = "Bloque de clave privada"
  },
  @{
    Name = "generic-password-assignment"
    Regex = "(?i)(password|passwd|pwd|secret|api_key|access_token|auth_token)\s*=\s*['""][^'""\s]{8,}['""]"
    Severity = "high"
    Title = "Posible password/secret hardcoded"
  },
  @{
    Name = "jwt-token"
    Regex = 'eyJ[A-Za-z0-9_-]+\.eyJ[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+'
    Severity = "high"
    Title = "Posible JWT en código"
  },
  @{
    Name = "db-url"
    Regex = '(mysql|mariadb|postgres|postgresql|mongodb)://[^:]+:[^@]+@'
    Severity = "critical"
    Title = "URL de BD con credenciales embebidas"
  }
)

$exts = @('*.php','*.js','*.ts','*.jsx','*.tsx','*.py','*.rb','*.go','*.java','*.yml','*.yaml','*.json','*.env*','*.config','*.conf','*.ini','*.xml','*.sh','*.ps1','*.txt','*.md')

Get-ChildItem -Path $Path -Recurse -Include $exts -ErrorAction SilentlyContinue |
  Where-Object { $_.FullName -notmatch '\\(vendor|node_modules|\.next|\.git|dist|build)\\' } |
  Where-Object { $_.Length -lt 1MB } |
  ForEach-Object {
    $file = $_.FullName
    $relPath = $file.Substring($Path.Length).TrimStart('\','/')
    $lineNum = 0

    Get-Content $file -ErrorAction SilentlyContinue | ForEach-Object {
      $lineNum++
      $line = $_
      if ($line.Length -gt 500) { return }  # skip minified
      if ($line -match 'EXAMPLE|PLACEHOLDER|XXXXX|YYYYY|sk_test|pk_test|123456789ABCDEFG') { return }

      foreach ($p in $patterns) {
        if ($line -match $p.Regex) {
          $id++
          # Enmascarar el match
          $match = $matches[0]
          $masked = if ($match.Length -gt 10) { $match.Substring(0,5) + "***" + $match.Substring($match.Length-3) } else { "***" }

          $findings += [PSCustomObject]@{
            id = "SEC-{0:D3}" -f $id
            severity = $p.Severity
            title = $p.Title
            file = $relPath
            line = $lineNum
            snippet = "($masked)"
            category = "secrets"
            controls = @{
              iso27001 = @("A.8.4", "A.8.24")
              owasp = "A05:2021"
              rgpd = "Art. 32"
            }
            fix = @{
              description = "ROTAR INMEDIATAMENTE el secreto expuesto. Moverlo a `$_ENV o secret manager. Eliminar de historia git con git-filter-repo."
            }
            effort = "S"
          }
        }
      }
    }
  }

$findings | ConvertTo-Json -Depth 5
Write-Host "[scan-secrets] Encontrados: $($findings.Count) posibles secretos" -ForegroundColor Yellow
if ($findings.Count -gt 0) {
  Write-Host "⚠️ ROTAR INMEDIATAMENTE cualquier secreto real expuesto." -ForegroundColor Red
}
