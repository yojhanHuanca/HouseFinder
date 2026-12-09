# HouseFinder

Aplicación móvil inmobiliaria desarrollada con Flutter y Dart. HouseFinder consulta y administra el catálogo de propiedades en Supabase PostgreSQL, muestra sus ubicaciones con OpenStreetMap y Nominatim, y ofrece herramientas por perfil para compradores, anunciantes y administradores.

> **Catálogo de demostración:** los anuncios sembrados, ubicaciones y fotografías son referenciales. No son ofertas verificadas ni representan inmuebles disponibles en el mercado.

## Requisitos

- Flutter 3.35 o posterior, con Dart 3.9 o posterior.
- Android SDK y un dispositivo o emulador Android.
- Para Supabase, OpenStreetMap y Nominatim se necesita conexión a Internet.
- Supabase guarda el catálogo y recibe las operaciones CRUD de propiedades. SQLite conserva perfiles académicos de demostración, favoritos, solicitudes, preferencias y caché de geocodificación en el dispositivo.

## Ejecutar

```powershell
flutter pub get
flutter run
```

Para conectar el CRUD a la nube, copia `.env.supabase.example.json` como `.env.supabase.json`, agrega la URL y la clave **publishable** del proyecto Supabase y ejecuta la migración SQL de [`supabase/migrations`](supabase/migrations):

```powershell
Copy-Item .env.supabase.example.json .env.supabase.json
```

Activa **Anonymous Sign-Ins** en Supabase Auth para el modo académico y ejecuta la app pasando las variables al build:

```powershell
./run_housefinder.ps1 run
```

Para generar el APK:

```powershell
./run_housefinder.ps1 build apk --release
```

No uses una clave `service_role` en Flutter. La migración aplica RLS y limita escrituras al usuario autenticado. La arquitectura, la caché local y los servicios están descritos en [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md), [`docs/DATABASE.md`](docs/DATABASE.md) y [`docs/API_SERVICES.md`](docs/API_SERVICES.md).

## Cuentas locales de demostración

| Perfil | Correo | Contraseña |
| --- | --- | --- |
| Comprador | `comprador@housefinder.demo` | `Compra2026!` |
| Anunciante | `anunciante@housefinder.demo` | `Publica2026!` |
| Administrador | `admin@housefinder.demo` | `Admin2026!` |

En el primer inicio, HouseFinder crea estas cuentas y diez anuncios de ejemplo en `housefinder.db`. También se puede crear una cuenta de comprador o anunciante desde la pantalla de acceso. La app no permite registrarse como administrador.

La autenticación es local y académica. Las contraseñas nuevas se guardan con sal y SHA-256; esto no reemplaza una solución de autenticación de producción, que debe validarse en un backend.

## Nombre del proyecto en VS Code

Abre `HouseFinder.code-workspace` para que VS Code muestre el proyecto como **HouseFinder**. El paquete Flutter también se llama `housefinder`.

## Entrega académica

Consulta [`docs/ACADEMIC_GUIDE.md`](docs/ACADEMIC_GUIDE.md) para preparar la demostración presencial y los archivos del laboratorio.
