# Checklist 02 — Code Audit (scan estático)

> Ejecuta los scripts defensivos y consolida hallazgos.

## Scripts a ejecutar

### PHP siempre
| Script | Detecta | Control |
|---|---|---|
| `scripts/defensive/scan-sql-injection.ps1` | Concatenación SQL, `mysqli_query` con vars, `$wpdb->query` sin prepare | A.8.27, A.8.28, OWASP A03 |
| `scripts/defensive/scan-xss.ps1` | `echo $_GET`, `print $_POST`, falta de `htmlspecialchars`/`esc_*` | A.8.28, OWASP A03 |
| `scripts/defensive/scan-crypto.ps1` | `md5()`/`sha1()` con password, `mt_rand`/`uniqid` para tokens, AES-ECB | A.8.24, OWASP A02 |
| `scripts/defensive/scan-secrets.ps1` | Patrones de API keys, passwords hardcoded, tokens en código | A.8.4, A.8.24 |
| `scripts/defensive/scan-permissions.ps1` | Archivos 777, `.env` accesible vía HTTP, `.git/` público | A.8.9 |
| `scripts/defensive/scan-deps.ps1` | `composer audit`, `npm audit`, CVEs en deps | A.8.8, OWASP A06 |
| `scripts/defensive/scan-eval-deserialize.ps1` | `eval()`, `assert()`, `create_function()`, `unserialize($_*)` | A.8.28, OWASP A08 |
| `scripts/defensive/scan-file-upload.ps1` | `$_FILES['type']` confiado, ausencia de `finfo`, uploads en webroot | A.8.7, OWASP A04 |
| `scripts/defensive/scan-ssrf.ps1` | `file_get_contents($_GET)`, `curl_exec` con URL user | A.8.22, OWASP A10 |
| `scripts/defensive/scan-debug-leak.ps1` | `display_errors=On`, `WP_DEBUG=true`, `var_dump`/`print_r`/`dd()` en código de salida | A.8.9 |

### WordPress (si detectado)
| Script | Detecta | Control |
|---|---|---|
| `scripts/defensive/scan-wp.ps1` | `permission_callback => __return_true`, falta nonces, `current_user_can` ausente, `$wpdb->query` sin prepare, capabilities mal usadas | A.8.3, A.8.5, A.8.28 |

### Frontend / Hosting
| Script | Detecta | Control |
|---|---|---|
| `scripts/defensive/scan-headers.ps1` | Ausencia CSP, HSTS, X-Content-Type-Options, X-Frame-Options (requiere URL para probar) | A.8.9, A.8.24 |
| `scripts/defensive/scan-htaccess.ps1` | `.htaccess` sin bloquear `.env`, `.git`, sin HTTPS redirect | A.8.9 |

## Formato de hallazgo (JSON)

Cada script emite hallazgos en este formato:

```json
{
  "id": "SQL-001",
  "severity": "critical",
  "title": "SQL injection mediante concatenación",
  "file": "src/api/products.php",
  "line": 42,
  "snippet": "$pdo->query(\"SELECT * FROM products WHERE cat='$cat'\")",
  "category": "injection",
  "controls": {
    "iso27001": ["A.8.27", "A.8.28"],
    "owasp": "A03:2021",
    "incibe_decalogo": "p.6",
    "rgpd": "Art. 32"
  },
  "fix": {
    "description": "Usar PDO prepared statement",
    "snippet": "$stmt = $pdo->prepare('SELECT * FROM products WHERE cat = ?');\n$stmt->execute([$cat]);"
  },
  "effort": "S"
}
```

## Consolidación

Tras ejecutar todos los scripts, consolidar en `audits/<fecha>/01-code-findings.json` (array).

## Reglas de scoring

- **Crítico**: SQLi/RCE/auth bypass demostrable, secretos en repo público, sin TLS
- **Alto**: XSS almacenado, IDOR, deserialization, sin MFA admin, CVE crítico en dep activa
- **Medio**: XSS reflejado, falta headers, dep con CVE medio, `display_errors=On` en non-prod
- **Bajo**: hardening menor, dep desactualizada sin CVE, código muerto

## Falsos positivos

Si el código tiene un comentario `// secure-audit:ignore` en la línea, se omite el hallazgo. Documentar en informe los ignorados con razón.

## Output

Salida final: `audits/<fecha>/01-code-findings.json` + resumen en markdown con tabla:

| ID | Severidad | Archivo:línea | Título | Control |
|---|---|---|---|---|
