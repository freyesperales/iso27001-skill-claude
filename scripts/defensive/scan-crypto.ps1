<#
.SYNOPSIS
  Detecta uso de criptografía débil en código PHP.
#>
param([string]$Path = ".")

$findings = @()
$id = 0

$patterns = @(
  @{
    Name = "md5-password"
    Regex = '(?i)(md5|sha1)\s*\([^)]*(password|passwd|pwd|pass)[^)]*\)'
    Severity = "critical"
    Title = "MD5/SHA1 usado para contraseñas"
    Fix = "Usar password_hash(`$pwd, PASSWORD_ARGON2ID) y password_verify para login"
  },
  @{
    Name = "mt_rand-token"
    Regex = '(?i)(mt_rand|rand|uniqid)\s*\([^)]*\)[^;]*(token|csrf|secret|key|nonce|session)'
    Severity = "high"
    Title = "Generador no-criptográfico para tokens/secretos"
    Fix = "Usar bin2hex(random_bytes(32))"
  },
  @{
    Name = "aes-ecb"
    Regex = "openssl_encrypt.*['\""]aes-\d+-ecb['\""]\)"
    Severity = "high"
    Title = "AES en modo ECB (inseguro)"
    Fix = "Usar AES-256-GCM con IV aleatorio"
  },
  @{
    Name = "hardcoded-key"
    Regex = '(?i)(api[_-]?key|secret[_-]?key|access[_-]?token|private[_-]?key)\s*=\s*["''][A-Za-z0-9+/=]{16,}["'']'
    Severity = "critical"
    Title = "Posible clave/secreto hardcoded"
    Fix = "Mover a `$_ENV o secret manager (Vault, GH Secrets, cPanel env)"
  },
  @{
    Name = "weak-hash-equals"
    Regex = '==\s*\$_(POST|GET|REQUEST|COOKIE)\[[^\]]+\]'
    Severity = "medium"
    Title = "Comparación insegura de hash/token (timing attack)"
    Fix = "Usar hash_equals(`$expected, `$received)"
  },
  @{
    Name = "des-3des"
    Regex = "openssl_encrypt.*['\""]des|['\""](3des|tripledes)"
    Severity = "high"
    Title = "Uso de DES/3DES (obsoleto)"
    Fix = "Migrar a AES-256-GCM"
  },
  @{
    Name = "openssl-cbc-no-mac"
    Regex = "openssl_encrypt.*['\""]aes-\d+-cbc['\""]\)"
    Severity = "medium"
    Title = "AES-CBC sin HMAC (vulnerable padding oracle)"
    Fix = "Migrar a AES-256-GCM o añadir HMAC explícito"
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
      if ($line -match '^\s*//' -or $line -match 'secure-audit:ignore') { return }

      foreach ($p in $patterns) {
        if ($line -match $p.Regex) {
          $id++
          $findings += [PSCustomObject]@{
            id = "CRY-{0:D3}" -f $id
            severity = $p.Severity
            title = $p.Title
            file = $relPath
            line = $lineNum
            snippet = $line.Trim().Substring(0, [Math]::Min(200, $line.Trim().Length))
            category = "cryptography"
            controls = @{
              iso27001 = @("A.8.24", "A.8.5")
              owasp = "A02:2021"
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

$findings | ConvertTo-Json -Depth 5
Write-Host "[scan-crypto] Encontrados: $($findings.Count) hallazgos" -ForegroundColor Yellow
