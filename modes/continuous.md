# Modo `continuous` — Integración Continua de Seguridad

> Configura el proyecto para que la seguridad sea automática: CI/CD, pre-commit, monitoreo, drift detection.

## Componentes a instalar

### 1. Pre-commit hooks
`templates/pre-commit-config.yaml` — instala:
- `gitleaks` o `detect-secrets`
- `phpcs` con `PHPCompatibility` + reglas seguridad
- `phpstan` nivel 8+ (config en `templates/phpstan-security.neon`)
- Bloquear `console.log` / `var_dump` / `print_r` / `dd()` / `dump()` en código de producción

Comando para activar:
```bash
pip install pre-commit
pre-commit install
```

### 2. GitHub Actions (o GitLab CI)
`templates/github-actions-security.yml` — pipeline:
- Job `lint`: phpcs + eslint
- Job `sast`: psalm + phpstan + semgrep (reglas OWASP)
- Job `deps`: composer audit + npm audit + snyk
- Job `secrets`: gitleaks sobre todo el historial
- Job `headers`: tras deploy a staging, verifica HSTS/CSP/etc. con `curl`
- Job `tests`: tests unitarios + integración
- **Block merge si crítico**.

### 3. Renovate / Dependabot
`templates/renovate.json` — auto-PR semanal para dependencias.

### 4. Branch protection
Guiar al usuario en GitHub/GitLab:
- main: require PR, require review, require CI green, no force-push, no deletion
- Require signed commits
- Require linear history

### 5. Monitoreo continuo
Sugerir herramientas según presupuesto:
- **Gratis**: Sentry (errors), UptimeRobot (availability), Cloudflare Free (WAF básico)
- **Bajo presupuesto**: GlitchTip self-hosted, Loki + Grafana, Wazuh
- **Premium**: Datadog, New Relic, Snyk

### 6. Drift detection
Script `scripts/continuous/drift-check.ps1` que se ejecuta diario y compara:
- Hash de `.htaccess`, `php.ini`, `wp-config.php` actuales vs baseline
- Lista de plugins WP activos vs baseline
- Permisos de archivos sensibles
- Si hay cambios sin un PR aprobado → alerta

Output a `audits/drift-log.md`.

## Flujo

### 1. Detectar estado actual
- ¿Hay `.github/workflows/` ya?
- ¿`.pre-commit-config.yaml`?
- ¿`renovate.json` o `.github/dependabot.yml`?
- ¿`phpcs.xml`, `phpstan.neon`, `psalm.xml`?
- ¿`composer audit` en CI?

### 2. Preguntar al usuario qué añadir
`AskUserQuestion` multi-select sobre componentes faltantes.

### 3. Generar archivos
Copiar templates correspondientes con sustituciones del proyecto.

### 4. Documentar
Crear `SECURITY-CI.md` en el repo explicando:
- Qué jobs corren cuando
- Cómo interpretar resultados
- Cómo añadir nuevos checks
- Cómo silenciar falsos positivos (con justificación obligatoria)
