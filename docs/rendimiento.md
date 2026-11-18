# Rendimiento (PLAN 1.15 y 1.7)

## Línea base en el PC de desarrollo

Medido con `app/test/perf/perf_baseline_test.dart` (se corre con `flutter test test/perf`). Sirve para detectar empeoramientos y dar el orden de magnitud.

| Qué | Resultado (PC, 2026-11-17) | Meta |
|---|---|---|
| PDF de un grupo de 40: examen en versiones A–D (20 preguntas), 40 hojas de respuestas y clave | 0,45 s · 127 KB | Sin bloquear la pantalla |
| Leer una hoja fotografiada (sintética, mediana de 10) | 96 ms (máx. 107 ms) | < 1 s por hoja en gama media |

Un teléfono de gama media suele ser de 5 a 10 veces más lento que el PC en este tipo de cálculo; con esa cuenta, la lectura queda alrededor de 0,5–1 s por hoja.

## Listas largas

Las listas (exámenes, grupos, banco, estudiantes) usan `ListView`, que solo monta los elementos visibles: con cientos de elementos no se construyen todos a la vez.

Medir en un teléfono quedó descartado (decisión de Erick, 2026-11-17): queda esta línea base.
