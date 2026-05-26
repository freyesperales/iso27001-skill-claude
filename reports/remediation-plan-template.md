# Plan de Remediación — `<PROYECTO>`

**Fecha auditoría**: `<YYYY-MM-DD>`
**Estado**: backlog ordenado por severidad → esfuerzo

---

## Resumen

- Total: `<N>` ítems
- Críticos: `<X>` (estimación: `<H>` horas)
- Altos: `<Y>` (estimación: `<H>` horas)
- Medios: `<Z>`
- Bajos: `<W>`

**Recomendación**: bloquear releases hasta resolver Críticos y Altos.

---

## Críticos — resolver antes de siguiente release

### CRT-001: `<título>`

- **Severidad**: 🔴 Crítica
- **Categoría**: `<inyección | criptografía | acceso | ...>`
- **Archivo(s)**: `<src/...:LL>`
- **Control violado**: ISO 27001 `<A.X.Y>`, OWASP `<A0X:2021>`, RGPD `<art. Z>`
- **Esfuerzo**: `S` (1-2h) / `M` (medio día) / `L` (1 día) / `XL` (varios días)
- **Riesgo si no se arregla**: `<descripción del impacto real>`

**Descripción técnica**:
> ...

**Fix propuesto**:
```php
// Antes
<código vulnerable>

// Después
<código corregido>
```

**Cómo verificar el fix**:
- ...
- Comando de re-test: `...`

---

### CRT-002: ...

---

## Altos — resolver en sprint actual

### ALT-001: `<título>`

(mismo formato)

---

## Medios — resolver en próximo sprint

(formato condensado)

| ID | Título | Archivo | Control | Esfuerzo |
|---|---|---|---|---|
| MED-001 | ... | ... | ... | S |

---

## Bajos — backlog continuo

| ID | Título | Esfuerzo |
|---|---|---|
| BAJ-001 | ... | S |

---

## Quick wins (efecto alto, esfuerzo bajo)

1. ✅ Añadir `.env` a `.gitignore` y rotar credenciales — 15 min
2. ✅ Activar Fail2ban con jail SSH y Apache — 30 min
3. ✅ Aplicar `templates/htaccess-hardened.txt` — 30 min
4. ✅ Generar `SECURITY.md` desde plantilla — 5 min
5. ✅ Forzar HSTS — 10 min

---

## Tareas que requieren intervención humana (no automatizables)

- [ ] Firmar política de seguridad por dirección
- [ ] Establecer contratos art. 28 con todos los encargados
- [ ] Realizar simulacro anual de incidente
- [ ] Pentest profesional externo (si nivel Alto)

---

## Cronograma sugerido

| Semana | Tareas |
|---|---|
| Semana 1 | Críticos 1-3 + quick wins 1-5 |
| Semana 2 | Críticos restantes + altos urgentes |
| Semana 3-4 | Altos restantes |
| Mes 2 | Medios + documentación SGSI |
| Mes 3 | Bajos + CI/CD seguro + simulacro |
