# Checklist 03 — Hosting Interview (interactiva)

> 24 preguntas agrupadas. Usar `AskUserQuestion` en bloques de 3-4 para no saturar.

## Bloque 1 — Acceso y permisos (4 preguntas)

1. **¿Cuál es el método de acceso al servidor en producción?**
   - SSH con clave (recomendado)
   - SSH con password
   - cPanel/Plesk web
   - Solo FTP

2. **¿El usuario root tiene login SSH habilitado?**
   - No (recomendado)
   - Sí
   - No sé → comando: `grep PermitRootLogin /etc/ssh/sshd_config`

3. **¿Hay MFA para acceso al panel de hosting (cPanel/Plesk/cloud)?**
   - Sí en todas las cuentas admin
   - Sí pero solo en algunas
   - No
   - No aplica (no hay panel)

4. **Permisos de archivos sensibles:**
   - ¿`.env` tiene permiso 600?
   - ¿`wp-config.php` tiene permiso 440 o 600?
   - ¿No hay archivos con permiso 777?
   - Comando para verificar: `find /ruta/proyecto -type f -perm 0777`

## Bloque 2 — PHP y aplicación (4 preguntas)

5. **`php.ini` — confirmar configuraciones:**
   - `display_errors` = Off
   - `expose_php` = Off
   - `allow_url_include` = Off
   - `allow_url_fopen` = Off (si app no lo necesita)
   - `disable_functions` configurado
   - `open_basedir` configurado

6. **Sesiones PHP:**
   - `session.cookie_secure` = 1
   - `session.cookie_httponly` = 1
   - `session.cookie_samesite` = Lax o Strict
   - `session.use_strict_mode` = 1

7. **¿Hay debug activo en producción?**
   - `WP_DEBUG` = false (si WordPress)
   - Sin `phpinfo.php` accesible
   - Sin endpoints `/debug`, `/info`, `/_profiler`

8. **¿Hay archivos basura accesibles?**
   - Sin `*.bak`, `*.old`, `*.orig`, `*.zip`, `backup.sql` en webroot
   - Sin carpetas `/test/`, `/dev/`, `/.idea/`, `/.vscode/` públicas

## Bloque 3 — Base de datos (3 preguntas)

9. **Usuario MySQL/MariaDB de la aplicación:**
   - ¿Es distinto de root?
   - ¿Tiene solo `SELECT, INSERT, UPDATE, DELETE` en su BD (sin `FILE, PROCESS, SUPER, GRANT, DROP` global)?
   - ¿Contraseña ≥20 chars aleatoria?

10. **Conexión MySQL:**
    - `bind-address` = 127.0.0.1 (si DB local)
    - ¿TLS obligatorio si DB remota? (`require_secure_transport=ON`)

11. **Backups de BD:**
    - ¿Existen? Frecuencia: diaria/semanal/mensual
    - ¿Están cifrados? (GPG/age)
    - ¿Offsite? (S3, Backblaze, distinto servidor)
    - ¿Última prueba de restauración exitosa? Fecha

## Bloque 4 — Web server (3 preguntas)

12. **TLS/HTTPS:**
    - ¿Certificado válido (no autofirmado, no expirado)?
    - ¿Redirección 301 HTTP → HTTPS forzada?
    - ¿TLS 1.2 mínimo, TLS 1.3 preferido?
    - ¿Calificación SSL Labs? (objetivo A+)
    - Comando: `openssl s_client -connect dominio:443 -tls1_2`

13. **Headers de seguridad presentes:**
    - `Strict-Transport-Security` con `max-age >= 31536000`
    - `Content-Security-Policy` (al menos básico)
    - `X-Content-Type-Options: nosniff`
    - `X-Frame-Options: DENY` o `SAMEORIGIN`
    - `Referrer-Policy: strict-origin-when-cross-origin`
    - `Permissions-Policy` configurado
    - Comando: `curl -I https://dominio.com`

14. **Archivos bloqueados desde web:**
    - `.env` → 403/404
    - `.git/` → 403/404
    - `composer.json`, `composer.lock` → 403/404
    - `wp-config.php` → 403/404 (WP)
    - `*.sql` → 403/404
    - Listado de directorios deshabilitado (`Options -Indexes`)

## Bloque 5 — Firewall y red (3 preguntas)

15. **Firewall del servidor:**
    - ¿Solo puertos necesarios abiertos? (típicamente 22, 80, 443)
    - ¿SSH en puerto no estándar?
    - ¿Geo-bloqueo si aplica?

16. **Protección contra ataques:**
    - Fail2ban activo (jails sshd, apache-auth, wordpress)
    - ModSecurity activo con OWASP CRS
    - WAF cloud (Cloudflare, Sucuri, AWS WAF) — opcional

17. **MySQL/DB expuesta a internet:**
    - No (recomendado, `bind-address` privado)
    - Sí pero con IP allow-list
    - Sí abierta — CRÍTICO

## Bloque 6 — Logs y monitoreo (3 preguntas)

18. **¿Qué se loguea?**
    - Acceso Apache/Nginx
    - Errores PHP
    - Login (éxito y fallo) en la app
    - Cambios de permisos / cuentas admin
    - Slow queries MySQL
    - Cron jobs

19. **Retención y protección de logs:**
    - ¿Retención ≥1 año?
    - ¿Logs centralizados (rsyslog, ELK, Graylog) o solo locales?
    - ¿Append-only o envío inmediato? (anti-tampering)
    - ¿NO se loguean: passwords, tokens, PAN, CVV, DNI en claro?

20. **Alertas:**
    - ¿Hay alertas en fallos repetidos de login?
    - ¿En picos de errores 5xx?
    - ¿En procesos críticos caídos?
    - ¿En CPU/RAM/disk > umbral?

## Bloque 7 — Actualizaciones (2 preguntas)

21. **¿Cuándo se actualizó por última vez?**
    - PHP (último parche menor)
    - MySQL/MariaDB
    - Servidor web (Apache/Nginx)
    - OS (apt upgrade / yum update)
    - WordPress core + plugins + temas (si aplica)

22. **¿Hay ventana de mantenimiento definida?**
    - Mensual mínimo
    - Procedimiento de rollback
    - Notificación a usuarios si downtime

## Bloque 8 — Backups y continuidad (2 preguntas)

23. **Estrategia de backup (regla 3-2-1):**
    - ¿3 copias del backup?
    - ¿2 medios distintos?
    - ¿1 offsite (otra región/proveedor)?
    - Cifrados con GPG/age
    - Última restauración probada: fecha

24. **Plan de continuidad:**
    - ¿RTO definido? (cuánto tarda en volver)
    - ¿RPO definido? (cuánta data se puede perder)
    - ¿Documento de continuidad?
    - ¿Simulacro en último año?

## Output

Generar `audits/<fecha>/02-hosting-status.md` con:
- Tabla de las 24 preguntas + estado (✅/❌/❓/N/A) + evidencia/comando
- Hallazgos derivados (cada ❌ es un hallazgo de severidad correspondiente)
- Recomendaciones priorizadas
