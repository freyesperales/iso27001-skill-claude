# Procedimiento de Gestión de Incidentes de Seguridad

> Cumple ISO 27001 A.5.24–28 + RGPD art. 33/34 + Decálogo INCIBE p.10

## 1. Objetivo

Definir el procedimiento para identificar, contener, erradicar y recuperar incidentes de seguridad que afecten a `<ORGANIZACIÓN>`, garantizando notificación a autoridades en plazo y aprendizaje post-incidente.

## 2. Alcance

Todos los sistemas de información de la organización: aplicaciones web, bases de datos, servidores, endpoints, infraestructura cloud, datos personales tratados.

## 3. Definiciones

- **Evento de seguridad**: hecho observable que sugiere posible incidente.
- **Incidente de seguridad**: evento que efectivamente compromete confidencialidad, integridad o disponibilidad.
- **Brecha de datos personales**: incidente que afecta datos personales (RGPD).

## 4. Roles y responsabilidades

| Rol | Responsabilidad | Persona |
|---|---|---|
| Incident Commander | Coordina la respuesta, decisiones operativas | `<Nombre>` |
| Comms Lead | Comunicación interna y externa (clientes, prensa, autoridades) | `<Nombre>` |
| Técnico principal | Ejecuta contención y erradicación | `<Nombre>` |
| DPO | Evalúa brecha de datos y notificación AEPD | `<Nombre>` |
| Asesor legal | Aspectos legales y contractuales | `<Nombre/Externo>` |

Suplentes designados para cada rol.

## 5. Clasificación de incidentes

| Severidad | Criterio | Tiempo respuesta |
|---|---|---|
| **Crítico** | Datos personales filtrados confirmado, RCE en producción, brecha en curso | Inmediato (24/7) |
| **Alto** | Indicios fuertes de compromiso, vulnerabilidad explotable detectada | 4h |
| **Medio** | Anomalía a investigar (login bruteforce sostenido, alertas SIEM) | 1 día laborable |
| **Bajo** | Vulnerabilidad reportada, escaneo automatizado sospechoso | 1 semana |

## 6. Procedimiento

### Fase 1 — Detección
**Fuentes**:
- Alertas SIEM / monitorización
- Reporte de usuario
- Reporte externo (`security@<dominio>`)
- Notificación de proveedor (hosting, CDN, etc.)
- Notificación INCIBE-CERT
- Auditoría / SAST / pentest

**Acciones**:
1. Documentar quién/cuándo/qué detectó
2. Asignar identificador (`INC-YYYY-NNN`)
3. Convocar Incident Commander

### Fase 2 — Triaje y clasificación
1. Determinar severidad (ver tabla)
2. Estimar alcance: ¿qué sistemas, qué datos, cuántos afectados?
3. Iniciar registro continuo en `incident-log-INC-YYYY-NNN.md`

### Fase 3 — Contención
**Objetivo**: detener daño en curso sin destruir evidencia.

**Acciones típicas**:
- Aislar sistemas comprometidos (cortar red, no apagar)
- Revocar credenciales sospechosas
- Bloquear IPs origen en WAF/firewall
- Detener procesos maliciosos identificados
- Preservar logs y memoria RAM si forense aplicable

**Decisiones**:
- ¿Continuar servicio (con riesgo) o detener (con downtime)? → Incident Commander
- ¿Comunicar ya a usuarios o esperar? → Comms Lead + Legal

### Fase 4 — Erradicación
- Identificar vector de entrada exacto
- Aplicar parche / fix
- Buscar persistencia (backdoors, cuentas creadas, tareas programadas)
- Escanear sistemas adyacentes
- Rotar TODAS las credenciales potencialmente expuestas

### Fase 5 — Recuperación
- Restaurar desde backup limpio si necesario
- Reintegrar sistemas
- Monitorización reforzada por 30 días
- Verificar funcionalidad

### Fase 6 — Notificación

#### 6.1 Si hay brecha de datos personales (RGPD)

**A AEPD — plazo 72h desde conocimiento**:
- Formulario online: https://www.aepd.es (sede electrónica)
- Datos obligatorios:
  - Naturaleza de la brecha (qué pasó)
  - Categorías y nº aproximado de afectados
  - Categorías y nº aproximado de datos
  - Consecuencias probables
  - Medidas adoptadas

**A afectados — si hay alto riesgo para sus derechos**:
- Comunicación clara y comprensible
- Naturaleza de la brecha
- Datos contacto DPO
- Consecuencias probables
- Medidas recomendadas al afectado (cambiar contraseña, etc.)
- Plazo: "sin dilación indebida"

#### 6.2 Coordinación INCIBE-CERT (voluntaria pero recomendada)
- Email: `incidencias@incibe-cert.es`
- O formulario en incibe-cert.es

#### 6.3 Otros (según contrato/sector)
- Clientes B2B (cláusulas DPA)
- Reguladores sectoriales (sanidad, financiero, telecomunicaciones)
- Proveedores afectados

### Fase 7 — Lecciones aprendidas
Reunión post-mortem **en máximo 7 días** tras cierre:
- Cronología detallada
- Qué funcionó
- Qué falló
- Acciones correctivas (asignadas con responsable y fecha)
- Actualización de runbook si procede

Documento `post-mortem-INC-YYYY-NNN.md` archivado mínimo 5 años.

## 7. Comunicación durante incidente

### Canal interno
- Sala dedicada (Slack `#incidents` / Discord / Teams)
- Stand-ups cada 1-4h según severidad
- Líder único de comunicación

### Canal externo (Comms Lead)
- Página de estado pública si afecta servicio (`status.<dominio>`)
- Comunicado público cuando autorizado por legal
- Atención prensa centralizada (no improvisar)

## 8. Herramientas necesarias

- Backup limpio reciente (probado)
- Acceso console al hosting (con MFA)
- Acceso BD con privilegios admin (separado, MFA)
- DNS / WAF / CDN paneles
- Mailing list de comunicación
- Plantillas de notificación AEPD, comunicado público, email a afectados

## 9. Simulacro

Mínimo **anual**. Escenarios sugeridos:
- Año 1: ransomware en servidor web
- Año 2: filtración de BD por SQL injection
- Año 3: credencial admin filtrada por phishing

Documentar resultados y mejoras.

## 10. Referencias

- ISO/IEC 27035 — Gestión de incidentes
- NIST SP 800-61 — Computer Security Incident Handling Guide
- RGPD UE 2016/679 art. 33, 34
- Guía AEPD de notificación de brechas

---

**Aprobado por**: `<Nombre, cargo>`
**Fecha aprobación**: `<YYYY-MM-DD>`
**Próxima revisión**: `<+12 meses>`
