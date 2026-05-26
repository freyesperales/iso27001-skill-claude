# Procedimiento de Gestión de Cambios

> Cumple ISO 27001 A.8.32

## 1. Objetivo
Garantizar que los cambios en sistemas y código se realizan de forma controlada, trazable, reversible y revisada.

## 2. Alcance
- Cambios en código de aplicaciones
- Cambios en configuración de servidores
- Cambios en infraestructura (DNS, certificados, firewall)
- Cambios en políticas y procedimientos
- Despliegues a producción

## 3. Tipos de cambio

| Tipo | Definición | Aprobación |
|---|---|---|
| **Estándar** | Pre-aprobado (deploys rutinarios) | Auto |
| **Normal** | Cambio planificado con impacto | PR + 1 revisor |
| **Significativo** | Impacto a varios sistemas o usuarios | PR + 2 revisores + dirección |
| **Emergencia** | Hotfix por incidente | Posterior, en 24h |

## 4. Procedimiento

### 4.1 Solicitud de cambio
Para cambios Normales o Significativos:
- Issue / ticket con descripción
- Justificación
- Impacto estimado
- Plan de rollback
- Ventana propuesta

### 4.2 Code review
Para cambios de código:
- Pull request en `main`/`production`
- Mínimo 1 revisor (2 para significativo)
- CI/CD verde obligatorio
- Checklist seguridad en plantilla PR
- Sin force-push tras review aprobada

### 4.3 Pruebas
- Tests automatizados (unitarios + integración)
- SAST en CI
- Composer/npm audit
- Pruebas en staging si cambio significativo

### 4.4 Despliegue
- Ventana definida (preferible fuera horas pico)
- Notificación previa si downtime
- Despliegue automatizado preferible (CI/CD)
- Verificación post-despliegue (smoke tests)

### 4.5 Documentación
- CHANGELOG actualizado
- Migrations versionadas
- Tag/release si aplica

### 4.6 Rollback
Plan documentado por adelantado:
- Comando exacto
- Datos a restaurar
- Tiempo estimado

## 5. Cambios de emergencia
1. Identificar problema
2. Implementar fix mínimo
3. Deploy directo si no permite review
4. **Post-mortem en 24h**: revisor evalúa cambio retrospectivamente
5. Si revisor identifica fallo → corregir o revertir

## 6. Branch strategy
- `main` (o `production`) — código en producción
- `develop` (opcional) — integración
- `feature/*` — nuevas funcionalidades
- `fix/*` — correcciones
- `hotfix/*` — emergencias

Branch protection en `main`:
- ✅ Require pull request
- ✅ Require approvals (1+)
- ✅ Require CI checks
- ✅ Require linear history
- ✅ Require signed commits (recomendado)
- ❌ No force-push
- ❌ No deletion

## 7. Versionado
SemVer: `MAJOR.MINOR.PATCH`
- MAJOR: breaking changes
- MINOR: nueva funcionalidad compatible
- PATCH: bug fix compatible

## 8. Comunicación
- Cambios significativos: email a stakeholders 48h antes
- Downtime planificado: anuncio en `status.<dominio>`
- Cambios de emergencia: notificación post-fact

## 9. Auditoría
- Logs de despliegue conservados 12 meses
- Trazabilidad: cada cambio en producción se puede vincular a su PR + revisor + operador
