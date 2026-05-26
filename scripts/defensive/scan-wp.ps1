<#
.SYNOPSIS
  Auditoría específica WordPress — nonces, capabilities, permission_callback, $wpdb.
#>
param([string]$Path = ".")

$findings = @()
$id = 0

# Solo correr si parece WP
$isWp = Test-Path "$Path\wp-config.php" -ErrorAction SilentlyContinue
if (-not $isWp) {
  $isWp = (Get-ChildItem -Path $Path -Recurse -Include "wp-config.php" -ErrorAction SilentlyContinue | Select-Object -First 1)
}
if (-not $isWp) {
  Write-Host "[scan-wp] No es proyecto WordPress, saltando." -ForegroundColor Gray
  "[]" | Write-Output
  return
}

$patterns = @(
  @{
    Name = "rest-no-permission-callback"
    Regex = "register_rest_route\s*\("
    Context = "(?s).{0,500}'permission_callback'\s*=>\s*['""]__return_true['""]"
    Severity = "critical"
    Title = "register_rest_route con permission_callback => __return_true"
    Fix = "Implementar callback real: fn() => current_user_can('cap_específica')"
  },
  @{
    Name = "wpdb-query-concat"
    Regex = '\$wpdb->query\s*\(\s*"[^"]*\$'
    Severity = "critical"
    Title = "wpdb->query con concatenación"
    Fix = "`$wpdb->prepare('SQL con %s, %d', `$var1, `$var2)"
  },
  @{
    Name = "wpdb-getvar-no-prepare"
    Regex = '\$wpdb->(get_var|get_row|get_results|get_col)\s*\(\s*"[^"]*\$'
    Severity = "critical"
    Title = "wpdb get_* con concatenación"
    Fix = "Envolver con prepare()"
  },
  @{
    Name = "is-admin-as-auth"
    Regex = '(?<!\!)is_admin\s*\(\s*\)\s*(\)|\)\s*&&|\)\s*\|\|)'
    Severity = "high"
    Title = "is_admin() usado como check de autorización"
    Fix = "is_admin() solo indica contexto admin, no permisos. Usar current_user_can()"
  },
  @{
    Name = "missing-nonce-form"
    Regex = '<form[^>]*method=["'']?post["'']?'
    Severity = "medium"
    Title = "Form POST — verificar que tiene wp_nonce_field"
    Fix = "wp_nonce_field('action_name', '_nonce_field') + wp_verify_nonce en handler"
  },
  @{
    Name = "wp-debug-true"
    Regex = "define\s*\(\s*['""]WP_DEBUG['""]\s*,\s*true\s*\)"
    Severity = "high"
    Title = "WP_DEBUG = true (peligroso en producción)"
    Fix = "Establecer false en producción"
  },
  @{
    Name = "xmlrpc-enabled"
    Regex = "(?<!disable_)xmlrpc"
    Severity = "low"
    Title = "Verificar si xmlrpc.php está expuesto"
    Fix = "Si no se usa: add_filter('xmlrpc_enabled', '__return_false')"
  },
  @{
    Name = "disallow-file-edit-missing"
    Regex = "DISALLOW_FILE_EDIT"
    Severity = "info"
    Title = "DISALLOW_FILE_EDIT presente en wp-config (bueno)"
    Fix = ""
  }
)

Get-ChildItem -Path $Path -Recurse -Include *.php -ErrorAction SilentlyContinue |
  Where-Object { $_.FullName -notmatch '\\(vendor|node_modules|wp-includes|wp-admin)\\' } |
  ForEach-Object {
    $file = $_.FullName
    $relPath = $file.Substring($Path.Length).TrimStart('\','/')

    $content = Get-Content $file -Raw -ErrorAction SilentlyContinue
    if (-not $content) { return }

    # Patrón especial con contexto multilinea (register_rest_route)
    if ($content -match "register_rest_route") {
      $blocks = [regex]::Matches($content, "register_rest_route\s*\([\s\S]*?\)\s*;")
      foreach ($block in $blocks) {
        if ($block.Value -match "permission_callback['""\s]*=>['""\s]*__return_true|permission_callback['""\s]*=>['""\s]*'__return_true'") {
          $id++
          $lineNum = ($content.Substring(0, $block.Index) -split "`n").Count
          $findings += [PSCustomObject]@{
            id = "WP-{0:D3}" -f $id
            severity = "critical"
            title = "REST route sin permission_callback (acceso anónimo)"
            file = $relPath
            line = $lineNum
            snippet = $block.Value.Substring(0, [Math]::Min(300, $block.Value.Length))
            category = "wordpress-auth"
            controls = @{
              iso27001 = @("A.8.3", "A.8.5")
              owasp = "A01:2021"
              incibe_decalogo = "p.2"
            }
            fix = @{ description = "permission_callback => fn() => current_user_can('manage_options') o cap específica" }
            effort = "S"
          }
        }
      }
    }

    # Patrones lineales
    $lineNum = 0
    foreach ($lineRaw in ($content -split "`n")) {
      $lineNum++
      $line = $lineRaw
      if ($line -match '^\s*//' -or $line -match 'secure-audit:ignore') { continue }

      foreach ($p in $patterns | Where-Object { $_.Name -notin @('rest-no-permission-callback','disallow-file-edit-missing','missing-nonce-form') }) {
        if ($line -match $p.Regex) {
          $id++
          $findings += [PSCustomObject]@{
            id = "WP-{0:D3}" -f $id
            severity = $p.Severity
            title = $p.Title
            file = $relPath
            line = $lineNum
            snippet = $line.Trim().Substring(0, [Math]::Min(200, $line.Trim().Length))
            category = "wordpress"
            controls = @{
              iso27001 = @("A.8.5", "A.8.28")
              owasp = "A01:2021"
            }
            fix = @{ description = $p.Fix }
            effort = "S"
          }
        }
      }
    }
  }

$findings | ConvertTo-Json -Depth 5
Write-Host "[scan-wp] Encontrados: $($findings.Count) hallazgos" -ForegroundColor Yellow
