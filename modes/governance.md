# Modo `governance` — Generación de Documentación SGSI

> Solo genera plantillas de los documentos exigidos por ISO 27001 + RGPD + INCIBE. No audita código ni hosting.

## Documentos generables (desde `templates/`)

| Documento | Plantilla | Control ISO/RGPD |
|---|---|---|
| Política de seguridad de la información | `templates/politica-seguridad.md` | A.5.1 |
| Política de control de accesos | `templates/politica-control-accesos.md` | A.5.15 |
| Política criptográfica | `templates/politica-criptografica.md` | A.8.24 |
| Política de privacidad (web pública) | `templates/politica-privacidad.md` | RGPD art. 13/14 |
| Política de cookies | `templates/politica-cookies.md` | AEPD 2023 |
| Registro de Actividades de Tratamiento (RAT) | `templates/registro-actividades-tratamiento.md` | RGPD art. 30 |
| Procedimiento de gestión de incidentes | `templates/runbook-incidentes.md` | A.5.24–28 |
| Plan de respuesta a brecha de datos (72h) | `templates/plan-respuesta-brecha-72h.md` | RGPD art. 33/34 |
| Procedimiento de backups | `templates/procedimiento-backups.md` | A.8.13 |
| SECURITY.md (canal reporte) | `templates/SECURITY.md` | A.6.8 |
| Pull request template (checklist seguridad) | `templates/pull-request-template.md` | A.8.32 |
| `.htaccess` endurecido | `templates/htaccess-hardened.txt` | A.8.9 |
| `php.ini` endurecido | `templates/php-ini-hardened.ini` | A.8.9 |
| `wp-config.php` endurecido | `templates/wp-config-hardened.php` | A.8.9, A.8.5 |
| `nginx.conf` endurecido | `templates/nginx-hardened.conf` | A.8.9 |
| GitHub Actions seguro | `templates/github-actions-security.yml` | A.8.25, A.8.29 |
| Reglas de engagement (pentest) | `templates/rules-of-engagement.md` | A.5.36 |

## Flujo

### 1. Preguntar al usuario qué necesita

`AskUserQuestion` multi-select con las 17 plantillas + opción "todas".

### 2. Recoger metadata por documento

Antes de generar, pedir al usuario datos específicos del documento:

**Política de seguridad**:
- Nombre legal de la organización
- Responsable de seguridad (nombre + cargo + email)
- Fecha de aprobación
- Próxima revisión (sugerir +12m)

**RAT**:
- Datos del responsable (razón social, NIF, dirección)
- Datos del DPO si existe
- Lista de tratamientos identificados (formularios, listas distribución, ventas, etc.)
- Para cada tratamiento: finalidad, base legal, categorías de datos, categorías de interesados, conservación, encargados, transferencias internacionales

**Política privacidad**:
- Mismos datos que RAT
- URL de la política, página de baja, formulario ARSOPL

**Política cookies**:
- Lista de cookies usadas (técnicas / preferencias / analíticas / publicitarias)
- Para cada: nombre, finalidad, duración, proveedor

**`.htaccess` endurecido**:
- ¿WordPress? (incluye reglas WP)
- ¿Necesita rewrite específico? (proxy a Node.js, redirect www, etc.)

**`wp-config.php`**:
- Generar SALTs únicas (random_bytes 64 chars)
- ¿DISALLOW_FILE_MODS? (sí si plugins via Composer)
- Tabla prefix custom

### 3. Generar y guardar

Crea archivos en `governance-docs/<YYYY-MM-DD>/` dentro del proyecto.

Para configs hardenadas (`.htaccess`, `php.ini`, etc.), si el archivo ya existe en el proyecto, mostrar diff y pedir aprobación antes de sobreescribir.

### 4. Resumen

Mensaje final:
- N documentos generados en `governance-docs/<fecha>/`
- Próximas acciones recomendadas (revisar y firmar política, completar RAT con tratamientos reales, etc.)
- Recordatorio: estos documentos son plantillas — deben revisarse legalmente antes de publicar
