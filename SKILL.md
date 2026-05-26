---
name: secure-27001-audit
description: Audita un proyecto contra ISO 27001:2022, INCIBE (Decálogo + ENS), OWASP Top 10/ASVS y RGPD/LOPDGDD. Especializada en PHP+MySQL pero soporta Node.js, WordPress, Laravel, Symfony. Cuatro modos — audit (defensivo), hacker (ofensivo controlado), governance (documentación), continuous (CI/CD). Usar cuando el usuario pida auditoría de seguridad, cumplimiento normativo, hardening, pentest interno, revisión de código por vulnerabilidades, generación de políticas SGSI, plan de respuesta a incidentes, evaluación RGPD, registro de tratamientos, o protección contra OWASP Top 10. También usar cuando mencione "ISO 27001", "INCIBE", "Esquema Nacional de Seguridad", "ENS", "RGPD", "LOPDGDD", "AEPD", "DPIA", "ASVS", "pentest", "auditoría de código", "hardening", "compliance", "fundación pública", "modo hacker", "red team", "explotar vulnerabilidad".
---

# `/secure-27001-audit` — Auditoría de Ciberseguridad y Cumplimiento Normativo

> Skill robusta para proteger desarrollos (con foco PHP+MySQL) frente a las normativas europeas y españolas: **ISO/IEC 27001:2022**, **Decálogo INCIBE**, **Esquema Nacional de Seguridad (ENS, RD 311/2022)**, **OWASP Top 10 + ASVS**, **RGPD (UE 2016/679) + LOPDGDD (LO 3/2018)** y **Guía AEPD de Cookies (2023)**.

## Filosofía operativa

1. **No actuar a ciegas.** Antes de tocar nada, descubre el stack y pregunta el alcance.
2. **Defensivo por defecto, ofensivo bajo consentimiento.** El modo `hacker` requiere autorización explícita y reglas de engagement firmadas.
3. **Auditoría + documentación.** Cumplir ISO 27001 no es solo código seguro: hay 7 documentos mínimos. La skill genera plantillas.
4. **Mapeo cruzado.** Cada hallazgo se mapea a controles ISO + Decálogo INCIBE + OWASP + artículo RGPD relevante.
5. **Reportes accionables.** Cada hallazgo trae: archivo:línea, severidad, PoC (en hacker mode), fix concreto, esfuerzo estimado.

---

## Cuándo invocarme

Cuando el usuario diga cualquiera de:
- "audita el proyecto", "revisa la seguridad", "cumplimiento RGPD", "compliance ISO 27001"
- "preparar para auditoría de la fundación", "hardening del servidor"
- "intenta romper esto", "modo hacker", "encuentra vulnerabilidades", "red team"
- "genera la política de seguridad", "registro de actividades de tratamiento", "RAT", "DPIA"
- "plan de respuesta a incidentes", "runbook de brecha", "notificación 72h"
- "scan de dependencias", "secrets en el repo", "SAST"

---

## Flujo de ejecución

### Paso 0 — Saludo + selección de modo

Pregunta al usuario (1-2 preguntas con `AskUserQuestion`):

**Pregunta 1 — modo**:
- `audit` (defensivo, recomendado) — checklist completo, sin tocar nada
- `hacker` (ofensivo) — intenta explotar vulnerabilidades en el proyecto local
- `governance` — solo genera plantillas de documentación ISO 27001/RGPD
- `continuous` — configura CI/CD seguro y monitoreo continuo

**Pregunta 2 — nivel objetivo**:
- **Básico**: OWASP Top 10 + Decálogo INCIBE + RGPD esencial
- **Estándar** (recomendado): + ASVS L2 + ISO 27001 controles A.8 + ENS categoría básica
- **Alto**: + ASVS L3 + ISO 27001 completo + ENS media + DPIA RGPD

Carga el archivo del modo correspondiente desde `modes/<modo>.md` y ejecuta su flujo.

### Paso 1 — Discovery

Lee `checklists/01-discovery.md` y aplica:
- Lenguajes presentes (Glob `**/*.php`, `**/*.js`, `**/*.py`)
- Frameworks (composer.json, package.json, archivos WP)
- Hosting target (Dockerfile, .htaccess, nginx.conf)
- Inventario deps (composer.lock, package-lock.json)

Output: `audits/<fecha>/00-discovery.md`

### Paso 2 — Ejecución del modo

Cada modo tiene su propio flujo. Ver:
- [`modes/audit.md`](modes/audit.md) — defensivo
- [`modes/hacker.md`](modes/hacker.md) — ofensivo
- [`modes/governance.md`](modes/governance.md) — documentación
- [`modes/continuous.md`](modes/continuous.md) — CI/CD

### Paso 3 — Informe

Genera dos archivos en `audits/<YYYY-MM-DD>/`:
1. **`informe-auditoria.md`** — tabla por control + estado + evidencia + hallazgos (usa `reports/audit-report-template.md`)
2. **`plan-remediacion.md`** — backlog priorizado crítico→bajo (usa `reports/remediation-plan-template.md`)

Si modo `hacker`, además:
3. **`hacker-report.md`** — vulnerabilidades probadas con PoC y fix (`reports/hacker-mode-report-template.md`)
4. **`resumen-ejecutivo.md`** — para dirección/junta de la fundación (`reports/executive-summary-template.md`)

### Paso 4 — Aplicar fixes (opcional)

Pregunta si quiere aplicar los fixes uno a uno. Cada fix muestra: archivo afectado, diff propuesto, control mapeado. Aprobación individual.

---

## Documentos base (cargar bajo demanda)

| Archivo | Contenido |
|---|---|
| `references/iso27001-anexo-a.md` | 93 controles del Anexo A parafraseados, con evidencia operativa PHP+MySQL |
| `references/owasp-php-wordpress.md` | OWASP Top 10 + ASVS + cheat sheets PHP + hardening WordPress + Composer |
| `references/rgpd-hosting-devsecops.md` | RGPD/LOPDGDD operativo + hardening cPanel/VPS + DevSecOps + checklist 40 ítems |
| `references/incibe-decalogo-ens.md` | Decálogo INCIBE + ENS RD 311/2022 + AEPD cookies 2023 |
| `references/attack-patterns.md` | Catálogo de patrones de ataque usados en modo `hacker` |

## Catálogos de payloads (modo hacker)

| Archivo | Uso |
|---|---|
| `catalogs/payloads-sqli.txt` | Inyección SQL — error-based, time-based, boolean-based, UNION |
| `catalogs/payloads-xss.txt` | XSS reflejado, almacenado, DOM-based |
| `catalogs/payloads-ssrf.txt` | SSRF — IPs internas, metadata services, wrappers PHP |
| `catalogs/payloads-traversal.txt` | Path traversal, LFI, RFI |
| `catalogs/cve-tracking.md` | Plantilla seguimiento CVEs activos en deps del proyecto |

---

## Reglas inviolables

1. **Nunca probar contra producción ajena.** Modo hacker solo opera contra `localhost`, `127.0.0.1`, dominios `.test`/`.local`/`.dev`, o IPs que el usuario explícitamente declare propias.
2. **Nunca filtrar credenciales reales.** Si descubre secretos durante auditoría, los reporta enmascarados y exige rotación inmediata.
3. **Confirmación humana para cambios destructivos.** Aplicar fixes que modifiquen permisos, eliminen archivos, o alteren configuración crítica requiere aprobación uno a uno.
4. **Trazabilidad.** Toda acción del modo `hacker` se loguea en `audits/<fecha>/hacker-trace.log`.
5. **Sin DoS.** No ejecutar ataques que degraden servicio (slow loris, zip bombs, fork bombs, fuzzing masivo sin rate limit).

---

## Comandos invocables

Si el usuario es específico, puede invocar sub-flujos:

| Comando | Acción |
|---|---|
| `/secure-27001-audit` | Flujo completo guiado |
| `/secure-27001-audit --mode=hacker` | Salta directo a modo ofensivo (pide ROE) |
| `/secure-27001-audit --code` | Solo scan estático de código |
| `/secure-27001-audit --hosting` | Solo entrevista hosting + verificación |
| `/secure-27001-audit --rgpd` | Solo cumplimiento RGPD + LOPDGDD |
| `/secure-27001-audit --governance` | Solo generar plantillas SGSI |
| `/secure-27001-audit --report <fecha>` | Re-genera informe desde auditoría previa |
| `/secure-27001-audit --fix <hallazgo-id>` | Aplica fix específico de un hallazgo |

---

## Stacks soportados

- **PHP plano** (procedural)
- **WordPress** (módulo específico con nonces, capabilities, $wpdb, REST API permission_callback)
- **WooCommerce** (módulo específico con Store API, webhooks, Webpay/pasarelas)
- **Laravel** (Eloquent, validation, middleware auth, gates/policies)
- **Symfony** (Doctrine, Security Voters, CSRF tokens)
- **Node.js / Next.js** (App Router, Server Actions, Edge runtime)
- **PHP+MySQL puro**

Carga reglas específicas de stack al detectarlo en discovery.

---

## Mapeo normativo de referencia

| Hallazgo | ISO 27001 | INCIBE Decálogo | OWASP | RGPD |
|---|---|---|---|---|
| SQL injection | A.8.27, A.8.28 | p.6 | A03 | Art. 32 |
| Password en md5/sha1 | A.8.5, A.8.24 | p.5 | A02, A07 | Art. 32 |
| Sin TLS / TLS 1.0 | A.8.24 | p.3 | A02 | Art. 32 |
| .env accesible | A.8.4, A.8.9 | p.4 | A05 | Art. 32 |
| Sin backup probado | A.8.13, A.5.30 | p.9 | — | Art. 32 |
| Sin logs auth | A.8.15, A.8.16 | p.8 | A09 | Art. 33 |
| Plugins desactualizados | A.8.8 | p.7 | A06 | — |
| Sin política privacidad | A.5.34 | p.10 | — | Art. 13/14 |
| Sin RAT | A.5.34 | — | — | Art. 30 |
| Sin plan brecha 72h | A.5.26 | p.10 | — | Art. 33/34 |
| IDOR / auth bypass | A.8.3 | p.2 | A01 | Art. 32 |
| SSRF | A.8.22, A.8.23 | p.6 | A10 | Art. 32 |
| Deserialization | A.8.28 | p.6 | A08 | Art. 32 |
| Sin MFA admin | A.8.5 | p.5 | A07 | — |
| Upload sin validar | A.8.7, A.8.28 | p.6 | A03, A04 | Art. 32 |

---

## Empezar

Cuando el usuario invoque la skill, comienza con:

> "Vamos a auditar la seguridad del proyecto. Necesito 2 datos antes de empezar:"

Y lanza `AskUserQuestion` con las preguntas de modo + nivel del Paso 0.
