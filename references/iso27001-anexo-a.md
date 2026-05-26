# Controles ISO/IEC 27001:2022 (Anexo A / ISO 27002:2022) aplicables a desarrollo seguro de software PHP+MySQL

> Referencia: Anexo A de ISO/IEC 27001:2022 — 93 controles agrupados en 4 temas: **A.5 Organizacionales (37)**, **A.6 Personas (8)**, **A.7 Físicos (14)**, **A.8 Tecnológicos (34)**. Parafraseado y orientado a auditoría operativa.

---

## A.5 — Controles organizacionales (selección relevante al equipo de desarrollo)

### A.5.1 Políticas de seguridad de la información
- **Qué pide:** Existencia de un conjunto de políticas aprobadas por dirección, comunicadas y revisadas periódicamente.
- **Evidencia PHP+MySQL:** Documento `SECURITY.md` o equivalente en el repo; política de codificación segura; registro de revisión anual.

### A.5.2 Roles y responsabilidades de seguridad
- **Qué pide:** Definición clara de quién es responsable de qué (desarrollo, despliegue, gestión de claves, respuesta a incidentes).
- **Evidencia:** CODEOWNERS, matriz RACI, asignación de rol "security champion" en el equipo.

### A.5.3 Segregación de funciones
- **Qué pide:** Que ninguna persona pueda, por sí sola, ejecutar cambios críticos sin revisión.
- **Evidencia:** Branch protection en Git, pull requests con revisor obligatorio, despliegues a producción separados del autor del commit.

### A.5.7 Inteligencia de amenazas
- **Qué pide:** Recolectar y analizar información sobre amenazas relevantes al stack.
- **Evidencia:** Suscripción a CVE feeds de PHP, MySQL, frameworks (Laravel/Symfony/WordPress); revisión de boletines INCIBE-CERT.

### A.5.8 Seguridad de la información en gestión de proyectos
- **Qué pide:** Integrar seguridad en cada proyecto desde el inicio.
- **Evidencia:** Plantilla de proyecto con checklist de requisitos de seguridad (autenticación, cifrado, logging, threat model).

### A.5.9 / A.5.10 Inventario y uso aceptable de activos
- **Qué pide:** Inventariar código, dependencias, datos, servidores; reglas de uso.
- **Evidencia:** SBOM (`composer.lock`), inventario de bases de datos, política de uso de credenciales y repositorios.

### A.5.12–A.5.14 Clasificación, etiquetado y transferencia de información
- **Qué pide:** Clasificar datos (público/interno/confidencial/PII) y proteger según nivel.
- **Evidencia:** Esquema MySQL con columnas etiquetadas como PII; cifrado en tránsito y reposo para datos confidenciales; reglas sobre dumps de BD.

### A.5.15–A.5.18 Control de acceso (políticas) e identidades
- **Qué pide:** Política formal de control de accesos basada en necesidad de conocer y mínimo privilegio.
- **Evidencia:** Matriz de roles aplicación; usuarios MySQL con `GRANT` mínimo (no usar `root` desde la app); revisión trimestral de cuentas.

### A.5.19–A.5.23 Gestión de proveedores y servicios en la nube
- **Qué pide:** Evaluar seguridad de proveedores (hosting, SaaS, CDN, librerías) y acuerdos contractuales.
- **Evidencia:** DPA firmados, evaluación de hosting, revisión de cláusulas con pasarelas de pago, due diligence de librerías Composer/npm.

### A.5.24–A.5.28 Gestión de incidentes de seguridad
- **Qué pide:** Planificar, detectar, reportar, responder, aprender y recolectar evidencia de incidentes.
- **Evidencia:** Runbook de incidentes, canal de reporte (`security@`), plantilla post-mortem, capacidad forense (preservar logs WP/Apache/MySQL).

### A.5.29–A.5.30 Continuidad y preparación TIC
- **Qué pide:** Plan de continuidad para servicios TIC críticos.
- **Evidencia:** RTO/RPO documentados, pruebas de restauración de backup, plan de failover de BD.

### A.5.31–A.5.34 Cumplimiento legal y privacidad
- **Qué pide:** Identificar requisitos legales (LOPDGDD/RGPD), proteger PII, derechos de propiedad intelectual.
- **Evidencia:** Registro de tratamientos, política de privacidad publicada, cookie banner, mecanismo de derechos ARSOPL.

### A.5.35–A.5.36 Revisión independiente y cumplimiento
- **Qué pide:** Auditorías periódicas internas/externas.
- **Evidencia:** Informe de pentest anual, auditoría de código, reporte SAST/DAST archivado.

### A.5.37 Procedimientos operativos documentados
- **Qué pide:** Documentar procedimientos de operación.
- **Evidencia:** Runbooks de despliegue, rollback, restauración de backup, rotación de claves.

---

## A.6 — Personas

### A.6.1 Selección de personal
- Verificación previa proporcional al rol. Referencias y antecedentes para devs con acceso a producción.

### A.6.2 Términos y condiciones de contratación
- Cláusulas de seguridad y confidencialidad en contratos. NDA firmado, propiedad intelectual asignada.

### A.6.3 Concienciación y formación
- Formación periódica. Registro de cursos OWASP Top 10, secure coding PHP.

### A.6.4 Proceso disciplinario
- Consecuencias documentadas ante violaciones, referenciadas en contrato.

### A.6.5 Responsabilidades tras cese o cambio
- Revocar accesos al salir: SSH, claves API, cuentas Git, credenciales compartidas, accesos MySQL y wp-admin.

### A.6.6 Acuerdos de confidencialidad / NDA
- NDA firmados antes de acceder a información sensible.

### A.6.7 Trabajo en remoto
- Controles para teletrabajo: VPN, cifrado de disco, MFA obligatorio.

### A.6.8 Reporte de eventos de seguridad
- Canal claro de reporte de incidentes. Email `security@`, política no represalia.

---

## A.7 — Físicos (relevante a equipos dev)

- **A.7.6 / A.7.7** Bloqueo automático de pantalla, escritorio limpio.
- **A.7.9** Laptops con cifrado de disco (BitLocker/FileVault), MDM si procede.
- **A.7.10** Prohibición de copiar dumps de BD a USB sin cifrar.
- **A.7.14** Borrado seguro antes de descartar equipos.

---

## A.8 — Controles tecnológicos (FOCO PRINCIPAL)

### A.8.1 Dispositivos de usuario final
- Antivirus, cifrado disco, MFA en Git/cloud, SSH keys con passphrase.

### A.8.2 Privilegios de acceso (cuentas privilegiadas)
- Usuario MySQL administrativo separado del usuario de aplicación; acceso `root`/`sudo` justificado y auditado; wp-admin con MFA.

### A.8.3 Restricción de acceso a información
- Roles WordPress correctos (editor vs admin), `GRANT` MySQL granular por tabla/operación, ACL en S3/almacenamiento.

### A.8.4 Acceso al código fuente
- Permisos en GitHub/GitLab, ramas protegidas, revisión obligatoria, prohibición de commits directos a `main`.

### A.8.5 Autenticación segura
- Hash de passwords con `password_hash()` (Argon2id/bcrypt), MFA en wp-admin, políticas longitud, protección brute force (rate limit, Fail2Ban).

### A.8.6 Gestión de capacidad
- Métricas CPU/RAM/disk/MySQL connections; alertas de capacidad.

### A.8.7 Protección contra malware
- Antivirus en servidor (ClamAV), escaneo de uploads, Wordfence/Sucuri, validación MIME real de uploads.

### A.8.8 Gestión de vulnerabilidades técnicas
- `composer audit`, `npm audit`, escaneo SCA (Snyk/Dependabot), CVE de PHP/MySQL/Apache, plugins WP actualizados, ventanas de parcheo.

### A.8.9 Gestión de la configuración
- `php.ini` endurecido (`display_errors=Off`, `expose_php=Off`, `allow_url_include=Off`), MySQL con `secure-file-priv`, Apache/Nginx con headers de seguridad, gestión por código (Ansible/Terraform).

### A.8.10 Borrado de información
- Política de retención en MySQL, jobs de purga, borrado de PII a petición (RGPD art. 17).

### A.8.11 Enmascaramiento de datos
- Anonimizar dumps usados en dev/staging; UI muestra solo últimos dígitos; logs sin PII.

### A.8.12 Prevención de fuga de datos (DLP)
- Alertas en exportaciones masivas, restricción de `SELECT *` en cuentas no admin, monitorización tráfico saliente, escaneo de secretos en repos (gitleaks/truffleHog).

### A.8.13 Copias de seguridad
- `mysqldump` cifrado y diario, almacenamiento offsite, prueba mensual de restauración, retención 3-2-1, backups cifrados.

### A.8.14 Redundancia
- Replica MySQL, balanceador, failover documentado.

### A.8.15 Logging
- Logs de acceso Apache/Nginx, errores PHP, slow query log MySQL, login/logout wp-admin, intentos fallidos, cambios de privilegios. UTC.

### A.8.16 Actividades de monitorización
- SIEM/Graylog/ELK, alertas de fallos repetidos de auth, picos 5xx, queries lentas, IDS/IPS.

### A.8.17 Sincronización de relojes
- `chrony`/`ntpd` configurado.

### A.8.18 Uso de utilidades privilegiadas
- Acceso restringido a phpMyAdmin/Adminer (IP allow-list + MFA), `sudo` justificado, sin debug tools en producción.

### A.8.19 Instalación de software
- Lista blanca de paquetes, Composer/Apt repos firmados, política contra plugins WP no auditados.

### A.8.20–A.8.22 Seguridad de redes y segregación
- Firewall, VLANs separadas, BD MySQL no expuesta a internet (`bind-address` privado), DMZ para web.

### A.8.23 Filtrado web
- Proxy de salida, listas de bloqueo, restringir egress del servidor de producción.

### A.8.24 Uso de criptografía
- TLS 1.2+ en frontend y conexiones MySQL (`REQUIRE SSL`), cifrado de columnas PII, gestión de claves en vault, rotación documentada, algoritmos aprobados (AES-256, RSA-2048+, SHA-256+).

### A.8.25 Ciclo de vida de desarrollo seguro (SDLC)
- Requisitos de seguridad en historias, threat modeling, code review con checklist, SAST en CI, pruebas de seguridad antes de merge.

### A.8.26 Requisitos de seguridad en aplicaciones
- Documento de requisitos: autenticación, autorización, cifrado, logging, validación entrada, OWASP ASVS como referencia.

### A.8.27 Arquitectura y principios de ingeniería segura
- Defense in depth, least privilege, fail securely. Separación capas, ORM/prepared statements (PDO), sanitización en capa de salida, CSRF tokens, headers de seguridad.

### A.8.28 Codificación segura
- PSR-12 + guía OWASP, uso obligatorio de PDO con `prepare()`/`bindParam`, `htmlspecialchars()` / Twig auto-escape, `filter_var`, escaping contextual, prohibición de `eval`/`unserialize` de input no confiable, gestión de errores sin stack trace.

### A.8.29 Pruebas de seguridad
- SAST (PHPStan/Psalm con plugins seguridad, SonarQube), DAST (OWASP ZAP), pentest previo a release mayor, tests unitarios de funciones de seguridad.

### A.8.30 Desarrollo externalizado
- Cláusulas de seguridad en contratos con agencias/freelancers, code review obligatorio, SAST sobre código externo.

### A.8.31 Separación de entornos
- Dev, test y producción aislados. Bases de datos separadas, credenciales distintas, `.env` por entorno y NO en repo.

### A.8.32 Gestión de cambios
- PRs con aprobación, CHANGELOG, migrations versionadas, plan de rollback, ventana de despliegue, CI/CD con auditoría.

### A.8.33 Información de prueba
- Datos sintéticos o anonimizados en staging, prohibición de copiar BD producción a equipos locales sin sanitizar.

### A.8.34 Protección durante auditorías
- Accesos de auditor de solo lectura, planificación fuera de horas pico, registro de acciones.

---

## Mapeo rápido a riesgos PHP+MySQL típicos

| Riesgo común | Controles ISO aplicables |
|---|---|
| SQL Injection | A.8.27, A.8.28, A.8.29 |
| XSS / CSRF | A.8.27, A.8.28 |
| Credenciales en repo | A.8.4, A.8.12, A.8.24, A.8.31 |
| Dependencias vulnerables | A.8.8, A.8.19 |
| Backups no probados | A.8.13, A.5.30 |
| Plugins WP desactualizados | A.8.8, A.8.19, A.8.32 |
| Logs insuficientes | A.8.15, A.8.16 |
| MySQL expuesto | A.8.20, A.8.22, A.8.9 |
| TLS débil / sin HSTS | A.8.24, A.8.9 |
| Acceso compartido a wp-admin | A.5.16, A.8.2, A.8.5 |
| Dumps con PII en dev | A.8.11, A.8.31, A.8.33 |
| Sin plan de incidentes | A.5.24–A.5.28 |
| Offboarding incompleto | A.6.5, A.5.18 |

---

## Documentos mínimos esperados

1. Política de seguridad de la información
2. Política de control de accesos
3. Política criptográfica
4. Procedimiento de gestión de incidentes
5. Procedimiento de backups y restauración
6. Procedimiento de gestión de cambios
7. Registro de tratamientos RGPD (RAT)
