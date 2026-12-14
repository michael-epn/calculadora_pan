# Calculadora de Pan

Base móvil Flutter offline-first para cálculos de panadería, recetas y perfil.

## Arquitectura

```text
lib/
  core/
    data/          DTO de exportación versionado
    database/      Drift, SQLite y estado de sincronización
    router/        GoRouter y navegación principal
    theme/         Temas accesibles y preferencia persistente
  features/
    account/       Perfil local
    calculator/    Cálculo local e historial limitado
    library/       Colecciones y recetas locales
```

La aplicación inicia SQLite en el directorio de documentos del dispositivo. Los
cálculos se conservan localmente y el historial elimina automáticamente los
registros anteriores al más reciente número 15. Las tablas de perfil,
colecciones y recetas incluyen UUID, `userId` nullable, estado de sincronización
y marcas de tiempo. No se requiere conexión para crear o leer estos datos.

Los modelos soportan JSON y `AppExportDto` genera/lee el sobre
`schema_version: 1`. Un número de esquema desconocido se rechaza explícitamente.

## Motor de cálculo

`CalculatorEngine` es Dart puro y no depende de la interfaz. En creación, los
gramos de harina principal forman la base panadera del 100%; la proporción 70/30
o 60/40 determina el peso de harina secundaria respecto a la mezcla. En recetas
existentes, las filas conservan su unidad, se convierten a gramos y las harinas
marcadas componen la base para los porcentajes. Para volúmenes de ingredientes
sin categoría de densidad conocida se debe aportar su densidad en g/ml.

## Configuración

1. Instala las dependencias con `flutter pub get`.
2. Copia `.env.example` a `.env` para preparar futuras integraciones externas.
   No se deben incluir credenciales reales en el repositorio.
3. Ejecuta `dart run build_runner build` para regenerar el código de Drift
   después de cambiar las tablas.
4. Ejecuta `flutter run`.

El modo Claro/Oscuro/Sistema se guarda con SharedPreferences. La pantalla se
mantiene activa en Calculadora y en la lectura de recetas y se libera al salir.
El diseño mantiene los controles táctiles principales con un mínimo de 48 dp y
las pantallas de contenido se pueden desplazar en dispositivos estrechos.

## Librería y limpieza de imágenes

Las recetas sin colección usan `collectionId: null` y aparecen en “Todas las
recetas”. Al borrar una colección se puede conservar sus recetas en esa vista o
marcarlas para eliminación. Los cambios de colección, receta y porcionado se
guardan localmente en SQLite; el porcionado se persiste separado de la fórmula
original.

Al sustituir o borrar una foto alojada en Cloudinary, su `photoPublicId` queda
en la tabla local `PendingCloudinaryDeletions`. El procesador reintenta cuando
detecta conectividad y llama a la Cloud Function callable
`deleteCloudinaryImages` con `{ "publicIds": ["..."] }`. La función debe validar
la solicitud y guardar el API Secret exclusivamente en el servidor; la app no
contiene dicho secreto.
