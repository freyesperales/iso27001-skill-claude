# `secure-27001-audit` — Skill de Auditoría de Ciberseguridad y Cumplimiento

> Skill global de Claude Code para auditar proyectos PHP+MySQL (y otros stacks) contra **ISO 27001:2022**, **INCIBE** (Decálogo + ENS RD 311/2022), **OWASP Top 10/ASVS** y **RGPD/LOPDGDD**.

## Instalación

Ya instalada en `C:\Users\freye\.claude\skills\secure-27001-audit\`. Disponible automáticamente en cualquier sesión de Claude Code.

## Invocación

```
/secure-27001-audit
```

La skill arrancará preguntando modo y nivel objetivo.

## Modos disponibles

| Modo | Descripción |
|---|---|
| **audit** (default) | Auditoría defensiva: scan código + entrevista hosting/RGPD/DevSecOps + revisión gobernanza. No toca producción. |
| **hacker** | Auditoría ofensiva controlada: intenta explotar vulnerabilidades en sistemas autorizados. Requiere firma de Reglas de Engagement. |
| **governance** | Genera plantillas de documentación SGSI (políticas, RAT, runbook incidentes, plan brecha 72h). |
| **continuous** | Configura el proyecto para seguridad continua (CI/CD, pre-commit hooks, drift detection). |

## Niveles objetivo

- **Básico**: OWASP Top 10 + Decálogo INCIBE + RGPD esencial
- **Estándar** (recomendado): + ASVS L2 + ISO 27001 controles A.8 + ENS básica
- **Alto**: + ASVS L3 + ISO 27001 completo + ENS media + DPIA RGPD

## Estructura

```
secure-27001-audit/
├── SKILL.md                          ← punto de entrada
├── README.md                         ← este archivo
├── references/                       ← documentos base (parafraseados, listos para consultar)
│   ├── iso27001-anexo-a.md
│   ├── owasp-php-wordpress.md
│   ├── rgpd-hosting-devsecops.md
│   ├── incibe-decalogo-ens.md
│   └── attack-patterns.md
├── modes/
│   ├── audit.md
│   ├── hacker.md
│   ├── governance.md
│   └── continuous.md
├── checklists/                       ← guiones de las entrevistas
│   ├── 01-discovery.md
│   ├── 02-code-audit.md
│   ├── 03-hosting-interview.md
│   ├── 04-rgpd-interview.md
│   ├── 05-devsecops-interview.md
│   └── 06-governance-interview.md
├── scripts/
│   ├── defensive/                    ← grep + lectura, sin tocar red
│   │   ├── scan-sql-injection.ps1
│   │   ├── scan-xss.ps1
│   │   ├── scan-crypto.ps1
│   │   ├── scan-secrets.ps1
│   │   ├── scan-eval-deserialize.ps1
│   │   ├── scan-wp.ps1
│   │   ├── scan-permissions.ps1
│   │   ├── scan-headers.ps1
│   │   └── scan-deps.ps1
│   └── offensive/                    ← prueban activamente contra recursos autorizados
│       ├── git-history-hunter.ps1
│       ├── probe-info-disclosure.ps1
│       ├── probe-injection.ps1
│       ├── probe-auth-bypass.ps1
│       ├── probe-idor.ps1
│       └── dep-cve-lookup.ps1
├── catalogs/                         ← payloads para modo hacker
│   ├── payloads-sqli.txt
│   ├── payloads-xss.txt
│   ├── payloads-ssrf.txt
│   └── payloads-traversal.txt
├── templates/                        ← plantillas que la skill genera bajo demanda
│   ├── SECURITY.md
│   ├── politica-seguridad.md
│   ├── politica-control-accesos.md
│   ├── politica-criptografica.md
│   ├── politica-privacidad.md
│   ├── politica-cookies.md
│   ├── registro-actividades-tratamiento.md
│   ├── runbook-incidentes.md
│   ├── plan-respuesta-brecha-72h.md
│   ├── procedimiento-backups.md
│   ├── procedimiento-cambios.md
│   ├── pull-request-template.md
│   ├── htaccess-hardened.txt
│   ├── php-ini-hardened.ini
│   ├── wp-config-hardened.php
│   ├── nginx-hardened.conf
│   ├── github-actions-security.yml
│   └── rules-of-engagement.md
└── reports/                          ← formatos de salida
    ├── audit-report-template.md
    ├── remediation-plan-template.md
    ├── hacker-mode-report-template.md
    └── executive-summary-template.md
```

## Mapeo normativo

Cada hallazgo se mapea automáticamente a:
- **ISO 27001:2022** (controles del Anexo A — A.5 organizacionales, A.6 personas, A.7 físicos, A.8 tecnológicos)
- **Decálogo INCIBE** (10 puntos)
- **OWASP** (Top 10:2021 + ASVS v4.0.3 categorías V1-V14)
- **RGPD** (artículos relevantes: 5, 13, 14, 17, 25, 28, 30, 32, 33, 34, 35)
- **ENS RD 311/2022** (cuando aplica — sector público / fundaciones públicas)

## Reglas inviolables

1. **Nunca probar contra producción ajena.** Modo hacker solo opera contra `localhost`, `127.0.0.1`, dominios `.test/.local/.dev`, o IPs/dominios que el usuario explícitamente declare propios en las ROE.
2. **Nunca filtrar credenciales reales.** Si descubre secretos durante auditoría, los reporta enmascarados.
3. **Confirmación humana** para cambios destructivos.
4. **Trazabilidad** completa en `audits/<fecha>/hacker-trace.log`.
5. **Sin DoS.** No ejecuta ataques que degraden servicio (slow loris, zip bombs, fork bombs, fuzzing masivo).

## Uso típico — escenario para fundación

```
> Usuario abre Claude Code en el proyecto X de la fundación
> /secure-27001-audit
> Skill pregunta modo → "audit" (defensivo)
> Skill pregunta nivel → "Estándar"
> Skill ejecuta discovery (detecta PHP 8.1, Laravel, MySQL 8)
> Skill corre scripts defensivos en paralelo
> Skill entrevista al usuario sobre hosting (24 preguntas en bloques)
> Skill entrevista sobre RGPD (10 preguntas)
> Skill entrevista DevSecOps (8 preguntas)
> Skill revisa documentos SGSI (¿hay política seguridad? ¿RAT? ¿runbook?)
> Skill genera 4 archivos en audits/2026-05-26/:
   - informe-auditoria.md
   - plan-remediacion.md
   - resumen-ejecutivo.md (para la junta)
   - findings.json (raw)
> Si faltan políticas → ofrece generar plantillas
> Si usuario quiere aplicar fixes → uno a uno con aprobación
```

## Uso del modo hacker

```
> /secure-27001-audit
> Modo: hacker
> La skill primero carga templates/rules-of-engagement.md
> Pide al usuario:
   - Confirmar scope (dominios/IPs)
   - Confirmar ventana temporal
   - Confirmar autorización
   - Escribir literalmente "Autorizo el modo hacker con scope: ..."
> Solo entonces empieza la fase A (reconocimiento)
> Pregunta antes de pasar a B (análisis adversarial estático)
> Pregunta antes de pasar a C (explotación activa contra localhost)
> Limpia todo al terminar
> Genera hacker-report.md + ejecuta automáticamente modo audit para verificar fixes
```

## Para revisión normativa formal (ISO 27001 certificación)

Esta skill **prepara el terreno técnico** pero no sustituye:
- Auditoría externa por entidad acreditada ENAC
- Pentest profesional con cobertura legal
- Revisión legal de las políticas generadas (revisar con abogado/DPO antes de publicar)

## Mantenimiento

- Verificar referencias a INCIBE/AEPD periódicamente (`references/incibe-decalogo-ens.md` tiene URLs marcadas como no verificadas — confirmar tras habilitar WebFetch)
- Actualizar catálogos de payloads con nuevos CVEs/técnicas
- Sumar módulos específicos de stack según necesidad (Laravel, Symfony, Drupal, etc.)

## Limitaciones conocidas

- Scripts en PowerShell — para entornos Linux puros, adaptar a bash o ejecutar vía `pwsh` (PowerShell Core)
- SAST básico — para análisis profundo integrar PHPStan, Psalm, Semgrep en CI
- No corre exploitation real avanzada (deserialization gadget chains, race conditions) — eso requiere pentest profesional

## Versionado

- v1.0 — versión inicial (2026-05-26)
  - 4 modos
  - 9 scripts defensivos
  - 6 scripts ofensivos
  - 18 plantillas
  - 4 catálogos de payloads
  - Documentación INCIBE pendiente verificación URLs
