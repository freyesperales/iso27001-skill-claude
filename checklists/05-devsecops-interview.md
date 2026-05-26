# Checklist 05 — DevSecOps Interview

> 8 preguntas sobre CI/CD, secretos, pipeline. Bloques de 2-3.

## Preguntas

1. **`.gitignore` cobertura mínima:**
   - `.env`, `.env.*` (excepto `.env.example`)
   - `vendor/`, `node_modules/`
   - `*.key`, `*.pem`, `*.p12`
   - `*.sql`, `*.dump`, `backup*`
   - `.idea/`, `.vscode/`, `*.swp`
   
   Comando: `cat .gitignore` y verificar.

2. **Gestor de secretos en producción:**
   - GitHub Actions Secrets / GitLab CI variables
   - HashiCorp Vault
   - AWS Secrets Manager / Azure Key Vault
   - Doppler / 1Password CLI
   - cPanel env vars
   - ❌ Si están en código → CRÍTICO

3. **Pre-commit hooks:**
   - ¿Hay `.pre-commit-config.yaml` o equivalente husky?
   - ¿gitleaks o detect-secrets activo?
   - ¿linter ejecuta?
   - Comando: `pre-commit run --all-files`

4. **CI: dependency scanning:**
   - `composer audit` en pipeline → exit code 1 si vulnerabilidad
   - `npm audit --audit-level=high` en pipeline
   - Renovate / Dependabot habilitado
   - `roave/security-advisories` como dev dep

5. **CI: SAST (análisis estático):**
   - PHPStan nivel 8+ obligatorio
   - Psalm (opcional, complementario)
   - PHPCS con `PHPCompatibility`
   - Semgrep con ruleset OWASP
   - ESLint + `eslint-plugin-security` (JS)

6. **Branch protection en `main` / `production`:**
   - Require pull request before merging
   - Require approvals (mínimo 1)
   - Require status checks (CI verde)
   - Require linear history
   - Require signed commits (opcional pero recomendado)
   - No force push, no deletion

7. **Commits firmados:**
   - GPG / SSH signing configurado
   - Tags firmados para releases
   - ¿Política exige commits firmados en producción?

8. **Plan de respuesta a incidentes:**
   - Runbook documentado
   - Roles asignados (incident commander, comms, técnico, legal)
   - Canal de comunicación de crisis (Slack, Discord, email)
   - Simulacro en último año
   - Plantilla post-mortem
   - Coordinación INCIBE-CERT documentada

## Output

`audits/<fecha>/04-devsecops-status.md` con tabla + hallazgos.
