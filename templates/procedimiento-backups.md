# Procedimiento de Backups y Restauración

> Cumple ISO 27001 A.8.13, A.5.30 + Decálogo INCIBE p.3

## 1. Objetivo
Asegurar disponibilidad de la información mediante copias de seguridad regulares, cifradas, probadas y almacenadas conforme a la regla 3-2-1.

## 2. Regla 3-2-1
- **3 copias** de los datos (1 producción + 2 backups)
- En **2 medios** distintos (ej. disco local + cloud)
- **1 offsite** (otra ubicación geográfica)

## 3. Activos a respaldar

| Activo | Tipo | Frecuencia | Retención | Cifrado |
|---|---|---|---|---|
| Base de datos MySQL | Lógico (mysqldump) | Diaria | 30 días | ✅ GPG/age |
| Base de datos MySQL | Físico (snapshot) | Semanal | 12 semanas | ✅ |
| Archivos uploads/media | Incremental | Diaria | 30 días | ✅ |
| Código fuente | Git remoto | Continuo | ∞ | TLS |
| Configuración servidor | Snapshot/copia | Semanal | 12 semanas | ✅ |
| Logs (auditoría) | rsync | Diaria | 12 meses | ✅ |
| Email corporativo | Proveedor + export | Mensual | 12 meses | ✅ |

## 4. Procedimiento técnico

### 4.1 MySQL diario (cron 02:00 UTC)
```bash
#!/bin/bash
DATE=$(date +%Y-%m-%d)
BACKUP_DIR=/var/backups/mysql
TARGET="${BACKUP_DIR}/db_${DATE}.sql.gz.gpg"

mysqldump --single-transaction --quick --routines --triggers --events \
  -u backup_user -p"${MYSQL_BACKUP_PWD}" miapp_db \
  | gzip \
  | gpg --encrypt --recipient backup@empresa.com -o "${TARGET}"

# Verificar tamaño > 0
[ -s "${TARGET}" ] || { echo "Backup vacío"; exit 1; }

# Sync offsite
rclone copy "${TARGET}" backblaze:bucket-backups/mysql/

# Limpiar local > 30d
find "${BACKUP_DIR}" -name "db_*.sql.gz.gpg" -mtime +30 -delete
```

### 4.2 Archivos diario
```bash
rsync -av --delete /var/www/uploads/ /var/backups/uploads/
tar czf - /var/backups/uploads | gpg --encrypt -r backup@empresa.com | rclone rcat backblaze:bucket-backups/uploads/uploads_$(date +%F).tar.gz.gpg
```

### 4.3 Configuración semanal
- `/etc/`
- `/var/www/*/`
- `~/.ssh/authorized_keys`
- `crontab -l`
- Snapshot completo si VPS lo permite

## 5. Almacenamiento

| Destino | Uso | Cifrado |
|---|---|---|
| Disco local servidor | Buffer rápido | ✅ |
| NAS oficina | Copia local | ✅ |
| Backblaze B2 / AWS S3 / Wasabi | Offsite | ✅ + Object Lock |
| Cinta LTO (si crítico) | Long term | ✅ |

## 6. Verificación

### 6.1 Diaria (automática)
- Verificar archivo > 0 bytes
- Verificar `gpg --list-packets` no falla
- Verificar checksum

### 6.2 Mensual (manual)
- Restauración de prueba en entorno aislado
- Verificar integridad estructural BD
- Tiempo restauración medido (debe cumplir RTO)
- Documentar en `backup-test-log.md`

### 6.3 Anual
- Restauración completa simulada
- Documentar en `disaster-recovery-test.md`

## 7. Restauración (RTO/RPO)

| Métrica | Objetivo |
|---|---|
| **RTO** (Recovery Time Objective) | `<4 horas>` |
| **RPO** (Recovery Point Objective) | `<24 horas>` (último backup diario) |

### Procedimiento restauración BD
```bash
# 1. Descargar backup
rclone copy backblaze:bucket-backups/mysql/db_YYYY-MM-DD.sql.gz.gpg ./

# 2. Descifrar
gpg --decrypt db_YYYY-MM-DD.sql.gz.gpg | gunzip > restore.sql

# 3. Verificar
head -20 restore.sql
tail -20 restore.sql

# 4. Restaurar (en entorno test primero)
mysql -u root -p miapp_test < restore.sql

# 5. Verificar integridad
mysql -e "SELECT COUNT(*) FROM users; SELECT COUNT(*) FROM orders;" miapp_test
```

## 8. Cifrado y claves

- Algoritmo: GPG con clave 4096 bits o `age`
- Clave en HSM o gestor (1Password, Vault)
- Múltiples destinatarios (operador 1, operador 2, escrow legal si crítico)
- Backup de la propia clave en otra ubicación segura (sin esto los backups son inútiles)

## 9. Cumplimiento RGPD

- Backups son tratamiento de datos → incluir en RAT
- Si usuario solicita supresión (art. 17): documentar imposibilidad de borrar de backups históricos pero excluir en próximas restauraciones
- Retención debe alinearse con plazos del tratamiento

## 10. Roles
- **Responsable backups**: `<Nombre>`
- **Suplente**: `<Nombre>`
- **Verificador externo** (auditoría): `<Nombre o externo>`

## 11. Documentación de pruebas
Mantener registro de:
- Fecha de prueba
- Resultado (OK/KO + tiempo)
- Operador
- Notas

Plantilla mínima:
```
| Fecha | Prueba | Operador | RTO real | RPO real | Estado | Notas |
|---|---|---|---|---|---|---|
| 2026-01-15 | Restauración mensual BD | F. Reyes | 35min | <24h | ✅ | OK |
```
