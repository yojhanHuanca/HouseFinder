# HouseFinder

Aplicación móvil inmobiliaria para Android desarrollada con Flutter y Dart. HouseFinder permite descubrir anuncios de demostración, filtrar el catálogo local, ubicar inmuebles en un mapa, guardar favoritos, crear colecciones, comparar opciones, solicitar visitas y administrar publicaciones por perfil.

> **Catálogo de demostración:** los anuncios sembrados, ubicaciones y fotografías son referenciales. No son ofertas verificadas ni representan inmuebles disponibles en el mercado.

## Requisitos

- Flutter 3.35 o posterior, con Dart 3.9 o posterior.
- Android SDK y un dispositivo o emulador Android.
- Para mapas y geocodificación se necesita conexión. El catálogo y las operaciones SQLite funcionan localmente.

## Ejecutar

```powershell
flutter pub get
flutter run
```

Para generar el APK:

```powershell
flutter build apk --release
```

Los resultados del análisis y de la suite de pruebas están en [`docs/TESTING.md`](docs/TESTING.md). La arquitectura, el esquema de SQLite y los servicios se describen en [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md), [`docs/DATABASE.md`](docs/DATABASE.md) y [`docs/API_SERVICES.md`](docs/API_SERVICES.md).

## Cuentas locales de demostración

| Perfil | Correo | Contraseña |
| --- | --- | --- |
| Comprador | `comprador@housefinder.demo` | `Compra2026!` |
| Anunciante | `anunciante@housefinder.demo` | `Publica2026!` |
| Administrador | `admin@housefinder.demo` | `Admin2026!` |

En el primer inicio, HouseFinder crea estas cuentas y diez anuncios de ejemplo en `housefinder.db`. También se puede crear una cuenta de comprador o anunciante desde la pantalla de acceso. La app no permite registrarse como administrador.

La autenticación es local y académica. Las contraseñas nuevas se guardan con sal y SHA-256; esto no reemplaza una solución de autenticación de producción, que debe validarse en un backend.

## Nombre en el Explorador de VS Code

Abre `HouseFinder.code-workspace` para que VS Code muestre la carpeta como **HouseFinder**. El nombre interno del paquete Flutter y la ruta física del proyecto permanecen como `flutter_application_1` para no mover la carpeta activa.

## Entrega académica

Consulta [`docs/ACADEMIC_GUIDE.md`](docs/ACADEMIC_GUIDE.md) para preparar la demostración presencial y los archivos del laboratorio.
