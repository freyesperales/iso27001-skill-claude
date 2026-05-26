# Política de Seguridad

> Este archivo describe cómo reportar vulnerabilidades en este proyecto. Cumple con ISO 27001 A.6.8 (canal de reporte de eventos de seguridad) y constituye una "security disclosure policy" pública.

## Versiones soportadas

| Versión | Soporte de seguridad |
| ------- | -------------------- |
| `<X.Y>` | ✅ |
| `< X.Y` | ❌ |

## Cómo reportar una vulnerabilidad

**Por favor NO abras un issue público en GitHub para vulnerabilidades de seguridad.**

Envíanos un correo a **`security@<dominio>`** (PGP key abajo).

Información a incluir:
- Descripción de la vulnerabilidad
- Pasos para reproducirla (PoC mínimo)
- Versión afectada
- Impacto estimado
- Si conoces un fix, sugerencia

Recibirás:
- Acuse de recibo en **48h**
- Evaluación inicial en **5 días laborables**
- Plan de fix y comunicación en **15 días**
- CVE (si aplica) y crédito en release notes tras parche

## Coordinación con autoridades

Si la vulnerabilidad implica datos personales, coordinamos con:
- **AEPD** (Agencia Española de Protección de Datos) — notificación 72h si brecha confirmada
- **INCIBE-CERT** — coordinación técnica voluntaria

## Política de divulgación

Practicamos **divulgación coordinada**:
- Embargo público hasta que se publique el parche
- Plazo razonable para que usuarios actualicen
- Crédito al investigador (a menos que prefiera anonimato)

## PGP Key

```
<insertar clave pública PGP del equipo de seguridad>
```

Fingerprint: `<XXXX XXXX XXXX XXXX>`

## Bug bounty

`<Indicar si existe programa, montos, scope. Si no hay, decir "Actualmente no ofrecemos recompensa monetaria pero damos crédito público.">`

## Scope

**En scope**:
- `<dominio-principal.com>`
- API endpoints `*.api.<dominio>.com`
- Repositorios GitHub `<org/repo>`

**Fuera de scope**:
- Subdominios marketing/blog gestionados por terceros
- Ataques de denegación de servicio
- Phishing / ingeniería social al personal
- Vulnerabilidades en software de terceros no modificado por nosotros

## Contacto

- Email: `security@<dominio>`
- Responsable de seguridad: `<Nombre>` (`<email>`)
- DPO (datos personales): `<Nombre>` (`<email>`)

---

Última actualización: `<YYYY-MM-DD>`
