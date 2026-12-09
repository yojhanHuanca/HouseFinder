# Arquitectura de HouseFinder

## Capas

- **Presentation:** pantallas Flutter por rol, widgets reutilizables, formularios y navegación inferior.
- **State:** `HouseProvider` expone sesión, filtros, anuncios, favoritos y selección del comparador.
- **Domain:** modelos `AppUser` y `Property`.
- **Data:** `HouseRepository` aplica reglas de acceso y coordina Supabase con la caché local.
- **Core:** `CloudPropertyService` usa la Supabase Data API; SQLite conserva datos auxiliares; Dio consulta Nominatim.

## Flujo de datos

```text
Pantalla → HouseProvider → HouseRepository → Supabase Data API → PostgreSQL
                                      ↘ SQLite (caché y funciones auxiliares)
                           ↘ NominatimService → Dio → Nominatim
Mapa Flutter → teselas OpenStreetMap (con atribución)
```

Supabase es el origen de verdad del catálogo y ejecuta el CRUD de anuncios. SQLite conserva perfiles académicos de demostración, favoritos, solicitudes, preferencias y una copia local para mantener IDs estables. Nominatim no provee ni inventa inmuebles: únicamente busca direcciones y coordenadas. Las respuestas de geocodificación se almacenan en `geocode_cache` para reducir llamadas.

## Roles y control de acceso

- `buyer`: explora, filtra, guarda favoritos y colecciones, compara, solicita visitas y reporta anuncios.
- `advertiser`: crea y edita sus propias propiedades, gestiona el estado comercial y solicitudes.
- `admin`: revisa anuncios, resuelve reportes, activa/desactiva cuentas y configura endpoints geográficos.

Las acciones sensibles vuelven a comprobar rol, propiedad del registro y estado de la cuenta en `HouseRepository`. La navegación por sí sola no concede permisos.

La autenticación inicial es local y demostrativa. Las altas pueden elegir comprador o anunciante; la cuenta administradora se crea únicamente en el seed de la base local.

## Estructura

```text
lib/
  app_shell.dart
  main.dart
  core/
    database/app_database.dart
    services/nominatim_service.dart
    theme/app_theme.dart
    widgets/
  data/house_repository.dart
  domain/
  features/
    admin/
    advertiser/
    auth/
    buyer/
    shared/
  providers/house_provider.dart
test/
docs/
```

## Persistencia

`AppDatabase` crea `housefinder.db` en el directorio de documentos de la app, activa claves foráneas y asigna una versión de esquema. La caché local se conserva al cerrar la aplicación. Las fotos elegidas se guardan como archivos locales mediante el selector de Android; SQLite conserva su ruta. Las imágenes precargadas son URLs referenciales.
