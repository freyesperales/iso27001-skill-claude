# Reglas de Engagement (ROE) — Modo Hacker

> Este documento DEBE ser revisado y aceptado por el propietario del sistema antes de ejecutar el modo hacker de `secure-audit`. Su finalidad es delimitar el alcance, prevenir daños y dejar trazabilidad legal/ética.

## 1. Identificación de las partes

| | |
|---|---|
| Propietario del sistema | `<Nombre completo / Organización>` |
| Email contacto | `<email>` |
| Operador (Claude Code) | `secure-audit skill v1.0` |
| Fecha de ejecución | `<YYYY-MM-DD>` |
| Ventana temporal autorizada | `<HH:MM a HH:MM>` |

## 2. Scope (recursos en alcance)

El propietario declara ser **titular o tener autorización por escrito** sobre los siguientes recursos, que son los ÚNICOS que el operador puede probar:

- [ ] **Localhost** (`127.0.0.1`, `localhost`, IPv6 `::1`) — TODO el puerto/path
- [ ] Dominios de desarrollo: `*.test`, `*.local`, `*.dev`
- [ ] Carpetas del filesystem dentro de: `<rutas absolutas>`
- [ ] Repositorios Git locales: `<rutas>`
- [ ] Dominios públicos (requiere declaración explícita):
  - `<dominio1>` — relación: `<propietario / autorizado por>`
  - `<dominio2>` — relación: `<...>`
- [ ] IPs propias específicas:
  - `<IP>` — propósito: `<staging>`

**Cualquier recurso no listado está FUERA de scope.**

## 3. Tipos de prueba autorizados

- [ ] **Scan estático de código** (lectura de archivos, sin envío de tráfico)
- [ ] **Reconocimiento pasivo** (Git history hunting, análisis de manifiestos)
- [ ] **Pruebas HTTP no destructivas** contra endpoints en scope:
  - Inyección SQL (payloads no destructivos: error-based, time-based, boolean)
  - XSS reflejado y almacenado (payloads que solo abren conexión a listener local)
  - IDOR (con cuentas creadas por el propio operador)
  - CSRF (POST de prueba que pueda revertirse)
  - SSRF (a IPs internas previamente declaradas)
  - Información expuesta (`/.env`, `/.git/HEAD`, etc.)
  - Headers de seguridad
  - File upload (archivos de prueba, no shells funcionales con persistencia)
  - Deserialization (solo confirmación, no exploit completo)
- [ ] **Brute force light** (máximo 20 intentos en endpoint de login, solo para probar rate limiting)

## 4. Tipos de prueba PROHIBIDOS

- ❌ Ataques de denegación de servicio (slow loris, ICMP flood, fork bombs, zip bombs)
- ❌ Fuzzing masivo o exhaustivo (>1000 requests por endpoint)
- ❌ Explotación que destruya datos o configuración
- ❌ Privilege escalation real en SO del servidor
- ❌ Instalación de backdoors o cuentas persistentes
- ❌ OSINT sobre personas (empleados del cliente)
- ❌ Phishing o ingeniería social
- ❌ Ataques físicos (USB drops, lockpicking)
- ❌ Modificación de DNS / certificados
- ❌ Pruebas contra producción si la app es crítica (definir staging)
- ❌ Pruebas contra recursos NO listados en scope (incluso si parecen del mismo titular)

## 5. Datos sensibles encontrados

Si durante la prueba se descubren datos personales o sensibles reales:

- ✅ Se documentan los primeros 5 caracteres + cantidad total (ej. "`fra*** @ 500 emails extraíbles`")
- ❌ NO se copia, almacena o transmite el contenido completo
- ✅ Se exige rotación inmediata de credenciales expuestas
- ✅ Si la exposición es masiva → activar plan de respuesta a brecha 72h

## 6. Limpieza obligatoria al finalizar

El operador se compromete a:
- Eliminar archivos test creados (uploads, archivos temp)
- Eliminar tablas/registros test creados en BD
- Cerrar listeners temporales
- Confirmar que ningún proceso queda corriendo
- Documentar cualquier limpieza pendiente que requiera intervención humana

## 7. Trazabilidad

Toda acción se loguea en `audits/<fecha>/hacker-trace.log` con:
- Timestamp
- Acción ejecutada
- Endpoint
- Payload (sanitizado)
- Respuesta resumida

El log es propiedad del propietario y puede ser usado como evidencia ante incidentes.

## 8. Confidencialidad

Los hallazgos del modo hacker:
- Son **información sensible**
- Solo pueden compartirse con personal autorizado del propietario
- NO se publican (ni siquiera enmascarados) sin autorización explícita
- Se almacenan en `audits/` que debe estar en `.gitignore` o cifrado

## 9. Limitación de responsabilidad

- El operador (skill) actúa según las reglas aquí descritas. Cualquier daño causado por seguir estas reglas es responsabilidad del propietario que autorizó.
- Cualquier daño causado por violar estas reglas es responsabilidad del operador.
- Esta herramienta NO sustituye un pentest profesional con autorización formal y cobertura legal completa.

## 10. Plan de comunicación durante la prueba

Si durante la prueba se detecta:
- **Vulnerabilidad crítica activa en producción** → notificar inmediatamente al propietario
- **Indicio de compromiso previo (IoC)** → detener prueba, notificar, activar plan respuesta incidentes
- **Sistema en estado anómalo** → detener prueba, notificar

## 11. Validación

El propietario CONFIRMA:

- [ ] Ha leído y entiende este documento
- [ ] Tiene autoridad para autorizar pruebas sobre los recursos listados
- [ ] El scope es exacto y completo
- [ ] La ventana temporal es correcta
- [ ] Acepta los términos

**Confirmación**: `<usuario debe escribir explícitamente "Autorizo el modo hacker con scope: <copiar scope>" en el chat>`

**Fecha y hora confirmación**: `<timestamp>`

---

## Anexo — Procedimiento ante hallazgo crítico imprevisto

Si durante la prueba el operador descubre algo que sugiere ataque real en curso por terceros (no relacionado con su prueba):

1. **Detener inmediatamente** todas las pruebas activas
2. **Documentar** lo encontrado (IPs, timestamps, IoC)
3. **Notificar** al propietario sin comunicar por canales potencialmente comprometidos
4. **No tocar** los sistemas afectados (preservar evidencia)
5. **Activar** plan de respuesta a incidentes del propietario
