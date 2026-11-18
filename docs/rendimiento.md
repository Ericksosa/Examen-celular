# Rendimiento (PLAN 1.15 y 1.7)

## Línea base en el PC de desarrollo

Medido con `app/test/perf/perf_baseline_test.dart` (se corre con `flutter test test/perf`). Sirve para detectar empeoramientos y dar el orden de magnitud; **no reemplaza** la medición en un Android de gama media.

| Qué | Resultado (PC, 2026-11-17) | Meta |
|---|---|---|
| PDF de un grupo de 40: examen en versiones A–D (20 preguntas), 40 hojas de respuestas y clave | 0,45 s · 127 KB | Sin bloquear la pantalla |
| Leer una hoja fotografiada (sintética, mediana de 10) | 96 ms (máx. 107 ms) | < 1 s por hoja en gama media |

Un teléfono de gama media suele ser de 5 a 10 veces más lento que el PC en este tipo de cálculo; con esa cuenta, la lectura queda alrededor de 0,5–1 s por hoja. Hay que confirmarlo en un teléfono real.

## Listas largas

Las listas (exámenes, grupos, banco, estudiantes) usan `ListView`, que solo monta los elementos visibles: con cientos de elementos no se construyen todos a la vez.

## Pendiente: medir en el teléfono

Medir en el teléfono implica instalar una versión de prueba encima de la app (puede borrar sus datos), así que se hace con permiso de Erick y, mejor, en un Android de gama media (el S22 es de gama alta):

1. Lectura de hojas: escanear 20 hojas reales y anotar el tiempo que muestra la app por hoja.
2. PDF de 40 hojas: imprimir un examen de un grupo de 40 y medir hasta que aparece la vista previa.
3. Listas: crear 200 preguntas y 50 exámenes y desplazarse rápido sin tirones.
