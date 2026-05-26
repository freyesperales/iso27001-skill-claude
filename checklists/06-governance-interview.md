# Checklist 06 — Governance (ISO 27001)

> Verifica existencia de los 7 documentos mínimos de SGSI. Para cada ausente, ofrecer generar plantilla.

## Documentos a verificar

1. **Política de Seguridad de la Información** (A.5.1)
   - Buscar: `*POLITICA*SEGURIDAD*`, `SECURITY.md`, `politica-seguridad*`
   - Contenido esperado: alcance, principios, roles, sanciones, fecha aprobación, revisión
   - Si no existe → ofrecer `templates/politica-seguridad.md`

2. **Política de Control de Accesos** (A.5.15)
   - Buscar: `*ACCESO*`, `politica-accesos*`
   - Contenido: identificación única, MFA, revisión periódica, offboarding
   - Si no existe → ofrecer `templates/politica-control-accesos.md`

3. **Política Criptográfica** (A.8.24)
   - Buscar: `*CRIPTO*`, `politica-cripto*`
   - Contenido: algoritmos aprobados, gestión de claves, rotación, TLS
   - Si no existe → ofrecer `templates/politica-criptografica.md`

4. **Procedimiento de Gestión de Incidentes** (A.5.24-28)
   - Buscar: `*INCIDENTES*`, `runbook-incidentes*`, `incident-response*`
   - Contenido: detección, contención, erradicación, recuperación, lecciones aprendidas, comunicación AEPD/INCIBE-CERT
   - Si no existe → ofrecer `templates/runbook-incidentes.md`

5. **Procedimiento de Backups** (A.8.13)
   - Buscar: `*BACKUP*`, `procedimiento-backups*`
   - Contenido: qué se respalda, dónde, frecuencia, cifrado, retención, prueba restauración
   - Si no existe → ofrecer `templates/procedimiento-backups.md`

6. **Procedimiento de Gestión de Cambios** (A.8.32)
   - Buscar: `*CAMBIOS*`, `procedimiento-cambios*`
   - Contenido: PRs, CI/CD, ventanas despliegue, rollback, comunicación
   - Si no existe → ofrecer `templates/procedimiento-cambios.md`

7. **Registro de Actividades de Tratamiento (RAT)** (RGPD art. 30)
   - Buscar: `*RAT*`, `registro-tratamientos*`, `record-of-processing*`
   - Contenido: por cada tratamiento — finalidad, base legal, categorías datos/interesados, conservación, encargados, transferencias internacionales, medidas seguridad
   - Si no existe → ofrecer `templates/registro-actividades-tratamiento.md`

## Documentos adicionales recomendados (opcionales)

8. **Política de Privacidad pública** (RGPD art. 13/14)
   - Plantilla: `templates/politica-privacidad.md`

9. **Política de Cookies** (Guía AEPD 2023)
   - Plantilla: `templates/politica-cookies.md`

10. **Plan de Respuesta a Brecha 72h** (RGPD art. 33)
    - Plantilla: `templates/plan-respuesta-brecha-72h.md`

11. **`SECURITY.md`** (canal reporte, A.6.8)
    - Plantilla: `templates/SECURITY.md`

12. **Plantilla Pull Request con checklist seguridad**
    - Plantilla: `templates/pull-request-template.md`

## Output

`audits/<fecha>/05-governance-status.md`:

| Documento | Estado | Ruta | Acción sugerida |
|---|---|---|---|
| Política seguridad | ✅/❌ | ... | Generar plantilla |
| Política accesos | ... | ... | ... |
| ... |

Resumen: X/7 obligatorios + Y/5 recomendados.
