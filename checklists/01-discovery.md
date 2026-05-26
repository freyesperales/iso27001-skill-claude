# Checklist 01 — Discovery

> Inventario inicial del proyecto antes de auditar. Sin tocar nada, solo leer.

## A — Detección de stack (automático)

Ejecuta en paralelo con Glob:
- `**/*.php` → si hay → **PHP detectado**
- `**/*.js`, `**/*.ts`, `**/*.jsx`, `**/*.tsx` → **JS/TS detectado**
- `**/composer.json` → **Composer**
- `**/package.json` → **npm/pnpm/yarn**
- `**/wp-config.php` → **WordPress**
- `**/wp-content/plugins/woocommerce/*` → **WooCommerce**
- `**/artisan` → **Laravel**
- `**/bin/console`, `**/symfony.lock` → **Symfony**
- `**/Dockerfile`, `**/docker-compose.yml` → **Docker**
- `**/.htaccess`, `**/apache.conf` → **Apache**
- `**/nginx.conf`, `**/*.nginx` → **Nginx**
- `**/requirements.txt`, `**/pyproject.toml` → **Python**
- `**/go.mod` → **Go**

## B — Inventario de archivos sensibles

Glob y verificar existencia + permisos:
- `.env`, `.env.local`, `.env.production`
- `.git/`
- `wp-config.php`
- `config.php`, `config/database.php`
- `composer.json`, `composer.lock`
- `package.json`, `package-lock.json`, `yarn.lock`, `pnpm-lock.yaml`
- `*.sql`, `*.dump`, `backup*.tar.gz`
- `private.key`, `*.pem`, `*.p12`, `*.pfx`
- `id_rsa`, `id_ed25519`

## C — Lectura de manifiestos

**Leer si existen**:
1. `composer.json` → extraer require + require-dev, versiones, scripts
2. `package.json` → extraer dependencies + devDependencies, scripts
3. `composer.lock` → hash de versiones lockadas
4. `Dockerfile` → base image, exposed ports, USER
5. `docker-compose.yml` → servicios, redes, volumes, secrets
6. `.htaccess` → reglas activas
7. `wp-config.php` → constantes definidas (DB_*, AUTH_KEY, table_prefix, debug flags)
8. `.gitignore` → verificar que cubre `.env`, `vendor/`, `node_modules/`
9. `README.md` → instrucciones de setup
10. `.github/workflows/` → pipelines existentes
11. `.gitlab-ci.yml` → pipeline existente

## D — Versiones críticas

Si PHP detectado:
- `php -v` (si Bash disponible)
- O leer `composer.json` campo `require.php`
- **PHP < 8.1 = EOL en algunos contextos** — flag warning

Si WordPress:
- `wp-includes/version.php` → `$wp_version`
- Plugins activos: leer `wp-content/plugins/*/` directorios + intentar `style.css`/`*.php` headers
- **WP < 6.4 = warning, < 6.0 = crítico**

Si Composer:
- Versiones de paquetes críticos: Laravel, Symfony, Guzzle, Monolog, Twig, PHPMailer
- Cruzar con CVEs (manual o vía `composer audit` si disponible)

## E — Hosting target

Preguntar al usuario:
1. ¿Dónde se aloja en producción? (cPanel / VPS / Docker / Kubernetes / Vercel / serverless)
2. ¿Mismo servidor para web y BD?
3. ¿Hay CDN/WAF delante? (Cloudflare, Sucuri, AWS WAF)
4. ¿Servidor web? (Apache / Nginx / LiteSpeed / OpenLiteSpeed)
5. ¿OS? (Linux + distro, Windows Server)

## F — Datos del proyecto

Preguntar:
1. ¿Trata datos personales? → si sí, RGPD aplica
2. ¿Datos especialmente protegidos? (salud, biométricos, ideología, infancia) → DPIA obligatoria
3. ¿Procesa pagos? → PCI-DSS aplica además
4. ¿Hay sector regulado? (sanidad, financiero, telecomunicaciones)
5. ¿Es proveedor del sector público? → ENS RD 311/2022 puede aplicar
6. ¿Trabaja con menores? → consideraciones adicionales LOPDGDD
7. ¿Hay transferencias internacionales de datos? (CDN, cloud, SaaS no UE)

## G — Equipo

Preguntar:
1. ¿Cuántas personas con acceso al código?
2. ¿Cuántas con acceso a producción?
3. ¿Hay DPO designado?
4. ¿Hay responsable de seguridad designado?
5. ¿Hay personal externo (freelancers, agencias)?

## Output

Generar `audits/<fecha>/00-discovery.md` con:

```markdown
# Discovery — <fecha>

## Stack detectado
- Lenguajes: ...
- Frameworks: ...
- Base de datos: ...
- Hosting: ...

## Archivos sensibles encontrados
- ...

## Versiones críticas
- PHP: X.Y.Z (estado: soportado/EOL)
- WordPress: X.Y (estado: ...)
- Composer deps con CVE: N

## Configuración leída
- `.htaccess` presente: sí/no
- `wp-config.php` presente: sí/no
- `.env` en `.gitignore`: sí/no
- CI/CD: ...

## Contexto del proyecto
- Trata PII: sí/no
- DPIA aplicable: sí/no
- ENS aplicable: sí/no
- PCI-DSS aplicable: sí/no

## Equipo
- N personas con acceso código
- M personas con acceso producción
- DPO: sí/no
- Responsable seguridad: sí/no
```
