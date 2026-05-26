# INCIBE + ENS + AEPD — Marco normativo español

> **Nota**: Las URLs en este documento NO han sido verificadas en esta sesión (WebFetch bloqueado en sub-agentes). Marcadas como `[URL no verificada]`. Antes de usar referencias en informes formales, verificar manualmente.

---

## 1. Decálogo de Ciberseguridad de INCIBE

INCIBE publica un decálogo orientado a PyMEs y fundaciones para implantar medidas básicas de ciberseguridad. Las 10 áreas (versión consolidada de las guías "Protege tu empresa"):

### 1.1 Política de seguridad
- Documento aprobado por dirección, comunicado a personal.
- Define responsabilidades, alcance, sanciones.
- Revisión anual.

### 1.2 Control de accesos
- Identificación única por persona (no cuentas compartidas).
- Privilegio mínimo.
- Revisión periódica de cuentas activas.
- MFA en accesos críticos (admin, VPN, paneles cloud).

### 1.3 Copias de seguridad
- Regla 3-2-1: 3 copias, 2 medios distintos, 1 offsite.
- Cifrado en reposo y en tránsito.
- Pruebas de restauración periódicas.

### 1.4 Protección antimalware
- Antivirus/EDR en endpoints y servidores.
- Actualización automática de firmas.
- Concienciación sobre phishing y descargas.

### 1.5 Actualizaciones de software
- Inventario de software y versiones.
- Procedimiento de parcheo definido (ventanas, pruebas).
- Eliminación de software sin soporte.

### 1.6 Cifrado de información
- TLS en comunicaciones.
- Cifrado de discos en dispositivos móviles.
- Cifrado de backups.
- Cifrado de datos personales especialmente protegidos.

### 1.7 Gestión de soportes
- Inventario.
- Borrado seguro al desechar.
- Cifrado de soportes extraíbles.
- Política de uso de USB.

### 1.8 Registro de actividad
- Logs de eventos de seguridad relevantes (accesos, cambios, errores).
- Sincronización temporal (NTP).
- Retención mínima.
- Protección contra modificación.

### 1.9 Continuidad de negocio
- Plan de continuidad documentado.
- Identificación de procesos críticos.
- RTO/RPO definidos.
- Simulacro anual.

### 1.10 Información al personal y plan de incidentes
- Formación periódica en ciberseguridad.
- Canal de reporte de incidentes.
- Procedimiento de respuesta (detección, contención, erradicación, recuperación).
- Coordinación con INCIBE-CERT si procede.

**Fuente**: `[URL no verificada]` — incibe.es/empresas/decalogo-ciberseguridad

---

## 2. Guías "Protege tu empresa" (INCIBE)

Catálogo de guías por temática (referencias generales, slugs sujetos a cambio):

- Política de seguridad
- Plan director de seguridad
- Gestión de riesgos
- Continuidad de negocio
- Recursos humanos y ciberseguridad
- Protección de información (clasificación)
- Cifrado
- Almacenamiento en la nube
- Borrado seguro
- Gestión de soportes
- Control de acceso lógico
- Identidad digital
- Protección de equipos
- Buenas prácticas en desarrollo de aplicaciones web seguras
- Pentesting / Auditorías técnicas
- Gestión de contraseñas
- Notificación de brechas

**Fuente**: `[URL no verificada]` — incibe.es/protege-tu-empresa/guias

### Guía de desarrollo seguro de aplicaciones web (INCIBE)

Contenido típico (basado en versiones previas — verificar versión vigente):
- SDLC seguro: incorporar seguridad en cada fase (requisitos, diseño, codificación, pruebas, despliegue, mantenimiento)
- Threat modeling
- Codificación segura — referencias OWASP
- Validación de entrada y codificación de salida
- Autenticación y gestión de sesiones
- Control de acceso
- Cifrado
- Protección de la API
- Gestión de errores y logging
- Configuración segura
- Gestión de dependencias
- Pruebas de seguridad (SAST/DAST)
- Despliegue seguro

---

## 3. INCIBE-CERT

Centro de respuesta a incidentes de INCIBE. Coordina:
- Notificación voluntaria de incidentes
- Gestión coordinada de vulnerabilidades (CVD)
- Avisos de seguridad y boletines
- Asistencia técnica en incidentes

**Notificación de incidente** — formulario online o email `incidencias@incibe-cert.es`. Datos a aportar:
- Información del incidente (qué, cuándo, dónde)
- Sistemas afectados
- Vector de ataque sospechado
- Acciones tomadas
- Estado actual

**Notificación coordinada de vulnerabilidades (CVD)** — si descubres una vulnerabilidad en producto/servicio de terceros, INCIBE-CERT actúa como intermediario para reporte responsable.

**Fuente**: `[URL no verificada]` — incibe-cert.es

---

## 4. Esquema Nacional de Seguridad (ENS) — RD 311/2022

**Real Decreto 311/2022, de 3 de mayo**, por el que se regula el ENS en el ámbito de la administración electrónica. Sustituye al RD 3/2010.

### 4.1 Ámbito de aplicación
Obligatorio para:
- Sector público (AGE, CCAA, EELL, universidades públicas, etc.)
- Empresas que prestan servicios al sector público (proveedores TIC)
- Fundaciones del sector público
- Entidades de derecho público

**Para una fundación privada que contrata con sector público**: si el contrato lo exige (cláusulas TIC), aplica.

### 4.2 Categorización del sistema
3 categorías según dimensiones de impacto (confidencialidad, integridad, disponibilidad, autenticidad, trazabilidad):
- **Básica**: impacto bajo en al menos una dimensión
- **Media**: impacto medio en alguna
- **Alta**: impacto alto en alguna (datos sensibles, servicios críticos)

### 4.3 Familias de medidas (Anexo II)
Estructuradas en 3 marcos: **organizativo (org)**, **operacional (op)** y **medidas de protección (mp)**.

**Marco organizativo (`org`)**:
- org.1 Política de seguridad
- org.2 Normativa de seguridad
- org.3 Procedimientos de seguridad
- org.4 Proceso de autorización

**Marco operacional (`op`)**:
- op.pl Planificación
- op.acc Control de acceso
- op.exp Explotación (operación)
- op.ext Servicios externos
- op.cont Continuidad
- op.mon Monitorización

**Medidas de protección (`mp`)**:
- mp.if Instalaciones e infraestructuras
- mp.per Personal
- mp.eq Equipos
- mp.com Comunicaciones
- mp.si Soportes de información
- mp.sw Aplicaciones informáticas (CRÍTICO para desarrollo)
- mp.info Protección de la información
- mp.s Protección de servicios

### 4.4 mp.sw — Aplicaciones informáticas (foco desarrollo)
Medidas relevantes (numeración aproximada, verificar texto vigente del RD):
- **mp.sw.1 Desarrollo de aplicaciones**: SDLC seguro, separación entornos, pruebas de seguridad.
- **mp.sw.2 Aceptación y puesta en servicio**: análisis de seguridad antes de despliegue.

### 4.5 op.exp — Explotación
- op.exp.1 Inventario de activos
- op.exp.2 Configuración de seguridad
- op.exp.3 Gestión de la configuración
- op.exp.4 Mantenimiento (actualizaciones)
- op.exp.5 Gestión de cambios
- op.exp.6 Protección frente a código dañino
- op.exp.7 Gestión de incidentes
- op.exp.8 Registro de la actividad
- op.exp.9 Registro de la gestión de incidentes
- op.exp.10 Protección de los registros de actividad

### 4.6 Certificación
Categoría básica admite declaración responsable; media y alta requieren certificación por entidad acreditada (ENAC).

**Fuente**: `[URL no verificada]` — boe.es/eli/es/rd/2022/05/03/311 (Real Decreto 311/2022)

---

## 5. Programa Kit Consulting / Acelera PYME

Programa de ayudas para PyMEs (Ministerio de Asuntos Económicos y Transformación Digital, gestionado por Red.es). Versiones de Kit Consulting incluyen paquetes de **Ciberseguridad** que cubren:
- Análisis y diagnóstico de seguridad
- Plan de acción
- Implantación de medidas
- Auditoría posterior

**Verificar convocatoria vigente y montos**: `[URL no verificada]` — acelerapyme.gob.es

---

## 6. AEPD — Agencia Española de Protección de Datos

### 6.1 Guía de cookies (versión vigente: enero 2024)
- Banner antes de instalar cookies no técnicas.
- Botones "Aceptar" y "Rechazar" mismo nivel (color, tamaño, jerarquía visual).
- Cookie walls prohibidos salvo alternativa equivalente.
- Renovación cada 24 meses máximo.
- Seguir navegando ≠ consentimiento.

### 6.2 Guía de notificación de brechas
- Plazo: 72h desde conocimiento.
- Formulario online en sede electrónica AEPD.
- Datos: naturaleza, categorías y nº aproximado de afectados, consecuencias probables, medidas adoptadas.

### 6.3 Herramientas AEPD
- **Facilita RGPD**: cuestionario online que genera el Registro de Actividades de Tratamiento, cláusulas informativas, contratos de encargo, análisis de riesgos básico. Gratuita.
- **Gestiona EIPD**: ayuda a Evaluaciones de Impacto.
- **Comunica brecha**: facilita comunicación a interesados.

**Fuente**: `[URL no verificada]` — aepd.es

---

## 7. Checklist consolidado INCIBE + ENS (categoría básica)

Para una fundación trabajando con PHP+MySQL, baseline mínimo:

### Organización (org / Decálogo p.1, p.10)
- [ ] Política de seguridad aprobada y comunicada
- [ ] Responsable de seguridad designado
- [ ] Procedimientos básicos documentados (alta/baja personal, backup, incidentes)
- [ ] Formación anual al personal

### Control de accesos (op.acc / Decálogo p.2)
- [ ] Identificación única por persona
- [ ] MFA en accesos privilegiados (admin app, panel cloud, SSH)
- [ ] Revisión trimestral de cuentas activas
- [ ] Procedimiento de offboarding documentado

### Aplicaciones (mp.sw / Decálogo p.5, p.6)
- [ ] SDLC documentado (requisitos seguridad → diseño → codificación → pruebas → despliegue)
- [ ] Separación de entornos dev/test/prod
- [ ] Code review obligatorio
- [ ] SAST en CI
- [ ] Composer audit / npm audit en CI
- [ ] OWASP Top 10 verificado

### Explotación (op.exp / Decálogo p.5, p.7, p.8)
- [ ] Inventario de activos
- [ ] Gestión de cambios documentada
- [ ] Procedimiento de actualización mensual mínimo
- [ ] Antivirus / WAF / Fail2ban activo
- [ ] Logs de seguridad activos y protegidos
- [ ] Sincronización NTP

### Protección de la información (mp.info / Decálogo p.6)
- [ ] Clasificación de datos (público/interno/PII/sensible)
- [ ] Cifrado en tránsito (TLS 1.2+) y reposo
- [ ] Backups cifrados 3-2-1 con prueba restauración

### Continuidad (op.cont / Decálogo p.9)
- [ ] Plan de continuidad documentado
- [ ] RTO/RPO definidos
- [ ] Simulacro anual

### Incidentes (op.exp.7 / Decálogo p.10)
- [ ] Plan de respuesta a incidentes
- [ ] Canal de reporte (`security@`)
- [ ] Coordinación con INCIBE-CERT documentada
- [ ] Notificación AEPD <72h definida (si afecta datos personales)

---

## 8. Mapeo INCIBE → ISO 27001 → ASVS

| Punto Decálogo INCIBE | ISO 27001 (Anexo A) | OWASP ASVS |
|---|---|---|
| 1. Política seguridad | A.5.1 | V1.1 |
| 2. Control accesos | A.5.15–18, A.8.2–5 | V2, V3, V4 |
| 3. Backups | A.8.13, A.5.30 | — |
| 4. Antimalware | A.8.7 | — |
| 5. Actualizaciones | A.8.8, A.8.19, A.8.32 | V14.2 |
| 6. Cifrado | A.8.24 | V6, V9 |
| 7. Soportes | A.7.10, A.8.10 | V8 |
| 8. Logs | A.8.15, A.8.16 | V7 |
| 9. Continuidad | A.5.29, A.5.30 | — |
| 10. Incidentes + formación | A.5.24–28, A.6.3 | V1.1 |

---

## Próximos pasos (cuando WebFetch funcione)

1. Verificar URLs marcadas como `[URL no verificada]`
2. Descargar PDF vigente de "Decálogo Ciberseguridad" y reemplazar texto parafraseado por el actual
3. Capturar versión vigente de "Guía de desarrollo seguro" de INCIBE (suele actualizarse anualmente)
4. Verificar Real Decreto 311/2022 en BOE — texto consolidado vigente
5. Verificar convocatoria activa de Kit Consulting / Acelera PYME
6. Verificar Guía de Cookies AEPD edición más reciente
