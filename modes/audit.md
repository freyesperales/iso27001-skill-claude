# Modo `audit` — Auditoría Defensiva (default)

> Flujo completo: discovery → code audit → hosting interview → RGPD interview → DevSecOps interview → governance check → informe + plan de remediación.

## Pasos

### 1. Discovery
Carga `checklists/01-discovery.md` y aplica:
- Detectar lenguajes y frameworks
- Leer `composer.json`, `package.json`, `Dockerfile`, `.htaccess`, `wp-config.php` si existe
- Inventariar dependencias y versiones
- Documentar hosting target (cPanel, VPS, Docker, etc.)

Salida: `audits/<YYYY-MM-DD>/00-discovery.md`

### 2. Code audit (automático)
Ejecuta los scripts defensivos según stack detectado:

**PHP siempre**:
- `scripts/defensive/scan-sql-injection.ps1` — concatenación SQL
- `scripts/defensive/scan-xss.ps1` — output sin escape
- `scripts/defensive/scan-crypto.ps1` — algoritmos débiles
- `scripts/defensive/scan-secrets.ps1` — credenciales en código
- `scripts/defensive/scan-permissions.ps1` — permisos 777, .env públicos
- `scripts/defensive/scan-deps.ps1` — composer/npm audit

**WordPress detectado** (presencia de `wp-config.php`):
- `scripts/defensive/scan-wp.ps1` — nonces, capabilities, $wpdb, permission_callback

**Frontend detectado**:
- `scripts/defensive/scan-headers.ps1` — CSP, HSTS, etc.

Cada script produce JSON con hallazgos. Consolidar en `audits/<fecha>/01-code-findings.json`.

### 3. Hosting interview (interactiva)
Carga `checklists/03-hosting-interview.md` y haz las 24 preguntas con `AskUserQuestion`. Agrupa de 3-4 en 3-4 según el sistema.

Para respuesta "no sé": ofrece comando exacto que el usuario puede correr (`stat -c '%a' .env`, `openssl s_client -connect dominio:443`, etc.).

Salida: `audits/<fecha>/02-hosting-status.md`

### 4. RGPD interview (interactiva)
Carga `checklists/04-rgpd-interview.md`. 10 preguntas: bases legales, formularios, ARSOPL, RAT, encargados art. 28, transferencias internacionales, cookies, brechas, DPIA, MFA admin.

Salida: `audits/<fecha>/03-rgpd-status.md`

### 5. DevSecOps interview (interactiva)
Carga `checklists/05-devsecops-interview.md`. 8 preguntas: gitignore, gestor secretos, pre-commit, composer/npm audit en CI, SAST, branch protection, commits firmados, plan incidentes.

Salida: `audits/<fecha>/04-devsecops-status.md`

### 6. Governance check (interactiva)
Carga `checklists/06-governance-interview.md`. Verifica existencia de los 7 documentos mínimos ISO 27001:
1. Política de seguridad
2. Política de control de accesos
3. Política criptográfica
4. Procedimiento de gestión de incidentes
5. Procedimiento de backups
6. Procedimiento de gestión de cambios
7. Registro de Actividades de Tratamiento (RAT)

Para cada documento ausente, ofrecer generar la plantilla desde `templates/`.

Salida: `audits/<fecha>/05-governance-status.md`

### 7. Informe + plan
Consolida los 6 archivos previos en:

**`audits/<fecha>/informe-auditoria.md`** — usa `reports/audit-report-template.md`:
- Resumen ejecutivo (1 párrafo)
- Tabla de controles ISO 27001 con estado (Conforme/No conforme/Parcial/N/A) + evidencia
- Hallazgos del code audit con severidad
- Estado RGPD/INCIBE/AEPD
- Estado gobernanza

**`audits/<fecha>/plan-remediacion.md`** — usa `reports/remediation-plan-template.md`:
- Backlog priorizado (Crítico → Alto → Medio → Bajo)
- Cada ítem: descripción, control mapeado, esfuerzo estimado (S/M/L/XL), comando/snippet de fix

### 8. Aplicar fixes (opcional)
Pregunta al usuario si quiere aplicar los fixes uno a uno. Para cada hallazgo Crítico/Alto:
- Mostrar diff propuesto
- Aprobación individual
- Aplicar
- Marcar como remediado en plan

## Criterios de severidad

| Severidad | Criterio |
|---|---|
| **Crítico** | RCE potencial, SQLi explotable, secretos en repo público, sin TLS, falta de backup. Bloquea producción. |
| **Alto** | XSS almacenado, IDOR, sin MFA admin, dependencias con CVE crítico, sin política privacidad. Bloquea cumplimiento. |
| **Medio** | XSS reflejado, falta headers HTTP, plugins desactualizados >6m, falta logs auth. Reduce postura. |
| **Bajo** | Cosmético, falta de documentación interna, hardening menor. |

## Output esperado al usuario al final

Mensaje resumen:
- Total hallazgos: N (X críticos, Y altos, Z medios, W bajos)
- Cumplimiento ISO 27001 estimado: X/93 controles conformes
- Cumplimiento Decálogo INCIBE: X/10
- Cumplimiento RGPD: X/40 ítems
- Documentos SGSI: X/7 presentes
- Siguiente paso recomendado (top 3 fixes críticos)

Y enlaces a los archivos generados con [markdown links].
