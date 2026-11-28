# Validación

## Comandos

Desde la raíz del proyecto:

```powershell
flutter analyze
flutter test
flutter build apk --release
```

## Cobertura automatizada

Resultado de la ejecución final: **13 pruebas aprobadas** con `flutter test --no-pub`.

- Inicialización del esquema, cuentas y diez anuncios de demostración.
- Inicio de sesión correcto e incorrecto.
- Combinación de filtros SQL.
- Crear, editar, borrar anuncios y fotos; registro de cambios de precio.
- Favoritos sin duplicados y colecciones.
- Comparación persistida con límite de cuatro.
- Solicitud futura, notificación al anunciante y control por rol.
- Moderación con motivo de rechazo.
- Registro local, contraseña no guardada en texto plano y prohibición de alta de administradores.
- Búsqueda/reverse de Nominatim mediante adaptador HTTP simulado, caché y catálogo local disponible tras error de red.
- Prueba widget del acceso y entrada al catálogo del comprador.

Las pruebas SQLite usan `sqflite_common_ffi` con una base temporal y no tocan los datos del dispositivo.

## Verificación manual en emulador

Se instaló y abrió el APK release en el AVD Pixel 7. La primera apertura inicializa la base local y muestra el acceso; después se ingresó con el perfil comprador de demostración. El catálogo cargó las fotografías remotas y el mapa de OpenStreetMap mostró los diez anuncios de ejemplo en Lima. Se comprobó la vista alternativa para fotografías remotas en carga o sin conexión mediante prueba widget.

La revisión en emulador no sustituye una prueba con teléfono físico. Cámara, galería, permisos de ubicación, tiles de OpenStreetMap, búsqueda real de Nominatim y fotografías remotas dependen del dispositivo y/o de conectividad; se deben revisar en clase si están disponibles.
