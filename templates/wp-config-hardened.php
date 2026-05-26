<?php
/**
 * wp-config.php endurecido — bloque de hardening
 *
 * Pegar ANTES de "/* That's all, stop editing! */" en wp-config.php existente.
 * Cumple ISO 27001 A.8.5, A.8.9 + Decálogo INCIBE p.5
 *
 * Permisos del archivo: 440 o 600 (chmod 440 wp-config.php)
 * Propietario: usuario web (apache/nginx/www-data)
 */

// ============================================
// 1. DATABASE (no debería estar en este snippet, pero recordar)
// ============================================
// define('DB_HOST', '127.0.0.1');  // NO localhost (que resuelve a socket)
// $table_prefix = 'wp_xY7zQ_';     // PREFIX CUSTOM, no 'wp_'

// ============================================
// 2. SALTs — REGENERAR con https://api.wordpress.org/secret-key/1.1/salt/
// ============================================
// (deben ser únicas por instalación)
// define('AUTH_KEY',         'X@(... 64 chars random');
// define('SECURE_AUTH_KEY',  '...');
// define('LOGGED_IN_KEY',    '...');
// define('NONCE_KEY',        '...');
// define('AUTH_SALT',        '...');
// define('SECURE_AUTH_SALT', '...');
// define('LOGGED_IN_SALT',   '...');
// define('NONCE_SALT',       '...');

// ============================================
// 3. DEBUG (producción)
// ============================================
define('WP_DEBUG', false);
define('WP_DEBUG_DISPLAY', false);
define('WP_DEBUG_LOG', '/var/log/wp/debug.log');
// fuera de webroot, retener 30d
@ini_set('display_errors', 0);
define('SCRIPT_DEBUG', false);
define('CONCATENATE_SCRIPTS', false);

// ============================================
// 4. Forzar SSL en admin y login
// ============================================
define('FORCE_SSL_ADMIN', true);

// ============================================
// 5. Deshabilitar edición de archivos desde admin
// ============================================
define('DISALLOW_FILE_EDIT', true);
// Si los plugins se gestionan vía Composer/Git, también:
define('DISALLOW_FILE_MODS', true);
// (esto bloquea instalar/actualizar plugins desde admin — solo CLI/Composer)

// ============================================
// 6. Bloquear ejecución de PHP en uploads
// ============================================
// (Esto se hace en .htaccess de wp-content/uploads/, no aquí)

// ============================================
// 7. Limitar revisiones de posts (evita bloat BD)
// ============================================
define('WP_POST_REVISIONS', 5);
define('AUTOSAVE_INTERVAL', 300);

// ============================================
// 8. Trash más corta
// ============================================
define('EMPTY_TRASH_DAYS', 7);

// ============================================
// 9. Memoria
// ============================================
define('WP_MEMORY_LIMIT', '256M');
define('WP_MAX_MEMORY_LIMIT', '512M');

// ============================================
// 10. Cron
// ============================================
// Desactivar cron por request, ejecutar por system cron (más confiable):
// define('DISABLE_WP_CRON', true);
// y en crontab: */15 * * * * curl https://dominio.com/wp-cron.php?doing_wp_cron > /dev/null 2>&1

// ============================================
// 11. Updates automáticos
// ============================================
define('WP_AUTO_UPDATE_CORE', 'minor');
// (mayor sí solo si pruebas previas; menor + security: siempre)
define('AUTOMATIC_UPDATER_DISABLED', false);

// ============================================
// 12. Cookies endurecidas
// ============================================
@ini_set('session.cookie_httponly', 1);
@ini_set('session.cookie_secure', 1);
@ini_set('session.cookie_samesite', 'Lax');

// ============================================
// 13. Bloquear acceso por IP a wp-admin (opcional)
// ============================================
// add_action('init', function() {
//   if (is_admin() && !in_array($_SERVER['REMOTE_ADDR'], ['1.2.3.4', '5.6.7.8'])) {
//     wp_die('Acceso restringido');
//   }
// });

// ============================================
// 14. Headers anti-clickjacking + content-type
// ============================================
@header('X-Content-Type-Options: nosniff');
@header('X-Frame-Options: SAMEORIGIN');
@header('Referrer-Policy: strict-origin-when-cross-origin');

// ============================================
// 15. URLs forzadas (evita XSS via Host header)
// ============================================
// define('WP_HOME',    'https://dominio.com');
// define('WP_SITEURL', 'https://dominio.com');

// ============================================
// 16. Tabla prefix custom (recordatorio — ya arriba)
// ============================================
// $table_prefix = 'wp_xY7zQ_';

// ============================================
// 17. Limit Login Attempts (plugin externo recomendado)
// ============================================
// Plugin: "Limit Login Attempts Reloaded" o "WPS Limit Login"

// ============================================
// 18. 2FA admin (plugin externo recomendado)
// ============================================
// Plugin: "Two Factor" (oficial), "WP 2FA", "miniOrange 2FA"

// ============================================
// 19. Bloquear XML-RPC si no se usa
// ============================================
add_filter('xmlrpc_enabled', '__return_false');

// ============================================
// 20. Eliminar versión WP del HTML output
// ============================================
remove_action('wp_head', 'wp_generator');
add_filter('the_generator', '__return_empty_string');

/* Resto del wp-config.php original (require_once ABSPATH . 'wp-settings.php'; etc.) */
