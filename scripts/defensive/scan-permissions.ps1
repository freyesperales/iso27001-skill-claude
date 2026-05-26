<#
.SYNOPSIS
  Verifica permisos de archivos sensibles y existencia de archivos peligrosos accesibles.

.NOTES
  En Windows los permisos son ACL no octal — esta versión detecta exposición HTTP típica
  y archivos sensibles en webroot. Para Linux usar la versión .sh.
#>
param([string]$Path = ".")

$findings = @()
$id = 0

# 1. Archivos sensibles que NO deberían estar en webroot
$dangerousInWebroot = @(
  @{ Pattern = ".env*"; Severity = "critical"; Title = ".env accesible vía web" },
  @{ Pattern = ".git"; Severity = "critical"; Title = "Carpeta .git en webroot" },
  @{ Pattern = "*.sql"; Severity = "high"; Title = "Dump SQL en webroot" },
  @{ Pattern = "*.dump"; Severity = "high"; Title = "Dump en webroot" },
  @{ Pattern = "*.bak"; Severity = "high"; Title = "Backup en webroot" },
  @{ Pattern = "*.old"; Severity = "medium"; Title = "Archivo .old en webroot" },
  @{ Pattern = "*.orig"; Severity = "medium"; Title = "Archivo .orig en webroot" },
  @{ Pattern = "*.swp"; Severity = "medium"; Title = "Archivo .swp en webroot (editor temp)" },
  @{ Pattern = "phpinfo.php"; Severity = "high"; Title = "phpinfo.php accesible" },
  @{ Pattern = "info.php"; Severity = "high"; Title = "info.php accesible" },
  @{ Pattern = "test.php"; Severity = "medium"; Title = "test.php en webroot" },
  @{ Pattern = "adminer.php"; Severity = "high"; Title = "Adminer en webroot" },
  @{ Pattern = "phpmyadmin"; Severity = "medium"; Title = "phpmyadmin en webroot" },
  @{ Pattern = ".DS_Store"; Severity = "low"; Title = ".DS_Store (revela estructura)" },
  @{ Pattern = ".idea"; Severity = "low"; Title = ".idea/ (IDE)" },
  @{ Pattern = ".vscode"; Severity = "low"; Title = ".vscode/ (IDE)" },
  @{ Pattern = "id_rsa"; Severity = "critical"; Title = "Clave SSH privada en webroot" },
  @{ Pattern = "*.pem"; Severity = "high"; Title = "Archivo .pem en webroot" },
  @{ Pattern = "*.p12"; Severity = "high"; Title = "Archivo .p12 en webroot" },
  @{ Pattern = "*.pfx"; Severity = "high"; Title = "Archivo .pfx en webroot" }
)

# Detectar webroot heurísticamente
$webrootCandidates = @(
  "$Path\public",
  "$Path\public_html",
  "$Path\web",
  "$Path\www",
  "$Path\htdocs",
  $Path  # default
)

$webroot = $webrootCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1

foreach ($d in $dangerousInWebroot) {
  $found = Get-ChildItem -Path $webroot -Filter $d.Pattern -Recurse -Force -ErrorAction SilentlyContinue |
    Where-Object { $_.FullName -notmatch '\\(vendor|node_modules|\.next|\.git\\objects)\\' } |
    Select-Object -First 5

  foreach ($f in $found) {
    $id++
    $findings += [PSCustomObject]@{
      id = "PERM-{0:D3}" -f $id
      severity = $d.Severity
      title = $d.Title
      file = $f.FullName.Substring($Path.Length).TrimStart('\','/')
      line = 0
      snippet = $f.Name
      category = "exposed-file"
      controls = @{
        iso27001 = @("A.8.9", "A.8.4")
        owasp = "A05:2021"
        rgpd = "Art. 32"
      }
      fix = @{
        description = "Mover fuera de webroot O añadir bloqueo en .htaccess/nginx.conf"
      }
      effort = "S"
    }
  }
}

# 2. Verificar .htaccess bloquea archivos sensibles
$htaccess = Get-ChildItem -Path $webroot -Filter ".htaccess" -ErrorAction SilentlyContinue | Select-Object -First 1
if ($htaccess) {
  $htContent = Get-Content $htaccess.FullName -Raw -ErrorAction SilentlyContinue
  $shouldBlock = @('\.env', '\.git', 'wp-config\.php', 'composer\.(json|lock)', '\.sql')
  foreach ($pattern in $shouldBlock) {
    if ($htContent -notmatch [regex]::Escape($pattern.Replace('\\','\'))) {
      $id++
      $findings += [PSCustomObject]@{
        id = "PERM-{0:D3}" -f $id
        severity = "medium"
        title = ".htaccess no bloquea explícitamente: $pattern"
        file = $htaccess.FullName.Substring($Path.Length).TrimStart('\','/')
        line = 0
        snippet = ""
        category = "configuration"
        controls = @{ iso27001 = @("A.8.9") }
        fix = @{ description = "Añadir bloque <FilesMatch> para denegar acceso. Ver templates/htaccess-hardened.txt" }
        effort = "S"
      }
    }
  }
} elseif ($webroot) {
  $id++
  $findings += [PSCustomObject]@{
    id = "PERM-{0:D3}" -f $id
    severity = "medium"
    title = "No hay .htaccess en webroot (si Apache)"
    file = "(webroot)"
    line = 0
    snippet = ""
    category = "configuration"
    controls = @{ iso27001 = @("A.8.9") }
    fix = @{ description = "Crear .htaccess desde templates/htaccess-hardened.txt" }
    effort = "S"
  }
}

$findings | ConvertTo-Json -Depth 5
Write-Host "[scan-permissions] Encontrados: $($findings.Count) hallazgos" -ForegroundColor Yellow
