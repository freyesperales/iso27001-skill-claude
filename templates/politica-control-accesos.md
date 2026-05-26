# Política de Control de Accesos

> Cumple ISO 27001 A.5.15–18, A.8.2–5 + Decálogo INCIBE p.2

## 1. Propósito
Garantizar que el acceso a sistemas y datos se basa en el principio de **mínimo privilegio** y **necesidad de conocer**.

## 2. Principios
- **Identificación única** por persona. Sin cuentas compartidas.
- **Mínimo privilegio**: cada cuenta tiene solo los permisos estrictamente necesarios.
- **Segregación de funciones**: ninguna persona ejecuta acciones críticas sin revisión.
- **Revisión periódica**: cuentas se revisan cada 3 meses.
- **Trazabilidad**: todo acceso queda registrado.

## 3. Tipos de cuentas

| Tipo | Características |
|---|---|
| **Usuario estándar** | Acceso a su área de trabajo. Sin privilegios admin. |
| **Usuario avanzado** | Acceso ampliado a áreas operativas. Sin acceso a sistemas críticos. |
| **Administrador** | Acceso administrativo. MFA obligatorio. Justificación documentada. |
| **Cuenta de servicio** | Aplicación a aplicación. Credenciales en vault. Sin login interactivo. |
| **Cuenta temporal** | Para terceros con plazo definido. Auto-expiración. |

## 4. Autenticación

### 4.1 Contraseñas
- Mínimo 12 caracteres
- Sin máximos artificiales
- Diccionario de contraseñas comunes bloqueado
- Almacenamiento con `password_hash()` (Argon2id o BCRYPT cost 12+)
- No reutilización de últimas 5
- Cambio forzado solo ante indicio de compromiso (NIST no exige rotación periódica)

### 4.2 MFA — obligatorio en:
- Cuentas administrativas
- Acceso al código fuente
- Acceso a paneles cloud (AWS, GCP, Azure, cPanel)
- VPN
- Acceso a bases de datos
- Email corporativo

### 4.3 Federación
Donde sea posible, usar SSO con proveedor de identidad (Google Workspace, Azure AD, Auth0). Reduce credenciales que gestionar.

## 5. Procedimiento de alta (onboarding)

1. Petición formal con justificación
2. Aprobación del responsable del área
3. Definición de permisos exactos (formulario)
4. Creación de cuenta(s)
5. Comunicación de credenciales por canal seguro (no email sin cifrar)
6. Firma de NDA y políticas
7. Formación inicial de seguridad
8. Registro en inventario

## 6. Procedimiento de baja (offboarding)

Checklist a ejecutar en el día de baja:

- [ ] Revocar accesos a sistemas internos
- [ ] Revocar SSH, SFTP
- [ ] Revocar acceso a repositorios (GitHub, GitLab)
- [ ] Revocar acceso a cloud (AWS IAM, GCP, Azure)
- [ ] Cambiar credenciales compartidas (DB, APIs si las conocía)
- [ ] Revocar accesos físicos (tarjetas, llaves)
- [ ] Recuperar equipos
- [ ] Borrar datos en dispositivos BYOD si aplica
- [ ] Cerrar email corporativo o redirigir
- [ ] Eliminar de listas de distribución
- [ ] Documentar entrega de credenciales si las gestionaba

Responsable: RRHH + Responsable de Seguridad. Plazo: día de baja.

## 7. Revisión periódica
- Trimestral: revisar cuentas activas vs personal real
- Semestral: revisar permisos por cuenta (¿siguen siendo necesarios?)
- Anual: auditoría completa

## 8. Acceso de terceros
- Contrato firmado (incluye cláusulas seguridad)
- Cuentas con expiración automática
- Acceso solo a lo necesario
- Logs específicos
- Revisión post-trabajo

## 9. Acceso remoto
- VPN obligatoria para administración
- MFA en VPN
- Dispositivo cifrado
- Antivirus actualizado
- No usar redes WiFi públicas para acceso administrativo

## 10. Excepciones
Cualquier excepción a esta política requiere:
- Justificación escrita
- Aprobación del Responsable de Seguridad
- Plazo definido
- Revisión periódica
