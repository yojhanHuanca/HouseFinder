# APIs de HouseFinder

## Supabase Data API para anuncios

`CloudPropertyService` implementa el CRUD de anuncios mediante la API REST/Data API de Supabase sobre PostgreSQL. Con el proyecto configurado, HouseFinder consulta el catálogo remoto y ejecuta allí la creación, edición, moderación y eliminación de filas en `public.properties`. Una consulta inicial a la tabla valida el acceso real a la Data API. La migración y las políticas de acceso están en [`supabase/migrations/202612070001_housefinder_properties.sql`](../supabase/migrations/202612070001_housefinder_properties.sql).

SQLite guarda perfiles académicos, favoritos, solicitudes, preferencias y caché de geocodificación. También conserva una copia local de anuncios recibidos de Supabase para las pantallas que necesitan un ID local. Al publicar o actualizar, Supabase debe confirmar la escritura antes de mostrarla como completada. La app usa únicamente una clave pública `publishable`; las políticas RLS limitan las escrituras al propietario autenticado. No se incluye una clave `service_role` en el cliente.

Para ejecutar con nube, copia [`.env.supabase.example.json`](../.env.supabase.example.json) como `.env.supabase.json`, completa la URL del proyecto y la clave pública, habilita Anonymous Sign-Ins, ejecuta la migración y usa `./run_housefinder.ps1 run` o `./run_housefinder.ps1 build apk --release`. El JSON local está excluido de Git.

## Nominatim

La app usa Dio para consultar una instancia compatible con Nominatim:

- `GET /search?q=...&format=jsonv2&countrycodes=pe&limit=5`
- `GET /reverse?lat=...&lon=...&format=jsonv2`

La búsqueda se inicia desde el formulario al tocar el botón de ubicación; no se consulta en cada pulsación. Las respuestas se guardan en `geocode_cache`, se aplica un intervalo mínimo global de un segundo entre solicitudes y se usa un User-Agent identificable (`HouseFinder/1.0`).

Un administrador puede cambiar la URL base desde **Perfil → Servicios geográficos**. Se requiere HTTPS y el servicio alternativo debe implementar rutas compatibles de búsqueda y reverse. Si la llamada falla, se muestra un error y el usuario puede introducir coordenadas a mano; no se simula una respuesta exitosa.

El servicio público de Nominatim tiene límites y condiciones de uso; revisar la [política de uso](https://operations.osmfoundation.org/policies/nominatim/) antes de distribuir la app o aumentar tráfico. Para una aplicación con usuarios reales conviene contratar o alojar un servicio de geocodificación.

## OpenStreetMap

El widget `flutter_map` solicita imágenes de mapa al servicio público de teselas:

- GET https://tile.openstreetmap.org/{z}/{x}/{y}.png
- Muestra de Lima/Callao: https://tile.openstreetmap.org/12/1170/2186.png

HouseFinder ensambla estas teselas y coloca encima los marcadores de inmuebles. El endpoint de teselas solo entrega imágenes cartográficas; no provee los anuncios. El mapa mantiene la atribución visible a los colaboradores y solo solicita la ubicación del dispositivo cuando el usuario otorga permiso. La URL de teselas puede reemplazarse desde configuración administrativa.

Las teselas públicas de OSM tienen reglas de uso y capacidad limitada; HouseFinder no hace precarga ni descarga masiva. Antes de publicar o ampliar el tráfico, elegir un proveedor de teselas apropiado y cumplir su [política de teselas](https://operations.osmfoundation.org/policies/tiles/).
