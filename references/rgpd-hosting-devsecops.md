# RGPD/LOPDGDD + Hosting Hardening + DevSecOps para PHP/MySQL

## PARTE 1 — RGPD/LOPDGDD para desarrolladores

### 1.1 Bases legales (art. 6 RGPD)
- Casillas pre-marcadas **ilegales** (STJUE Planet49, 2019). Opt-in activo, granular, específico.
- Un consentimiento por finalidad. Separar checkboxes.
- Texto claro, sin enlaces obligatorios para entender.
- Almacenar prueba: tabla `consents` con `user_id, purpose, version_text, timestamp, ip, ua, withdrawn_at`.
- Retirar consentimiento tan fácil como darlo (art. 7.3).

### 1.2 Información obligatoria (art. 13/14)
Antes de formulario, capa básica + enlace a completa:
1. Identidad del responsable (razón social, NIF, dirección, email)
2. DPO si existe
3. Finalidad + base legal
4. Destinatarios
5. Plazo de conservación
6. Derechos ARSOPL
7. Reclamación AEPD
8. Transferencias internacionales
9. Decisiones automatizadas/profiling

### 1.3 Derechos ARSOPL — endpoints

| Derecho | Endpoint | Implementación |
|---|---|---|
| Acceso (15) | `GET /api/me/data-export` | JSON/CSV con MFA o token email |
| Rectificación (16) | `PATCH /api/me/profile` | Update directo |
| Supresión (17) | `DELETE /api/me/account` | Borrado real o anonimización irreversible |
| Oposición (21) | `POST /api/me/preferences/marketing-opt-out` | Flag boolean |
| Portabilidad (20) | `GET /api/me/data-export?format=json` | Formato estructurado |
| Limitación (18) | Flag `account_restricted` | Suspende tratamiento |

Plazo legal: **1 mes** (ampliable a 3). Loguear en tabla `gdpr_requests`.

### 1.4 Cifrado y seudonimización (art. 32)
- Tránsito: TLS 1.2+ obligatorio.
- Reposo: backups cifrados (GPG/age), columnas sensibles AES-256.
- Passwords: `password_hash` con `PASSWORD_ARGON2ID` o bcrypt cost 12+.
- Tokens sesión: `random_bytes(32)`, httpOnly, Secure, SameSite=Lax.

### 1.5 Registro Actividades Tratamiento (art. 30)
Obligatorio si >250 empleados o tratamientos no ocasionales. Plantilla "Facilita RGPD" de AEPD.

### 1.6 Brechas (art. 33/34)
- **AEPD en 72h** desde conocimiento.
- Afectados si alto riesgo.
- Loguear: login fallidos, accesos admin, queries inusuales, descargas masivas, cambios permisos.
- Documentar toda brecha aunque no se notifique.

### 1.7 DPIA (art. 35)
Obligatoria si: scoring/perfilado sistemático, datos especiales a gran escala, observación zona pública, listas AEPD.

### 1.8 Cookies (Guía AEPD julio 2023)
- Banner antes de instalar cookies no técnicas.
- **Aceptar/Rechazar mismo nivel visual** (mismo color, tamaño, jerarquía).
- Seguir navegando ≠ consentimiento.
- Scroll ≠ consentimiento.
- Cookie walls prohibidos salvo alternativa equivalente.
- Renovación cada 24 meses máximo.
- Registrar consentimiento (versión, fecha, opciones).

### 1.9 Transferencias internacionales
- EEUU: EU-US Data Privacy Framework (2023), verificar proveedor certificado.
- Otros: SCC + medidas suplementarias (cifrado E2E).
- Documentar en política: qué proveedor, qué país, qué garantía.

### 1.10 Encargados (art. 28)
Contrato de encargo con: objeto, duración, finalidad, tipo datos, obligaciones, confidencialidad, medidas seguridad, subencargados, ARSOPL, devolución/supresión, auditoría.

---

## PARTE 2 — Hardening hosting (cPanel + VPS)

### 2.1 Permisos archivos
- **644** archivos, **755** directorios, **600** credenciales (.env), **440** `wp-config.php`.
- Nunca 777.
- `find . -type f -perm 0777` para detectar.

### 2.2 PHP — `php.ini` / `.user.ini`
```ini
expose_php = Off
display_errors = Off
log_errors = On
allow_url_include = Off
allow_url_fopen = Off
disable_functions = exec,passthru,shell_exec,system,proc_open,popen,curl_multi_exec,parse_ini_file,show_source
open_basedir = /home/user/public_html:/tmp
session.cookie_secure = 1
session.cookie_httponly = 1
session.cookie_samesite = "Lax"
session.use_strict_mode = 1
upload_max_filesize = 10M
post_max_size = 12M
max_execution_time = 30
```

### 2.3 MySQL/MariaDB
- Usuario dedicado por app, nunca root.
- Privilegios mínimos: `SELECT, INSERT, UPDATE, DELETE`. NO `FILE, PROCESS, SUPER, GRANT`.
- TLS si remoto (`require_secure_transport=ON`).
- Contraseñas >20 chars aleatorias.
- `bind-address = 127.0.0.1` si local.
- Backups con `mysqldump | gpg --encrypt`.

### 2.4 Apache/.htaccess
```apache
<FilesMatch "^(\.env|\.git|composer\.(json|lock)|wp-config\.php|\.htaccess)">
  Require all denied
</FilesMatch>
RedirectMatch 404 /\.git
RedirectMatch 404 /\.env

RewriteEngine On
RewriteCond %{HTTPS} off
RewriteRule (.*) https://%{HTTP_HOST}%{REQUEST_URI} [R=301,L]

Header always set Strict-Transport-Security "max-age=63072000; includeSubDomains; preload"
Header always set X-Content-Type-Options "nosniff"
Header always set X-Frame-Options "SAMEORIGIN"
Header always set Referrer-Policy "strict-origin-when-cross-origin"
Header always set Permissions-Policy "geolocation=(), microphone=(), camera=()"
Header always set Content-Security-Policy "default-src 'self'; ..."
```

### 2.5 TLS
- Let's Encrypt con renovación automática.
- TLS 1.2 mínimo, preferible 1.3.
- AEAD ciphers (AES-GCM, ChaCha20).
- OCSP stapling.
- A+ SSL Labs.
- HSTS con preload tras validar.

### 2.6 Firewall
- deny incoming default, allow 80/443/SSH no estándar.
- CSF en cPanel.
- SSH solo por clave, root login disabled, `AllowUsers` específico.

### 2.7 Fail2ban / ModSecurity / WAF
- Jails: sshd, apache-auth, wordpress.
- ModSecurity + OWASP CRS.
- WAF cloud opcional.

### 2.8 Backups
- **3-2-1**: 3 copias, 2 medios, 1 offsite.
- Cifrados antes de subir.
- Diarios incremental, semanal completo, mensual largo plazo.
- **Probar restauración trimestralmente**.
- Retención ≥30 días.

### 2.9 Logs
- Acceso, error, auth, transacciones críticas.
- Rotación `logrotate`. Retención ≥1 año (LSSI) / 6 meses tráfico.
- Append-only o envío inmediato a host externo (rsyslog, ELK).
- NO loguear: contraseñas, tokens, PAN completo, CVV, DNI en claro.

---

## PARTE 3 — DevSecOps / CI-CD

### 3.1 Secretos
- `.env` siempre en `.gitignore`. Plantilla `.env.example` sí.
- GitHub Actions Secrets, Doppler, Vault, AWS Secrets Manager, 1Password CLI.
- cPanel: env vars desde interfaz.
- Rotación 90 días para API keys críticas.
- Si filtra: rotar inmediato + `git filter-repo` + force-push.

### 3.2 Pre-commit hooks
- **gitleaks** o **detect-secrets**.
- **commitlint**.
- `pre-commit` framework de Python.

### 3.3 Dependency scanning
- `composer audit` (built-in 2.4+), `roave/security-advisories` dev dep.
- `npm audit`, Snyk, Dependabot/Renovate.
- Semanal en CI, fallar build en críticas.
- SBOM con CycloneDX.

### 3.4 SAST
- **PHP**: PHPStan (nivel 8+), Psalm, PHPCS con PHPCompatibility, Rector.
- **JS**: ESLint con `eslint-plugin-security`, `eslint-plugin-no-unsanitized`.
- **Multi**: SonarQube, Semgrep, GitHub CodeQL.

### 3.5 Code review
- Mínimo 1 reviewer aprobando.
- Checklist en plantilla PR.

### 3.6 Branch protection + commits firmados
- `main` protegida: PR + CI + review + no force-push.
- Commits firmados GPG/SSH.
- Tags firmados para releases.

### 3.7 Logging centralizado + alertas
- ELK, Loki, Datadog, Sentry.
- Alertas: 500s repetidos, login bruteforce, queries lentas, errores fatal, cambios permisos.

### 3.8 Plan respuesta incidentes
1. Detección
2. Contención
3. Erradicación
4. Recuperación
5. Lecciones aprendidas
6. Notificación AEPD <72h
7. Roles: incident commander, comms lead, técnico, legal
8. Simulacro anual

---

## PARTE 4 — Checklist consolidada (40 ítems)

### Legal / RGPD
1. Política de privacidad accesible con los 9 puntos art. 13
2. Registro Actividades Tratamiento (RAT) documentado (art. 30)
3. Cada formulario con base legal + consentimiento granular
4. Evidencia consentimiento (timestamp, IP, versión texto)
5. Endpoints ARSOPL operativos <1 mes
6. Contrato art. 28 con todos los encargados
7. Transferencias internacionales documentadas (SCC/DPF)
8. Banner cookies cumple guía AEPD 2023
9. Procedimiento notificación brechas <72h
10. Evaluación DPIA según listas AEPD

### Hosting / Sistema
11. Permisos 644/755, ningún 777, .env con 600
12. PHP `expose_php=Off`, `allow_url_include=Off`, `disable_functions`
13. Cookies Secure + HttpOnly + SameSite
14. Usuario MySQL por app, sin privilegios DDL/admin
15. Contraseñas DB >20 chars
16. `.env`, `.git/`, `wp-config.php` inaccesibles HTTP
17. Redirección 301 HTTP→HTTPS forzada
18. Headers HSTS, CSP, X-Frame-Options, X-Content-Type-Options, Referrer-Policy
19. TLS 1.2+ A+ SSL Labs
20. Firewall solo puertos necesarios y SSH por clave
21. Fail2ban activo
22. ModSecurity / WAF con OWASP CRS
23. Backups cifrados, offsite, restauración probada
24. Logs centralizados retención ≥1 año, protegidos tampering

### Aplicación
25. Contraseñas Argon2id o bcrypt cost ≥12
26. Queries 100% preparadas, sin concatenación
27. Inputs validados server-side, outputs escapados por contexto
28. CSRF tokens en formularios state-changing
29. Rate limiting en login, registro, password reset, APIs
30. MFA disponible para cuentas admin
31. Uploads validados (MIME real, tamaño, antivirus) fuera webroot
32. Errores no exponen stack traces en producción

### DevSecOps
33. `.gitignore` cubre `.env`, `vendor/`, `node_modules/`, claves
34. Pre-commit con gitleaks/detect-secrets
35. `composer audit` + `npm audit` en CI bloquean PR con críticas
36. SAST integrado en pipeline
37. Ramas protegidas requieren PR + review + CI verde
38. Commits firmados obligatorios para producción
39. Secretos en gestor, nunca en código
40. Plan respuesta incidentes documentado y probado anual

---

**Referencias normativas**: Reglamento UE 2016/679 (RGPD), LO 3/2018 (LOPDGDD), Guía Cookies AEPD julio 2023, ISO/IEC 27001:2022, Guía INCIBE "Protege tu empresa", OWASP ASVS 4.0, CIS Benchmarks.
