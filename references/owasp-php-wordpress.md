# Reglas de Seguridad Web para PHP + MySQL (OWASP + WordPress)

## 1. OWASP Top 10 (2021, vigente)

### A01:2021 — Broken Access Control
**Vectores PHP**: IDOR (`?id=123` sin validar ownership), endpoints admin sin verificar rol, path traversal en `include`, JWT/cookies manipulables, CORS permisivo.

Vulnerable:
```php
$id = $_GET['user_id'];
$user = $pdo->query("SELECT * FROM users WHERE id=$id")->fetch();
echo json_encode($user);
```
Correcto:
```php
$id = (int)$_GET['user_id'];
if ($id !== $_SESSION['user_id'] && !current_user_is_admin()) {
    http_response_code(403); exit;
}
$stmt = $pdo->prepare("SELECT * FROM users WHERE id=?");
$stmt->execute([$id]);
```
**Checklist**: verificar ownership en cada endpoint; deny-by-default; centralizar autorización; rate-limit a APIs; rechazar `..` en paths.

### A02:2021 — Cryptographic Failures
**Vectores**: `md5()`/`sha1()` para passwords, AES-ECB, claves hardcoded, TLS opcional, datos sensibles en logs.

Vulnerable:
```php
$hash = md5($password);
$cipher = openssl_encrypt($data, 'AES-128-ECB', $key);
```
Correcto:
```php
$hash = password_hash($password, PASSWORD_ARGON2ID);
$iv = random_bytes(12);
$cipher = openssl_encrypt($data, 'aes-256-gcm', $key, OPENSSL_RAW_DATA, $iv, $tag);
```

### A03:2021 — Injection
Vulnerable:
```php
$user = $_POST['user'];
mysqli_query($conn, "SELECT * FROM users WHERE name='$user'");
shell_exec("convert ".$_GET['file']);
```
Correcto:
```php
$stmt = $pdo->prepare("SELECT * FROM users WHERE name = ?");
$stmt->execute([$_POST['user']]);
$file = escapeshellarg(basename($_GET['file']));
shell_exec("convert $file");
```

### A04:2021 — Insecure Design
Lógica de negocio sin límites. Documentar threat model; límites de negocio (intentos, montos, frecuencias); pruebas de abuso.

### A05:2021 — Security Misconfiguration
Correcto en `php.ini`:
```ini
display_errors = Off
log_errors = On
expose_php = Off
```
Bloquear `.git`, `.env`, `composer.json` por web; `Options -Indexes`.

### A06:2021 — Vulnerable and Outdated Components
PHP soportado (8.2+); `composer audit` en CI; `roave/security-advisories` como dep; auto-updates WP minor; SBOM.

### A07:2021 — Identification and Authentication Failures
Correcto:
```php
if (password_verify($pwd, $hash)) {
    session_regenerate_id(true);
    $_SESSION['uid'] = $id;
}
```
MFA disponible; lockout exponencial; cookies `HttpOnly; Secure; SameSite=Lax|Strict`; tokens con `random_bytes(32)`.

### A08:2021 — Software and Data Integrity Failures
Vulnerable:
```php
$obj = unserialize($_COOKIE['data']); // RCE potencial
```
Correcto:
```php
$obj = json_decode($_COOKIE['data'], true, 5, JSON_THROW_ON_ERROR);
```
Firmar artefactos; integridad de plugins (sha256); SRI en `<script>` externos.

### A09:2021 — Security Logging and Monitoring Failures
Log de auth (éxito/fallo), cambios de privilegio, accesos a datos sensibles; centralizar (syslog/ELK); retención RGPD; sin contraseñas/tokens en logs; alertas en patrones anómalos.

### A10:2021 — SSRF
Vulnerable:
```php
$img = file_get_contents($_POST['avatar_url']);
```
Whitelist; bloquear IPs internas tras resolución; deshabilitar wrappers `file://`, `phar://`, `gopher://`.

---

## 2. OWASP ASVS (v4.0.3)

**Niveles**:
- **L1**: baseline, apps de bajo riesgo
- **L2 (recomendado)**: apps con datos personales, transacciones — baseline mínimo web pública (RGPD lo exige de facto)
- **L3**: críticos (salud, banca)

**Categorías V1–V14**:
| | Categoría | Foco |
|---|---|---|
| V1 | Architecture | Threat modeling, SDLC seguro |
| V2 | Authentication | Passwords, MFA, recuperación |
| V3 | Session Management | Cookies, timeouts, regeneración |
| V4 | Access Control | Autorización por rol/ownership |
| V5 | Validation/Sanitization | Input/output encoding |
| V6 | Cryptography | Algoritmos, gestión de claves |
| V7 | Error Handling/Logging | Sin info leak, auditoría |
| V8 | Data Protection | PII, retención, borrado |
| V9 | Communications | TLS, certs, HSTS |
| V10 | Malicious Code | Backdoors, deps |
| V11 | Business Logic | Anti-abuse, límites |
| V12 | Files and Resources | Upload, paths |
| V13 | API/Web Service | REST/GraphQL/SOAP |
| V14 | Configuration | Hardening, secrets, headers |

Baseline L2 obligatorio: V2, V3, V4, V5, V6, V7, V8, V9, V12, V14.

---

## 3. OWASP Cheat Sheets (PHP/MySQL)

### SQL Injection
- Siempre PDO con `prepare()`+`execute([])` o `mysqli` con `bind_param`.
- Nunca concatenar input ni siquiera "validado".
- Identificadores dinámicos → whitelist.
- `mysqli_real_escape_string` último recurso con `set_charset('utf8mb4')`.
- DB user privilegios mínimos.

### XSS
- Output encoding por **contexto**:
  - HTML body → `htmlspecialchars($x, ENT_QUOTES|ENT_HTML5, 'UTF-8')`
  - Atributo → mismo + comillas
  - JS → `json_encode($x, JSON_HEX_TAG|JSON_HEX_AMP|JSON_HEX_APOS|JSON_HEX_QUOT)`
  - URL → `urlencode` / `rawurlencode`
  - CSS → whitelist
- CSP estricta como defensa en profundidad.
- HTML rico: HTMLPurifier o `wp_kses`.

### CSRF
- Token por sesión/request en formularios state-changing.
- `SameSite=Lax` default, `Strict` para acciones críticas.
- Validar `Origin`/`Referer` en POST.
```php
if (!hash_equals($_SESSION['csrf'], $_POST['csrf'])) { http_response_code(419); exit; }
```

### Authentication
- `password_hash($p, PASSWORD_ARGON2ID)` (fallback BCRYPT cost ≥ 12).
- `password_verify` + `password_needs_rehash`.
- Rate-limit por IP+usuario; lockout temporal exponencial.
- Recuperación: token random 32 bytes, expira 1h, single-use.
- MFA TOTP recomendado.

### Session Management
- `session.cookie_httponly=1`, `cookie_secure=1`, `cookie_samesite=Lax`.
- `session.use_strict_mode=1`, `use_only_cookies=1`.
- `session_regenerate_id(true)` en cambio de privilegio.
- Idle timeout 15–30 min + absoluto 8h.

### File Upload
- Whitelist de extensiones Y MIME real (`finfo_file`).
- Renombrar a `bin2hex(random_bytes(16)).ext`.
- Fuera del webroot o `.htaccess` que niegue ejecución.
- Antivirus (ClamAV) si aplica.
- Imágenes: re-procesar con GD/Imagick.

```php
$mime = (new finfo(FILEINFO_MIME_TYPE))->file($_FILES['f']['tmp_name']);
if (!in_array($mime, ['image/jpeg','image/png'], true)) exit;
```

### Input Validation
- Whitelist > blacklist.
- `filter_var` con `FILTER_VALIDATE_*`.
- Server-side aunque haya cliente.

### HTTP Security Headers
| Header | Valor |
|---|---|
| `Strict-Transport-Security` | `max-age=31536000; includeSubDomains; preload` |
| `Content-Security-Policy` | `default-src 'self'; script-src 'self'; object-src 'none'; frame-ancestors 'none'; base-uri 'self'` |
| `X-Frame-Options` | `DENY` |
| `X-Content-Type-Options` | `nosniff` |
| `Referrer-Policy` | `strict-origin-when-cross-origin` |
| `Permissions-Policy` | `geolocation=(), camera=(), microphone=()` |
| `Cross-Origin-Opener-Policy` | `same-origin` |

### Cryptographic Storage
- Passwords: Argon2id > BCRYPT. Nunca MD5/SHA1/SHA256 directo.
- Datos sensibles: `sodium_crypto_secretbox` o AES-256-GCM con IV único.
- Claves en env vars o KMS, nunca en repo.
- Tokens: `random_bytes()` CSPRNG, no `rand()`/`mt_rand()`/`uniqid()`.

---

## 4. WordPress Security

### Nonces
```php
wp_nonce_field('miapp_save_product', '_miapp_nonce');
if (!wp_verify_nonce($_POST['_miapp_nonce'] ?? '', 'miapp_save_product')) wp_die('CSRF');
```

### Capabilities
```php
if (!current_user_can('edit_post', $post_id)) wp_die('403');
```

### Sanitización (input) y escape (output)
| Función | Uso |
|---|---|
| `sanitize_text_field` | input texto plano |
| `sanitize_email`, `sanitize_key`, `sanitize_title` | inputs específicos |
| `wp_kses_post` / `wp_kses` | HTML controlado |
| `absint`, `(int)` | enteros |
| `esc_html` | output en HTML body |
| `esc_attr` | output en atributos |
| `esc_url` | URLs en `href`/`src` |
| `wp_json_encode` | output JSON |
| `esc_textarea` | textarea |

### DB
```php
$wpdb->prepare("SELECT * FROM {$wpdb->prefix}orders WHERE id=%d AND status=%s", $id, $status);
```
Nunca `$wpdb->query("...$var")`.

### REST API
```php
register_rest_route('miapp/v1', '/orders', [
  'methods' => 'POST',
  'callback' => 'miapp_create_order',
  'permission_callback' => fn() => current_user_can('manage_woocommerce'),
]);
```
**Nunca** `'permission_callback' => '__return_true'` en endpoints con datos.

### Hardening `wp-config.php`
```php
define('DISALLOW_FILE_EDIT', true);
define('DISALLOW_FILE_MODS', true);
define('FORCE_SSL_ADMIN', true);
define('WP_DEBUG', false);
define('WP_DEBUG_DISPLAY', false);
// SALTs únicas desde https://api.wordpress.org/secret-key/1.1/salt/
```
Permisos: 644/755, **440** `wp-config.php`. Prefix custom. Bloquear `xmlrpc.php`. Limit Login Attempts. 2FA admin.

---

## 5. Composer / Dependencias

- `composer audit` en CI (exit 0).
- `roave/security-advisories: dev-latest` como `require-dev`.
- `composer.lock` siempre commiteado.
- Renovate/Dependabot.
- `composer install --no-dev --classmap-authoritative` en prod.

---

## Checklist global ejecutable

1. **SQL injection**: grep `query.*\$`, `mysqli_query.*\$`, `$wpdb->query.*\$`
2. **XSS**: `echo`/`print` de `$_GET`/`$_POST`/`$_REQUEST` sin escape
3. **CSRF**: formularios POST sin token / `wp_nonce_field`
4. **Auth**: `md5`/`sha1` cerca de `password`; ausencia de `password_hash`/`password_verify`
5. **Sesión**: `session_start` sin flags; falta de `session_regenerate_id`
6. **Upload**: confiar en `$_FILES['type']`
7. **Cripto**: `mt_rand`/`rand`/`uniqid` para tokens; AES-ECB; claves hardcoded
8. **Deserialización**: `unserialize($_*)`
9. **SSRF**: `file_get_contents`/`curl_exec` con input directo
10. **Headers**: ausencia de CSP/HSTS/X-Content-Type-Options
11. **Errores**: `display_errors=On`; `@` suppressors
12. **WP**: `permission_callback => __return_true`; `$wpdb->query` sin `prepare`
13. **Composer**: `composer audit` findings; PHP EOL
14. **Config**: `.env`, `.git`, `composer.json` accesibles vía HTTP
15. **Logging**: ausencia de auditoría auth; passwords/tokens en logs

### Mapeo normativo
- **ISO 27001 A.8.25–A.8.28** ↔ ASVS V1, V14
- **ISO 27001 A.5.34** ↔ RGPD Art. 25, 32 ↔ ASVS V8
- **RGPD Art. 32** ↔ ASVS V6, V8, V9
- **RGPD Art. 33–34** ↔ ASVS V7 + plan respuesta
