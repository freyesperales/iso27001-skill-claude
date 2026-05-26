# Informe de Auditoría de Seguridad — `<PROYECTO>`

**Fecha**: `<YYYY-MM-DD>`
**Auditor**: secure-audit skill v1.0 (asistido por Claude Code)
**Alcance**: `<código + hosting + RGPD + gobernanza>`
**Nivel objetivo**: `<Básico | Estándar | Alto>`

---

## 1. Resumen ejecutivo

> 1 párrafo (máx. 6 líneas) que cualquier no-técnico puede entender. Estado general, riesgos top, acciones prioritarias.

**Estado general**: `<Conforme / Parcialmente conforme / No conforme>`
**Cumplimiento ISO 27001**: `X/93` controles aplicables conformes (`Y%`)
**Cumplimiento Decálogo INCIBE**: `X/10`
**Cumplimiento RGPD**: `X/40` ítems
**Documentos SGSI**: `X/7` presentes
**Vulnerabilidades activas**: `<N críticas, M altas, K medias, L bajas>`

---

## 2. Discovery

- **Stack**: `<lenguajes, frameworks>`
- **Hosting**: `<cPanel / VPS / Docker>`
- **Base de datos**: `<MySQL X.Y, MariaDB X.Y>`
- **PHP**: `<X.Y.Z>` (`<soportado | EOL>`)
- **Trata PII**: `<sí/no>` — RGPD `<aplica/no aplica>`
- **ENS aplicable**: `<sí/no>`

---

## 3. Estado por control ISO 27001:2022

### A.5 Organizacionales (aplicables al desarrollo)

| Control | Nombre | Estado | Evidencia / Hallazgo |
|---|---|---|---|
| A.5.1 | Política de seguridad | ✅/❌/Parcial/N/A | ... |
| A.5.2 | Roles y responsabilidades | ... | ... |
| A.5.7 | Inteligencia de amenazas | ... | ... |
| A.5.8 | Seguridad en gestión de proyectos | ... | ... |
| A.5.15-18 | Control de accesos | ... | ... |
| A.5.19-23 | Gestión de proveedores | ... | ... |
| A.5.24-28 | Gestión de incidentes | ... | ... |
| A.5.29-30 | Continuidad y preparación TIC | ... | ... |
| A.5.31-34 | Cumplimiento legal y privacidad | ... | ... |

### A.6 Personas

| Control | Nombre | Estado | Evidencia / Hallazgo |
|---|---|---|---|
| A.6.2 | Cláusulas seguridad en contratos | ... | ... |
| A.6.3 | Formación periódica | ... | ... |
| A.6.5 | Offboarding | ... | ... |
| A.6.6 | NDA | ... | ... |
| A.6.7 | Teletrabajo | ... | ... |
| A.6.8 | Canal reporte incidentes | ... | ... |

### A.8 Tecnológicos (foco principal)

| Control | Nombre | Estado | Evidencia / Hallazgo |
|---|---|---|---|
| A.8.2 | Privilegios elevados | ... | ... |
| A.8.3 | Restricción acceso info | ... | ... |
| A.8.4 | Acceso al código fuente | ... | ... |
| A.8.5 | Autenticación segura | ... | ... |
| A.8.7 | Protección antimalware | ... | ... |
| A.8.8 | Gestión vulnerabilidades técnicas | ... | ... |
| A.8.9 | Gestión configuración | ... | ... |
| A.8.10 | Borrado información | ... | ... |
| A.8.11 | Enmascaramiento datos | ... | ... |
| A.8.12 | DLP | ... | ... |
| A.8.13 | Backups | ... | ... |
| A.8.15 | Logging | ... | ... |
| A.8.16 | Monitorización | ... | ... |
| A.8.17 | NTP | ... | ... |
| A.8.20-22 | Seguridad redes / segregación | ... | ... |
| A.8.23 | Filtrado web | ... | ... |
| A.8.24 | Criptografía | ... | ... |
| A.8.25 | SDLC seguro | ... | ... |
| A.8.26 | Requisitos seguridad apps | ... | ... |
| A.8.27 | Arquitectura segura | ... | ... |
| A.8.28 | Codificación segura | ... | ... |
| A.8.29 | Pruebas seguridad | ... | ... |
| A.8.31 | Separación entornos | ... | ... |
| A.8.32 | Gestión cambios | ... | ... |
| A.8.33 | Información de prueba | ... | ... |

---

## 4. Decálogo INCIBE

| # | Área | Estado | Notas |
|---|---|---|---|
| 1 | Política de seguridad | ✅/❌ | ... |
| 2 | Control de accesos | ... | ... |
| 3 | Backups | ... | ... |
| 4 | Antimalware | ... | ... |
| 5 | Actualizaciones | ... | ... |
| 6 | Cifrado | ... | ... |
| 7 | Soportes | ... | ... |
| 8 | Logs | ... | ... |
| 9 | Continuidad | ... | ... |
| 10 | Incidentes y formación | ... | ... |

---

## 5. RGPD / LOPDGDD

| Aspecto | Estado | Hallazgo |
|---|---|---|
| Política privacidad publicada (art. 13) | ✅/❌ | ... |
| Registro Actividades Tratamiento (art. 30) | ... | ... |
| Bases legales claras | ... | ... |
| Derechos ARSOPL operativos | ... | ... |
| Contratos encargados (art. 28) | ... | ... |
| Transferencias internacionales | ... | ... |
| Banner cookies (AEPD 2023) | ... | ... |
| Plan brechas 72h (art. 33) | ... | ... |
| DPIA si aplica (art. 35) | ... | ... |
| Cifrado (art. 32) | ... | ... |

---

## 6. Hallazgos de código (scan estático)

### Críticos (X)

| ID | Archivo:línea | Título | Control |
|---|---|---|---|
| SQL-001 | `src/api/products.php:42` | SQL injection por concatenación | A.8.27, A03 |
| ... | ... | ... | ... |

### Altos (Y)
...

### Medios (Z)
...

### Bajos (W)
...

---

## 7. Documentos SGSI

| Documento | Estado | Generado en esta auditoría |
|---|---|---|
| Política de seguridad | ✅/❌ | sí/no |
| Política control accesos | ... | ... |
| Política criptográfica | ... | ... |
| Procedimiento incidentes | ... | ... |
| Procedimiento backups | ... | ... |
| Procedimiento cambios | ... | ... |
| RAT | ... | ... |

---

## 8. Conclusiones y siguientes pasos

**Top 3 acciones críticas**:
1. ...
2. ...
3. ...

**Plan completo**: ver [`plan-remediacion.md`](plan-remediacion.md)
**Resumen ejecutivo (para dirección)**: ver [`resumen-ejecutivo.md`](resumen-ejecutivo.md)

---

## Anexos

- A: Comandos exactos usados en la auditoría
- B: Versión completa de hallazgos (JSON)
- C: Referencias normativas citadas
