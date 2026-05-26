# Política Criptográfica

> Cumple ISO 27001 A.8.24 + Decálogo INCIBE p.6

## 1. Algoritmos aprobados

### 1.1 Cifrado simétrico
- ✅ AES-256-GCM (recomendado)
- ✅ ChaCha20-Poly1305
- ❌ DES, 3DES, RC4, AES-ECB, AES-CBC sin HMAC

### 1.2 Cifrado asimétrico
- ✅ RSA 3072+ bits (mínimo 2048)
- ✅ ECDSA con curva P-256 o P-384
- ✅ Ed25519
- ❌ RSA < 2048 bits

### 1.3 Hash
- ✅ SHA-256, SHA-384, SHA-512, SHA-3
- ❌ MD5, SHA-1 (excepto checksums no-seguridad)

### 1.4 Hash de contraseñas
- ✅ Argon2id (recomendado, parámetros: m=65536, t=3, p=4)
- ✅ BCRYPT (cost ≥ 12)
- ✅ scrypt
- ❌ MD5, SHA-1, SHA-256/512 directo, PBKDF2 con bajo iter

### 1.5 Aleatoriedad
- ✅ `random_bytes()`, `openssl_random_pseudo_bytes()` (PHP)
- ✅ `crypto.randomBytes()` (Node.js)
- ❌ `rand()`, `mt_rand()`, `uniqid()` para uso criptográfico

### 1.6 TLS
- ✅ TLS 1.3 (preferido)
- ✅ TLS 1.2 con cipher suites AEAD (AES-GCM, ChaCha20)
- ❌ TLS 1.0, 1.1, SSL 3.0

## 2. Cifrado por contexto

### En tránsito
- HTTPS obligatorio en todas las comunicaciones públicas (HSTS preload)
- TLS en conexiones a BD si remota
- SSH para administración
- VPN (WireGuard / IPsec) para acceso remoto admin

### En reposo
- Cifrado de disco en laptops (BitLocker, FileVault, LUKS)
- Backups cifrados (GPG, age)
- Datos especialmente sensibles cifrados a nivel de columna en BD (AES-256-GCM con clave externa)

## 3. Gestión de claves

### Generación
- Generadas con CSPRNG (CryptGenRandom, /dev/urandom)
- Longitud apropiada al algoritmo

### Almacenamiento
- **NUNCA en código fuente ni repositorios**
- Vault (HashiCorp Vault, AWS KMS, GCP KMS, Azure Key Vault)
- En su defecto: variables de entorno gestionadas por el sistema
- Hardware Security Module (HSM) para claves críticas

### Rotación
| Tipo | Frecuencia |
|---|---|
| Claves de cifrado de datos | Anual o ante sospecha |
| API keys de servicios | 90 días recomendado |
| Certificados TLS | Antes de expirar (Let's Encrypt 90d auto-renueva) |
| Claves de firmado de releases | 1-2 años |
| Passwords admin | Solo ante sospecha de compromiso (no rotación periódica obligatoria, según NIST) |

### Distribución
- Canales cifrados (PGP, Signal)
- Nunca por email sin cifrar
- Nunca por chat de texto plano
- Confirmación verbal del fingerprint si aplica

### Destrucción
- Sobrescritura criptográfica al revocar
- Documentar fecha y operador

## 4. Certificados TLS

- **Autoridad**: Let's Encrypt (gratuito) o CA reconocida
- **Renovación**: automática (certbot)
- **OCSP stapling** activo
- **Calificación SSL Labs**: objetivo A+
- **DH parameters**: 2048 bits mínimo (`openssl dhparam -out dhparam.pem 2048`)

## 5. Datos especialmente sensibles

Aplicar cifrado de columna en BD para:
- DNI / NIF / Pasaporte
- Datos de salud
- Datos biométricos
- Datos de tarjeta de pago (idealmente NO almacenarlos — usar pasarela PCI-DSS)
- Datos bancarios (IBAN)
- Información de menores

Patrón PHP:
```php
$iv = random_bytes(12);
$ciphertext = openssl_encrypt($plaintext, 'aes-256-gcm', $key, OPENSSL_RAW_DATA, $iv, $tag);
// Almacenar: base64_encode($iv . $tag . $ciphertext)
```

## 6. Firma digital

Para integridad y autenticidad de:
- Releases de software (firmas Git tags, GPG)
- Commits (signed commits obligatorios en `main`)
- Documentos legales relevantes (eIDAS si oficial)

## 7. Anti-patrones prohibidos

- ❌ `md5($password)` o `sha1($password)`
- ❌ Cifrar con AES en modo ECB
- ❌ Cifrar sin IV/nonce aleatorio
- ❌ Reusar IV/nonce
- ❌ Cifrar sin MAC/authentication tag
- ❌ Comparar HMACs con `==` (usar `hash_equals`)
- ❌ Hardcodear claves en código
- ❌ Subir `.env` con claves al repositorio
- ❌ Cifrar contraseñas (no se cifran, se hashean)

## 8. Cumplimiento

- Auditoría anual de uso de cripto
- Migración planificada cuando algoritmo se considere inseguro
- Plan de contingencia ante compromiso de clave maestra

---

**Aprobada por**: `<Nombre, cargo>`
**Fecha**: `<YYYY-MM-DD>`
**Próxima revisión**: `<+12 meses>`
