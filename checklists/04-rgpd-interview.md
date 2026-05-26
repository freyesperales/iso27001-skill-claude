# Checklist 04 — RGPD/LOPDGDD Interview

> 10 preguntas. Aplicar `AskUserQuestion` en bloques de 2-3.

## Preguntas

1. **¿La aplicación trata datos personales de personas físicas?**
   - Si NO → saltar este checklist
   - Si SÍ → continuar

2. **¿Hay política de privacidad publicada y accesible?**
   Verificar contiene (art. 13 RGPD):
   - Identidad y datos del responsable
   - DPO (si existe)
   - Finalidad + base legal
   - Destinatarios
   - Plazo de conservación
   - Derechos ARSOPL y cómo ejercerlos
   - Reclamación AEPD
   - Transferencias internacionales (si aplica)
   - Decisiones automatizadas (si aplica)

3. **¿Existe Registro de Actividades de Tratamiento (RAT) — art. 30?**
   - Sí, documento accesible
   - No → ofrecer plantilla `templates/registro-actividades-tratamiento.md`

4. **Formularios públicos — ¿tienen base legal clara y consentimiento granular?**
   - Casillas NO pre-marcadas
   - Un consentimiento por finalidad (separar checkbox newsletter vs cesión a terceros)
   - Texto claro sobre cada finalidad
   - Almacenamiento de evidencia (timestamp, IP, versión texto, opciones marcadas)

5. **Derechos ARSOPL — ¿hay endpoints/proceso operativos?**
   - Acceso (art. 15): `GET /api/me/data-export`
   - Rectificación (art. 16): `PATCH /api/me/profile`
   - Supresión (art. 17): `DELETE /api/me/account`
   - Oposición (art. 21): opt-out marketing
   - Portabilidad (art. 20): export estructurado
   - Limitación (art. 18): flag account_restricted
   - **Plazo legal de respuesta: 1 mes**

6. **Contratos con encargados de tratamiento (art. 28)?**
   - Hosting (FastComet, AWS, etc.)
   - Email marketing (Mailchimp, Brevo, etc.)
   - CRM
   - Helpdesk
   - Desarrolladores externos
   - Pasarela de pago

7. **Transferencias internacionales de datos?**
   - ¿Usa CDN/cloud no UE? (Cloudflare, AWS US, Google, MailChimp, Stripe)
   - Si EEUU: ¿proveedor certificado en EU-US Data Privacy Framework?
   - Si otro: ¿hay SCC (Cláusulas Contractuales Tipo)?
   - ¿Documentado en política de privacidad?

8. **Cookies — cumplimiento Guía AEPD 2023?**
   - Banner antes de instalar cookies no técnicas
   - Botones "Aceptar" y "Rechazar" mismo nivel visual (color, tamaño, jerarquía)
   - Sin cookie wall (salvo alternativa equivalente)
   - Renovación cada 24 meses
   - Registro de consentimiento (versión, fecha, opciones)
   - Lista de cookies con: nombre, finalidad, duración, proveedor

9. **Plan de notificación de brechas (art. 33/34)?**
   - Procedimiento documentado
   - Plazo AEPD: **72h** desde conocimiento
   - Notificación a afectados si alto riesgo
   - Registro interno de incidentes (aunque no se notifiquen)
   - Ofrecer `templates/plan-respuesta-brecha-72h.md`

10. **DPIA (Evaluación de Impacto) — art. 35?**
    Aplica obligatoriamente si:
    - Scoring / perfilado sistemático
    - Datos especialmente protegidos a gran escala (salud, biométricos, ideología)
    - Observación sistemática de zona pública
    - Listas AEPD de tratamientos que la requieren
    
    Si aplica y no se ha hecho → hallazgo CRÍTICO.

## Output

Generar `audits/<fecha>/03-rgpd-status.md`:

| # | Pregunta | Estado | Evidencia/Hallazgo |
|---|---|---|---|
| 1 | Trata PII | Sí/No | — |
| 2 | Política privacidad publicada | ✅/❌/Parcial | URL |
| 3 | RAT documentado | ✅/❌ | Ruta |
| ... | ... | ... | ... |

+ Lista de hallazgos derivados con severidad.
