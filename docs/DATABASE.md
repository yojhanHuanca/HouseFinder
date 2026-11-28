# Esquema SQLite

Base `housefinder.db`, versión actual 1. Cada conexión activa `PRAGMA foreign_keys = ON`. Las claves foráneas y restricciones se crean en `AppDatabase`.

## Tablas principales

| Tabla | Uso y relaciones |
| --- | --- |
| `users` | Perfil, correo único sin distinción de mayúsculas, rol, sal/hash y estado activo. |
| `properties` | Anuncios, propietario, precio, ubicación, coordenadas, áreas, publicación y estado comercial separados. |
| `property_images` | Rutas/URLs de fotos, orden y fotografía principal; no contiene bytes de imagen. |
| `property_features` | Características normalizadas por inmueble. |
| `favorites` | Relación única comprador–inmueble. |
| `comparisons` | Comparaciones guardadas por comprador. |
| `comparison_items` | Inmuebles de cada comparación; el repositorio limita las nuevas comparaciones a cuatro. |
| `collections` | Colecciones del comprador, nombre único por usuario y nota. |
| `collection_items` | Propiedades y nota personal por colección. |
| `requests` | Solicitudes de visita, interesado, anunciante, horario y estado. |
| `notifications` | Avisos locales por usuario y marca de lectura. |
| `search_history` | Consultas recientes por comprador. |
| `property_reports` | Reportes, motivo, detalle y resolución administrativa. |
| `property_views` | Eventos de visualización, con usuario opcional. |
| `price_history` | Cambios de precio por propiedad. |
| `moderation_history` | Decisiones administrativas, actor y motivo. |
| `geocode_cache` | Direcciones y coordenadas obtenidas mediante el servicio geográfico. |
| `app_settings` | URLs configurables de geocodificación y teselas. |

## Restricciones relevantes

- Roles: `buyer`, `advertiser`, `admin`.
- Publicación: `draft`, `pending`, `published`, `rejected`, `hidden`.
- Estado comercial: `available`, `reserved`, `sold`, `rented`.
- Solicitudes: `pending`, `accepted`, `rejected`, `cancelled`, `completed`.
- Precios, áreas, habitaciones, baños y cocheras no pueden ser negativos.
- Latitud/longitud están limitadas a sus rangos geográficos.
- Relaciones de imágenes, favoritos, elementos de comparación y colecciones se eliminan en cascada según corresponda.
- Usuarios referenciados como propietarios, anunciantes, compradores o moderadores no se eliminan en cascada para conservar integridad.

## Operaciones transaccionales

Crear/actualizar anuncios con fotos e historial de precios, guardar comparaciones y aplicar decisiones de moderación usan transacciones. La eliminación de propiedades limpia sus dependencias en cascada.
