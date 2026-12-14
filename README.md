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
    account/       Firebase Auth, perfil local y sincronización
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

La selección de miga (ligera, media o densa) es descriptiva y no modifica las
cantidades. Las conversiones volumétricas siguen usando 125 g/taza para harina,
240 g/taza para líquidos y 200 g/taza para azúcar.

## Configuración

1. Instala las dependencias con `flutter pub get`.
2. Copia `.env.example` a `.env` y completa solo las tres variables públicas.
   Ejecuta Flutter pasando dichas variables de forma filtrada con
   `dart run tool/flutter_with_env.dart run` (o `build apk`). El script ignora
   todas las claves distintas de Cloudinary cloud name, unsigned upload preset
   y Google Web Client ID. No agregues API keys ni API secrets a la app.
3. Configura Firebase Auth (Email/Password y Google), Firestore y los archivos
   de configuración de Firebase para las plataformas destino. Activa la API
   de Google Drive y configura la pantalla de consentimiento para el scope
   `drive.file`; iOS necesita el URL scheme reverso del iOS OAuth Client ID.
4. Ejecuta `dart run build_runner build` para regenerar el código de Drift
   después de cambiar las tablas.
5. Ejecuta `flutter run` si no necesitas las variables externas, o usa el
   script del paso 2 para probar autenticación Google y cargas a Cloudinary.

El modo Claro/Oscuro/Sistema se guarda con SharedPreferences. La pantalla se
mantiene activa en Calculadora y en la lectura de recetas y se libera al salir.
El diseño mantiene los controles táctiles principales con un mínimo de 48 dp y
las pantallas de contenido se pueden desplazar en dispositivos estrechos.

## Cuenta y sincronización offline-first

En el primer inicio se puede iniciar sesión, crear una cuenta o continuar como
invitado. Invitados pueden usar la calculadora y la librería localmente. Al
autenticarse, si existen recetas/colecciones locales sin propietario, se ofrece
vincularlas a la cuenta. Auth Email/Password incluye recuperación de contraseña;
Google solicita `email`, `profile` y `drive.file`.

El sincronizador se activa con una sesión Firebase y conectividad. Usa
`users/{uid}`, `users/{uid}/collections` y `users/{uid}/recipes`; compara
`updatedAt`, conserva las fotos locales y actualiza `syncStatus`. Las fotos se
suben mediante unsigned upload preset. El `.env` nunca se empaqueta: el script
de Flutter solo pasa las tres claves públicas permitidas. Las reglas de
Firestore limitan cada usuario a su propio UID y validan los campos requeridos;
se pueden desplegar con `firebase deploy --only firestore:rules`.

Al cerrar sesión se puede limpiar el contenido de SQLite del dispositivo o
conservarlo como invitado. La cola de eliminaciones Cloudinary se conserva para
reintentar el borrado cuando haya una cuenta autenticada.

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

## Seguridad backend y eliminación de cuenta

Las Cloud Functions TypeScript están en `functions/`. Las imágenes se cargan
bajo `panaderia_app/{uid}/...`; la callable `deleteCloudinaryImages` solo acepta
IDs de esa carpeta para el UID autenticado. `onUserDeletedCascade` requiere una
autenticación reciente, elimina la carpeta Cloudinary y ejecuta el borrado
recursivo de `users/{uid}` en Firestore. La app la invoca tras reautenticar al
usuario y antes de eliminar su cuenta de Firebase Authentication.

Instala y configura las credenciales del servidor sin copiarlas al proyecto
Flutter:

```powershell
cd functions
npm install
npm run build
cd ..
firebase functions:secrets:set CLOUDINARY_CLOUD_NAME
firebase functions:secrets:set CLOUDINARY_API_KEY
firebase functions:secrets:set CLOUDINARY_API_SECRET
firebase deploy --only firestore:rules,functions
```

La sección “Privacidad y permisos” de Cuenta explica el uso del número de
celular y la ubicación GPS y enlaza con el aviso de privacidad integrado.
