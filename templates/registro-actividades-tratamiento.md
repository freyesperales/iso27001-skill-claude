# Registro de Actividades de Tratamiento (RAT)

> **Obligatorio por el art. 30 RGPD** para organizaciones que tratan datos personales no ocasionalmente.

## Datos del Responsable del Tratamiento

| Campo | Valor |
|---|---|
| Razón social | `<NOMBRE LEGAL>` |
| NIF | `<XXXXXXXXX>` |
| Domicilio | `<dirección completa>` |
| Email contacto | `<email@dominio>` |
| Teléfono | `<+34 ...>` |
| Sitio web | `<https://...>` |
| Representante legal | `<Nombre>` |

## Delegado de Protección de Datos (DPO)

`<Si existe — obligatorio para sector público, datos a gran escala, datos sensibles>`

| Campo | Valor |
|---|---|
| Nombre | `<...>` |
| Email | `dpo@<dominio>` |
| Inscripción AEPD | `<número o "pendiente">` |

---

## Tratamientos identificados

### Tratamiento 1 — `<NOMBRE>` (ej. "Gestión de usuarios web")

**Finalidad**:
> Descripción clara de para qué se tratan los datos.

**Base legal (art. 6 RGPD)**:
- [ ] Consentimiento del interesado (art. 6.1.a)
- [ ] Ejecución de contrato (art. 6.1.b)
- [ ] Obligación legal (art. 6.1.c)
- [ ] Interés vital (art. 6.1.d)
- [ ] Interés público (art. 6.1.e)
- [ ] Interés legítimo (art. 6.1.f) — especificar: `<razón>`

**Categorías de interesados**:
- [ ] Usuarios web registrados
- [ ] Clientes
- [ ] Proveedores
- [ ] Empleados
- [ ] Solicitantes de empleo
- [ ] Suscriptores newsletter
- [ ] Otros: `<...>`

**Categorías de datos personales**:
- [ ] Identificativos (nombre, DNI/NIF, dirección)
- [ ] Contacto (email, teléfono)
- [ ] Características personales (edad, género, estado civil)
- [ ] Económicos (datos bancarios, ingresos)
- [ ] Académicos / profesionales (CV, formación)
- [ ] Datos de tráfico web (IP, cookies, navegación)
- [ ] **Datos especialmente protegidos** (art. 9): salud, biométricos, ideología, religión, afiliación sindical, vida sexual, datos de menores
- [ ] **Datos sobre infracciones** (art. 10)
- [ ] Otros: `<...>`

**Categorías de destinatarios**:
- Empresas del grupo: `<...>`
- Encargados de tratamiento (con contrato art. 28):
  - Hosting: `<proveedor>`
  - Email marketing: `<proveedor>`
  - CRM: `<proveedor>`
  - Pasarela de pago: `<proveedor>`
  - Otros: `<...>`
- Administración pública (obligación legal): `<AEAT, SS, etc.>`
- Terceros con consentimiento explícito: `<...>`

**Transferencias internacionales** (fuera del EEE):
- [ ] No hay
- [ ] Sí → especificar:
  - País destino: `<...>`
  - Proveedor: `<...>`
  - Garantía: `<EU-US DPF | SCC + medidas suplementarias | decisión adecuación>`

**Plazo de conservación**:
> Específico por tipo de dato. Ejemplo:
> - Datos contractuales: 6 años (Ley General Tributaria)
> - Datos de marketing: hasta retirada de consentimiento
> - Logs de acceso: 12 meses
> - CV no contratado: 1 año

**Medidas técnicas y organizativas** (art. 32):
- [ ] Cifrado en tránsito (TLS 1.2+)
- [ ] Cifrado en reposo (BD, backups)
- [ ] Seudonimización donde aplica
- [ ] Control de accesos basado en roles
- [ ] MFA en accesos privilegiados
- [ ] Logs de auditoría
- [ ] Backups cifrados y probados
- [ ] Procedimiento respuesta brechas <72h
- [ ] Formación periódica del personal
- [ ] Acuerdo confidencialidad firmado por personal
- [ ] Otros: `<...>`

**Cómo ejercer derechos**:
- Email: `arsopl@<dominio>` o `dpo@<dominio>`
- Formulario web: `<URL>`
- Postal: `<dirección>`
- Plazo de respuesta: 1 mes (ampliable a 3)

---

### Tratamiento 2 — `<NOMBRE>` (ej. "Newsletter y marketing")

(repetir bloque anterior)

---

### Tratamiento 3 — `<NOMBRE>` (ej. "Gestión de pedidos / WooCommerce")

(repetir bloque anterior)

---

### Tratamiento N — `<...>`

---

## Tratamientos para verificar si están incluidos

- [ ] Formulario de contacto
- [ ] Formulario de cotización
- [ ] Registro de usuarios
- [ ] Login con redes sociales
- [ ] Cookies y rastreo web
- [ ] Newsletter / boletín
- [ ] Compras / facturación
- [ ] Gestión de empleados (RRHH)
- [ ] Videovigilancia (si hay cámaras)
- [ ] Procesos selección personal
- [ ] Tratamiento de proveedores
- [ ] Programa de fidelización
- [ ] Atención al cliente (helpdesk)
- [ ] Marketing por SMS / WhatsApp
- [ ] Eventos / inscripciones
- [ ] Encuestas
- [ ] Soporte técnico (datos de soporte)
- [ ] Backups (donde residen las copias)
- [ ] Logs de seguridad

---

## Análisis de Riesgos (art. 32)

| Tratamiento | Riesgo identificado | Probabilidad | Impacto | Medida mitigación |
|---|---|---|---|---|
| Gestión usuarios | Acceso no autorizado | Media | Alto | MFA admin + logs + WAF |
| Newsletter | Filtrado lista | Baja | Medio | Cifrado BD + segregación |
| ... | ... | ... | ... | ... |

---

## Evaluación de Impacto (DPIA) — art. 35

¿Algún tratamiento requiere DPIA?

- [ ] Sí — detallar cuál y referenciar DPIA
- [ ] No — justificar por qué (criterios de la lista AEPD)

---

## Revisiones

| Fecha | Cambio | Responsable |
|---|---|---|
| `<YYYY-MM-DD>` | Versión inicial | `<Nombre>` |

**Próxima revisión obligatoria**: `<+12 meses>`
