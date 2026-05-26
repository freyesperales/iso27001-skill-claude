# Plan de Respuesta a Brecha de Datos — Notificación 72h

> Checklist operativo de 72h tras conocimiento de brecha. Cumple RGPD art. 33/34.

## ⏱️ T+0h — Detección y triaje (primera hora)

- [ ] Documentar quién/cuándo/cómo se descubrió
- [ ] Asignar ID al incidente (`INC-YYYY-NNN`)
- [ ] Convocar al Incident Commander
- [ ] Confirmar: ¿afecta datos personales?
  - Si NO → seguir procedimiento incidentes normal (sin reloj 72h)
  - Si SÍ o probable → **EL RELOJ DE 72h CORRE DESDE AQUÍ**
- [ ] Comunicación interna: avisar DPO, legal, Comms Lead

## ⏱️ T+1h a T+4h — Contención inicial

- [ ] Aislar sistemas afectados (sin destruir evidencia)
- [ ] Preservar logs y memoria
- [ ] Revocar credenciales sospechosas
- [ ] Bloquear vectores de ataque conocidos en WAF
- [ ] Iniciar registro continuo de acciones (timestamped)

## ⏱️ T+4h a T+12h — Evaluación del alcance

Determinar:

- [ ] **Naturaleza de la brecha**:
  - Confidencialidad (acceso/divulgación no autorizada)
  - Integridad (modificación)
  - Disponibilidad (destrucción/pérdida)
- [ ] **Categorías de datos afectados**:
  - Identificativos
  - Contacto
  - Económicos
  - Especialmente protegidos (art. 9) — eleva severidad
  - Sobre menores
- [ ] **Categorías de interesados afectados**:
  - Usuarios web
  - Clientes
  - Empleados
  - Otros
- [ ] **Número aproximado**:
  - De registros
  - De personas distintas
- [ ] **Causa probable**:
  - Externo (ataque)
  - Interno accidental
  - Interno intencionado
- [ ] **Consecuencias probables para afectados**:
  - Robo de identidad
  - Fraude financiero
  - Daño reputacional
  - Discriminación
  - Pérdida de control sobre sus datos
  - Riesgo físico

## ⏱️ T+12h a T+24h — Decisión de notificación

**¿Notificar a AEPD?**

Por defecto SÍ, salvo que se pueda demostrar que **no es probable que la brecha entrañe riesgo para los derechos y libertades de las personas físicas**. La carga de prueba es del responsable.

- [ ] Reunión Incident Commander + DPO + Legal
- [ ] Documentar decisión y justificación
- [ ] Si NO se notifica → documentar en registro interno (puede ser auditado)

**¿Notificar a los afectados?**

Solo si la brecha **entrañe alto riesgo** para sus derechos y libertades.

- [ ] Evaluar riesgo (severidad + probabilidad)
- [ ] Decisión documentada

## ⏱️ T+24h a T+48h — Preparación del comunicado

### Para AEPD (formulario online)

Datos obligatorios:
- [ ] Información del responsable (razón social, NIF, contacto)
- [ ] Información del DPO si existe
- [ ] Fecha y hora de la brecha (si conocida)
- [ ] Fecha y hora de conocimiento por el responsable
- [ ] Descripción de la brecha (qué pasó, cómo, qué sistemas)
- [ ] Categorías de datos
- [ ] Categorías y nº aproximado de afectados
- [ ] Consecuencias probables
- [ ] Medidas técnicas y organizativas adoptadas
- [ ] Posibles medidas adicionales propuestas
- [ ] ¿Se ha notificado a afectados? Sí/No/Pendiente

URL: `<sede electrónica AEPD>` — verificar antes de enviar.

### Para afectados (si alto riesgo)

- [ ] Identidad y datos contacto DPO
- [ ] Naturaleza de la brecha (lenguaje claro)
- [ ] Consecuencias probables
- [ ] Medidas adoptadas por el responsable
- [ ] Recomendaciones al afectado:
  - Cambiar contraseña en `<dominio>` y otros sitios donde la reutilice
  - Vigilar movimientos bancarios si datos financieros
  - Atención a phishing usando sus datos
  - Acudir a Fuerzas y Cuerpos de Seguridad si procede

Canal: el más eficaz para alcanzar a los afectados (email transaccional, carta, anuncio en web destacado, prensa si masivo).

## ⏱️ T+48h a T+72h — Envío y verificación

- [ ] Enviar notificación a AEPD (capturar acuse de recibo)
- [ ] Enviar comunicación a afectados si aplica
- [ ] Publicar comunicado en web/blog si masivo
- [ ] Preparar respuesta a prensa (Comms Lead)
- [ ] Verificar que partners/encargados notificaron también si corresponde

## ⏱️ T+72h — Cierre formal de notificación

- [ ] Archivo completo del incidente
- [ ] Registro AEPD enviado (independiente del estado de erradicación)
- [ ] Iniciar fase de erradicación + recuperación si no finalizada

## Después de las 72h — Seguimiento

- [ ] **Día 4-7**: actualización a AEPD si nueva información relevante (notificación complementaria)
- [ ] **Día 7-14**: post-mortem técnico + revisión runbook
- [ ] **Día 30**: comunicación de cierre a afectados con resumen y medidas finales
- [ ] **6 meses**: revisión efectividad medidas correctivas

---

## Plantilla email a afectado

```
Asunto: Información importante sobre tus datos en <ORGANIZACIÓN>

Estimado/a [Nombre],

Te escribimos para informarte de un incidente de seguridad ocurrido el [fecha] que ha afectado a algunos datos personales que tratamos sobre ti.

¿Qué ha pasado?
[Descripción clara, sin jerga técnica innecesaria]

¿Qué datos se han visto afectados?
[Lista concreta: email, nombre, etc. NO datos de tarjeta a menos que confirmado]

¿Qué hemos hecho?
- [Acción 1]
- [Acción 2]
- Notificación a la Agencia Española de Protección de Datos

¿Qué te recomendamos hacer?
- Cambia tu contraseña en nuestra web: [URL]
- Si usabas la misma contraseña en otros sitios, cámbiala también
- Vigila comunicaciones sospechosas que puedan usar estos datos
- [Recomendación específica según datos]

Si tienes dudas, puedes contactar con nuestro Delegado de Protección de Datos:
- Email: dpo@<dominio>
- Teléfono: <...>

Lamentamos sinceramente este incidente y nos comprometemos a reforzar nuestras medidas para prevenir que vuelva a ocurrir.

Atentamente,
[Nombre, cargo]
[Organización]
```

---

## Recursos

- AEPD — Guía notificación de brechas: `<URL no verificada>`
- AEPD — Sede electrónica: https://sedeagpd.gob.es
- INCIBE-CERT: incidencias@incibe-cert.es

---

**Probado en simulacro el**: `<YYYY-MM-DD>`
**Próximo simulacro**: `<+12 meses>`
