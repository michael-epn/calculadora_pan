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
