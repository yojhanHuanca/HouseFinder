# Servicios geográficos

## Catálogo local

HouseFinder no usa una API inmobiliaria. Los anuncios se consultan y modifican en SQLite. La aplicación puede buscar y guardar anuncios incluso sin conexión.

## Nominatim

La app usa Dio para consultar una instancia compatible con Nominatim:

- `GET /search?q=...&format=jsonv2&countrycodes=pe&limit=5`
- `GET /reverse?lat=...&lon=...&format=jsonv2`

La búsqueda se inicia desde el formulario al tocar el botón de ubicación; no se consulta en cada pulsación. Las respuestas se guardan en `geocode_cache`, se aplica un intervalo mínimo global de un segundo entre solicitudes y se usa un User-Agent identificable (`HouseFinder/1.0`).

Un administrador puede cambiar la URL base desde **Perfil → Servicios geográficos**. Se requiere HTTPS y el servicio alternativo debe implementar rutas compatibles de búsqueda y reverse. Si la llamada falla, se muestra un error y el usuario puede introducir coordenadas a mano; no se simula una respuesta exitosa.

El servicio público de Nominatim tiene límites y condiciones de uso; revisar la [política de uso](https://operations.osmfoundation.org/policies/nominatim/) antes de distribuir la app o aumentar tráfico. Para una aplicación con usuarios reales conviene contratar o alojar un servicio de geocodificación.

## OpenStreetMap

El mapa muestra teselas de OpenStreetMap, marcadores con precio, detalle al seleccionar un inmueble y atribución visible a los colaboradores. Se solicita ubicación únicamente con permiso del usuario. La URL de teselas puede reemplazarse desde configuración administrativa.

Las teselas públicas de OSM tienen reglas de uso y capacidad limitada; HouseFinder no hace precarga ni descarga masiva. Antes de publicar o ampliar el tráfico, elegir un proveedor de teselas apropiado y cumplir su [política de teselas](https://operations.osmfoundation.org/policies/tiles/).
