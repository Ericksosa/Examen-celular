# CLAUDE.md — Examen en Celular

App gratuita (con anuncios + premium) para que maestros creen exámenes, los corrijan con la cámara si son impresos, o los tomen en vivo en el aula con anti-trampa, incluso **sin internet**.

## Antes de empezar cualquier tarea

1. Lee `VISION.md`. Es la fuente de verdad del producto. Sigue `PLAN.md` en orden: es el plan de ejecución tarea por tarea.
2. Revisa la sección **3. Decisiones tomadas**: no las cambies sin preguntarme.
3. Revisa la **fase actual** (abajo) y trabaja solo en tareas de esa fase.
4. Para cambios grandes (nueva arquitectura, nueva dependencia, cambio de modelo de datos), propón un plan corto y espera mi visto bueno.

## Fase actual

**Fase 1: primera versión** (ver `VISION.md` §11). Objetivo: crear exámenes, imprimirlos con hoja de respuestas y corregirlos con la cámara, sin internet.

Cuando termines una tarea de la hoja de ruta, marca su casilla en `VISION.md`.

## Estructura del repositorio

```
examen-en-celular/
├── CLAUDE.md          ← este archivo
├── VISION.md          ← visión, decisiones, alcance, arquitectura, hoja de ruta
├── docs/              ← factibilidad, especificaciones y notas técnicas
├── app/               ← app Flutter (Android, iOS, Windows, macOS + web del estudiante)
└── backend/           ← API Laravel + MySQL + Reverb
```

`app/` y `backend/` todavía están vacías. Créalas así cuando te lo pida:

```bash
# App Flutter
flutter create --org com.examenencelular --project-name examen_app --platforms android,ios,windows,macos,web app

# Backend Laravel
composer create-project laravel/laravel backend
```

## Stack

| Parte | Tecnología |
|---|---|
| Clientes | Flutter (Dart) — una sola base de código |
| BD local (offline-first) | SQLite con Drift |
| Servidor local del maestro (Modo Aula) | `shelf` + `shelf_web_socket` |
| Escáner de hojas | `camera` + `opencv_dart` (en el dispositivo) |
| QR | `mobile_scanner` (leer), generación propia (crear) |
| PDF | `pdf` + `printing` |
| Anuncios | `google_mobile_ads` (solo en modo maestro) |
| Suscripciones | `in_app_purchase` o RevenueCat (por decidir) |
| Backend | Laravel (PHP 8.3+), MySQL, Sanctum, Reverb |

Las librerías son candidatas: verifica que estén mantenidas y que soporten las plataformas que necesitamos antes de agregarlas.

**Propuesto, por confirmar conmigo:** Riverpod para el estado, `go_router` para la navegación, archivos ARB para los textos.

## Entorno de desarrollo

- Desarrollo en **Windows**. Targets locales: Android, Windows y web.
- iOS y macOS se compilan en la nube (p. ej. Codemagic). No asumas que hay una Mac.

## Reglas del producto (obligatorias)

1. **Offline-first:** crear, imprimir, corregir con cámara y el Modo Aula deben funcionar sin internet. El backend solo sincroniza.
2. **Sin anuncios ni rastreo en el modo estudiante.** Los anuncios solo aparecen del lado del maestro. Nada de identificadores publicitarios en el lado del estudiante.
3. **Sin cámara web ni micrófono** para vigilar estudiantes.
4. **Anti-trampa:** solo se promete en el Modo Aula. El Modo Tarea/Práctica debe decir claramente que no es para evaluaciones importantes.
5. **La versión web del estudiante** se sirve desde el dispositivo del maestro y debe funcionar 100% offline: nada de CDN (CanvasKit, fuentes y assets empaquetados localmente).
6. **El currículo es un dato, no código.** Nada de MINERD (ni de ningún país) hardcodeado: todo va en módulos de currículo cargados como datos (`curriculum_module` / `curriculum_node`).
7. **i18n desde el día 1:** ningún texto visible al usuario escrito directo en el código. Español primero; inglés y portugués después.
8. **Datos mínimos de estudiantes:** nombre o número de lista. Los estudiantes no tienen cuenta.
9. La app es **independiente**: no integrar con WisEdu ni con ningún sistema escolar. Solo exportar (Excel/PDF).

## Convenciones de código

- **Idiomas:** código, nombres de variables, commits y comentarios en **inglés**; documentación (`docs/`, `VISION.md`) y textos de la UI en **español**.
- **Flutter:** estructura por funcionalidad:
  ```
  lib/
  ├── core/            (tema, router, i18n, utilidades, BD)
  ├── features/
  │   └── <feature>/
  │       ├── data/        (repositorios, fuentes de datos)
  │       ├── domain/      (modelos, lógica de negocio)
  │       └── presentation/(pantallas, widgets, estado)
  └── main.dart
  ```
  Funcionalidades previstas: `auth`, `groups`, `exams`, `question_bank`, `curriculum`, `print`, `scanner`, `grading`, `reports`, `live_session` (fase 2), `ads`, `subscription`.
- **Laravel:** API versionada en `/api/v1`, controladores delgados, lógica en servicios/acciones, Form Requests para validar, tests con Pest.
- **Commits:** Conventional Commits (`feat:`, `fix:`, `docs:`, `refactor:`, `test:`, `chore:`).
- **Lint:** `flutter analyze` sin advertencias; Laravel Pint para PHP.

## Pruebas

- Toda la lógica de corrección (comparar respuestas, calcular notas, barajar versiones) lleva tests unitarios.
- El escáner necesita un **set de prueba con hojas reales** (arrugadas, mala luz, fotocopias, en ángulo) en `app/test/fixtures/sheets/`. Meta: ≥ 99% de burbujas bien leídas.
- Antes de dar una tarea por terminada: `flutter analyze` y `flutter test` en `app/`, `php artisan test` en `backend/`.

## Comandos útiles

```bash
# app/
flutter pub get
flutter run -d windows        # o -d chrome, o un Android conectado
flutter analyze
flutter test
dart run build_runner build --delete-conflicting-outputs   # Drift y generadores

# backend/
composer install
php artisan migrate
php artisan serve
php artisan reverb:start
php artisan test
```

## Dónde está el resto

- `VISION.md` — producto completo: decisiones, alcance, anti-trampa, Modo Aula sin internet, arquitectura, modelo de datos, negocio, hoja de ruta, riesgos.
- `docs/factibilidad.md` — métodos de ingreso y proyección de inversión/ROI.

## Diseño de las pantallas (obligatorio)

**Las capturas de `mocks/` son la verdad visual.** Cada pantalla de la app debe quedar **tal cual** se ve en su imagen: misma estructura, orden de elementos, tamaños, espaciados, radios, colores, iconos, tipografía, textos y estados (chips, barras de progreso, banner de anuncio, barra de navegación, etc.).

Antes de crear o modificar una pantalla:

1. Abre su captura en `mocks/` (tabla abajo) y míralo con la herramienta de lectura de imágenes.
2. Abre su HTML en `docs/design/pantallas/` para sacar los valores exactos (px, colores, pesos).
3. Implementa con los tokens y componentes de `DESIGN.md` (`lib/core/widgets/design/`). Si la captura muestra algo que `DESIGN.md` no cubre, **amplía `DESIGN.md` y los componentes** para que coincidan con la captura; no inventes un estilo distinto.
4. Al terminar, ejecuta la app (`flutter run -d windows` o `-d chrome` a ancho de móvil), toma captura y compárala lado a lado con el mock. Corrige toda diferencia visible antes de dar la tarea por terminada.

Reglas:

- Si `DESIGN.md`, el HTML de referencia y la captura no coinciden, **manda la captura** y se actualiza `DESIGN.md` para reflejarla.
- No reproducir el marco del teléfono ni la barra de estado del sistema si aparecen en la captura.
- Los datos de ejemplo de los mocks ("Ana", "Fracciones — unidad 3", "5A"…) son ilustrativos: en la app salen de la BD. Los textos fijos de la UI van a los ARB (regla de i18n), con la redacción exacta del mock.
- El banner de anuncio solo aparece en el lado del maestro y en plan gratis (regla 2).
- No agregar elementos, secciones ni botones que no estén en la captura sin preguntarme.

| Captura en `mocks/` | Referencia HTML | Pantalla |
|---|---|---|
| Fundamentos del diseño.png | Main | Colores, tipografía, componentes |
| Inicio (móvil).png | Inicio | Inicio en móvil |
| Inicio (PC) · navegación lateral.png | InicioPC | Inicio en PC con navegación lateral |
| Grupos.png | Grupos | Lista de grupos |
| Detalle de grupo y estudiantes.png | GrupoDetalle | Detalle de grupo |
| Importar estudiantes · vista previa.png | Importar | Importar estudiantes |
| Lista de exámenes.png | Examenes | Lista de exámenes |
| 1 · Detalles del examen.png | ExamenDetalle | Editor paso 1: detalles |
| 2 · Preguntas.png | Editor | Editor paso 2: preguntas |
| 3 · Versiones A B C D.png | Versiones | Editor paso 3: versiones |
| Impresión.png | Impresion | Impresión |
| Escaneo continuo.png | Escaner | Escáner |
| Revisión de marcas dudosas.png | Revision | Revisión de marcas dudosas |
| Resultados del examen.png | Reporte | Resultados del examen |
| Banco de preguntas.png | Banco | Banco de preguntas |
| Calificaciones e informes.png | Informes | Calificaciones e informes |
| Onboarding.png | Onboarding | Onboarding |
| Configuración.png | Ajustes | Configuración |
| Cuenta opcional.png | Cuenta | Cuenta opcional |
| Planes.png | Planes | Planes |
| Modo Aula · Panel del maestro (PC).png | Panel | Modo Aula: panel (fase 2) |
| Estudiante · Unirse.png | Unirse | Estudiante: unirse (fase 2) |
| Estudiante · Pregunta.png | Pregunta | Estudiante: pregunta (fase 2) |