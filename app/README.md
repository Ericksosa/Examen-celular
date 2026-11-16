# app/

App Flutter de Examen en Celular (Android, iOS, Windows, macOS y web del estudiante).
Ver `../CLAUDE.md` para las convenciones y `../VISION.md` para el producto.

## Primeros pasos

```bash
flutter pub get
dart run build_runner build   # Drift + Riverpod
flutter run -d windows        # o -d chrome, o un Android conectado
```

## Estructura

- `lib/core/`: tema, router (`go_router`), i18n (ARB en `lib/core/l10n/arb/`), BD local (Drift).
- `lib/features/<feature>/{data,domain,presentation}`: una carpeta por funcionalidad.

## Versiones fijadas

Los generadores (`build_runner`, `drift_dev`, `riverpod_generator`) y los paquetes
cuyo código generan (`drift`, `riverpod_annotation`) están fijados a versiones exactas
en `pubspec.yaml`. Actualízalos juntos y vuelve a correr `build_runner`.

## Web sin internet

`web/sqlite3.wasm` (sqlite3 3.5.2) y `web/drift_worker.js` (drift 2.35.4) vienen de los
releases oficiales y se sirven desde la propia app, sin CDN. Si cambias la versión de
`drift` o `sqlite3`, descarga los archivos de la versión correspondiente:

- https://github.com/simolus3/sqlite3.dart/releases (archivo `sqlite3.wasm`)
- https://github.com/simolus3/drift/releases (archivo `drift_worker.js`)
