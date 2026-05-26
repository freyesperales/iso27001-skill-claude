# Pull Request Template

> Copiar este archivo a `.github/PULL_REQUEST_TEMPLATE.md` del repo.

## Descripción

<!-- Qué hace este PR. Una a tres frases. -->

## Tipo de cambio

- [ ] 🐛 Bug fix (no-breaking)
- [ ] ✨ Nueva funcionalidad (no-breaking)
- [ ] 💥 Breaking change
- [ ] 📚 Documentación
- [ ] 🔧 Refactor (sin cambio funcional)
- [ ] 🔒 Mejora de seguridad
- [ ] ⚡ Mejora de rendimiento
- [ ] 🧪 Tests

## Issue relacionado

<!-- Closes #XXX -->

## Checklist de seguridad (obligatorio)

### Validación de entrada
- [ ] Toda entrada de usuario es validada server-side
- [ ] Validación tipo + longitud + formato + rango
- [ ] Whitelist preferida sobre blacklist

### Inyección
- [ ] Queries SQL usan prepared statements (PDO, `$wpdb->prepare`)
- [ ] No hay concatenación de input en queries
- [ ] Si se usa shell: `escapeshellarg` + whitelist
- [ ] No hay `eval()`, `assert()`, `create_function()`
- [ ] No hay `unserialize()` de input no confiable

### Output / XSS
- [ ] Output HTML pasa por `htmlspecialchars` o `esc_html`
- [ ] Atributos HTML escapados (`esc_attr`)
- [ ] URLs validadas (`esc_url`, `FILTER_VALIDATE_URL`)
- [ ] JSON output con `json_encode` (no concatenación)

### Autenticación / Autorización
- [ ] Endpoints sensibles verifican autenticación
- [ ] Endpoints verifican autorización (ownership o rol)
- [ ] Passwords con `password_hash()` (Argon2id/BCRYPT)
- [ ] Tokens con `random_bytes()`, nunca `rand`/`mt_rand`/`uniqid`
- [ ] Si REST API: `permission_callback` real, no `__return_true`

### Sesiones
- [ ] `session_regenerate_id(true)` en login/cambio privilegio
- [ ] Cookies con `HttpOnly + Secure + SameSite`

### CSRF
- [ ] Formularios POST/PUT/DELETE con token CSRF
- [ ] En WordPress: `wp_nonce_field` + `wp_verify_nonce`

### Criptografía
- [ ] Sin `md5`/`sha1` para passwords
- [ ] Sin AES-ECB
- [ ] Claves NO hardcoded — vienen de `.env` o vault

### Archivos
- [ ] Uploads validados (MIME real con `finfo`, no `$_FILES['type']`)
- [ ] Extensiones whitelist
- [ ] Almacenados fuera de webroot o con `.htaccess` que bloquee ejecución
- [ ] Tamaño limitado
- [ ] Path traversal prevention (`basename`, validar paths)

### Errores
- [ ] No exponer stack traces en producción
- [ ] No loguear: passwords, tokens, PAN, datos sensibles
- [ ] Errores capturados, no `@` para silenciar

### Configuración
- [ ] No `.env` en este PR
- [ ] No claves API en código
- [ ] `.gitignore` cubre archivos sensibles
- [ ] Dependencias añadidas pasaron `composer audit` / `npm audit`

### Tests
- [ ] Tests añadidos para el cambio
- [ ] CI pasa en local
- [ ] Cobertura no decrece significativamente

### Documentación
- [ ] CHANGELOG actualizado si user-facing
- [ ] Comentarios en código solo donde el WHY no es obvio
- [ ] README actualizado si setup cambia
- [ ] Migration documentada si cambia BD

## Plan de rollback

<!-- Cómo deshacer este cambio si falla. Comando o pasos. -->

## Capturas (si UI)

<!-- Imágenes del cambio -->

## Reviewer notes

<!-- Cosas que el revisor debe mirar con especial atención -->
