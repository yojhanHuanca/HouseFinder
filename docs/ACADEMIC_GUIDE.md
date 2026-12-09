# Guía de presentación académica

HouseFinder ejecuta el CRUD del catálogo en Supabase PostgreSQL mediante la Data API. SQLite conserva caché y datos auxiliares del dispositivo. La geocodificación REST usa Nominatim y el mapa muestra teselas de OpenStreetMap.

## Recorrido sugerido

1. Iniciar sesión como comprador, filtrar por operación, distrito y presupuesto, abrir un detalle, guardar favoritos y comparar propiedades.
2. Iniciar sesión como anunciante, crear un inmueble con fotos locales y ubicación, observar el estado pendiente, y revisar solicitudes.
3. Iniciar sesión como administrador, aprobar o rechazar una publicación, revisar reportes y buscar usuarios.
4. Mostrar en la app la conexión Supabase, un UUID de anuncio y el resultado de las consultas cloud; explicar RLS, el CRUD remoto y el consumo de Nominatim/OpenStreetMap para ubicación.

## Presentación y entrega

La consigna compartida pide exposición presencial en clase, individual o en pareja (1–2 personas), y enviar por Canvas los archivos requeridos con el nombre `labxy`. Verifica en Canvas si solicitan el APK, el código fuente o ambos. El APK, si compila correctamente, se genera en `build/app/outputs/flutter-apk/app-release.apk`.

## Credenciales

Las cuentas de prueba están en el README. Son locales y solo para demostración académica.
