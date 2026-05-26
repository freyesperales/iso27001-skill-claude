# Resumen Ejecutivo — Auditoría de Ciberseguridad `<PROYECTO>`

**Fecha**: `<YYYY-MM-DD>`
**Audiencia**: Dirección / Junta Directiva
**Lenguaje**: claro, sin tecnicismos

---

## Estado actual

`<En 3-4 líneas, en lenguaje no-técnico. Ejemplo:>`

> Hemos auditado la aplicación web `<X>` contra los estándares europeos de ciberseguridad y protección de datos. El estado actual presenta `<N>` riesgos críticos que podrían exponer datos personales y `<M>` deficiencias en el cumplimiento normativo (RGPD, INCIBE, ISO 27001). Es necesario actuar en los próximos `<X>` días para evitar exposición legal y reputacional.

---

## Qué se ha auditado

✅ Código fuente (`<N>` archivos PHP, `<M>` JS)
✅ Configuración del servidor (Apache/Nginx, PHP, MySQL)
✅ Cumplimiento RGPD (política privacidad, RAT, cookies, derechos usuarios)
✅ Cumplimiento Decálogo INCIBE
✅ ISO 27001 — 93 controles
`<Si modo hacker:>` ✅ Pruebas reales de explotación de vulnerabilidades

---

## Hallazgos en lenguaje claro

### 🔴 Lo que urge arreglar

1. **`<Título no-técnico>`**
   - **Qué es**: `<explicación en una línea, sin jerga>`
   - **Riesgo**: `<qué podría pasar si no se arregla — en términos de negocio: "se filtraría la base de datos completa de usuarios", "podríamos recibir multa AEPD hasta X €", "un atacante podría hacerse pasar por administrador">`
   - **Plazo recomendado**: antes del próximo despliegue

2. ...

### 🟠 Lo que hay que arreglar pronto

(mismo formato, plazo: este mes)

### 🟡 Lo que se debe mejorar a medio plazo

(mismo formato, plazo: próximos 3 meses)

---

## Cumplimiento normativo

| Normativa | Estado | % conformidad |
|---|---|---|
| ISO 27001:2022 | `<Conforme parcial / No conforme>` | `<X%>` |
| Decálogo INCIBE | `<...>` | `<X/10>` |
| RGPD / LOPDGDD | `<...>` | `<X/40>` |
| ENS RD 311/2022 (si aplica) | `<...>` | `<...>` |
| AEPD Cookies (2023) | `<...>` | `<...>` |

---

## Riesgo legal (impacto financiero)

- **Multa AEPD máxima por brecha sin notificar**: hasta 20M € o 4% facturación anual
- **Multa AEPD por incumplimiento básico**: hasta 10M € o 2% facturación
- **Daño reputacional**: difícil de cuantificar — pérdida de confianza de usuarios y patrocinadores
- **Coste de gestión de brecha real**: 100-500k € (forense, comunicación, asistencia legal, indemnizaciones)

---

## Inversión recomendada

| Acción | Coste estimado | Plazo |
|---|---|---|
| Remediar críticos (interno) | `<X>` horas dev | 1-2 semanas |
| Remediar altos (interno) | `<Y>` horas dev | 1 mes |
| Documentación SGSI (interno) | `<Z>` horas | 2 semanas |
| Pentest profesional externo | 3-10k € | Anual |
| Auditoría ISO 27001 (si certificación) | 8-15k € | Una vez + mantenimiento |
| Formación equipo (anual) | 1-3k € | Recurrente |
| Herramientas (Sentry, Cloudflare, etc.) | 50-300 €/mes | Recurrente |

---

## Próximos pasos recomendados

1. **Aprobar** este informe y el plan de remediación detallado
2. **Asignar** responsable interno de seguridad (puede ser el lead dev)
3. **Bloquear** despliegues hasta resolver criticos
4. **Firmar** política de seguridad (plantilla generada en esta auditoría)
5. **Programar** simulacro de incidente para los próximos 60 días
6. **Considerar** pentest profesional externo si el proyecto maneja datos sensibles

---

## Anexos disponibles

- Informe técnico completo: `informe-auditoria.md`
- Plan de remediación detallado: `plan-remediacion.md`
- `<Si modo hacker:>` Informe de pruebas ofensivas: `hacker-report.md`
- Documentos SGSI generados: `governance-docs/`

---

**Auditoría asistida por**: secure-audit skill v1.0 (Claude Code)
**Próxima auditoría recomendada**: `<YYYY-MM-DD + 6 meses>`
