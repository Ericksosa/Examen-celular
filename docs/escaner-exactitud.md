# Exactitud del escáner

> Tarea 1.0 de `PLAN.md`. Meta (VISION §7): **≥ 99 % de burbujas bien leídas** con hojas reales y **ninguna doble marca leída como respuesta válida**.

**Estado (2026-11-16): bloqueada.** Las hojas sintéticas pasan la meta. Faltan las fotos reales para cerrarla (ver §3).

## Cómo se mide

```bash
cd app
flutter test test/features/scanner/domain/sheet_reader_accuracy_test.dart
# reporte completo, hoja por hoja: app/build/scanner_accuracy_report.md
```

- **Burbujas bien leídas:** marcadas leídas como marcadas y vacías como vacías. Una burbuja borrada a medias cuenta como bien leída si no se lee como marcada.
- **Dudosas:** preguntas que el escáner manda a revisión del maestro (doble marca, marca débil o borrada).
- **Errores silenciosos:** preguntas leídas mal **sin** marcarse como dudosas. Es la métrica crítica y debe ser 0.

## 1. Resultados con hojas sintéticas (40 hojas, semilla fija)

| Métrica | Valor |
|---|---|
| Hoja detectada | 100 % (40/40) |
| **Burbujas bien leídas** | **100 %** (3200/3200) |
| **Errores silenciosos** | **0** |
| Preguntas dudosas (a revisión) | 11 % (88) |
| QR leído y correcto | 92,5 % (37/40) |
| Tiempo de lectura (mediana / máx., PC) | 112 ms / 230 ms |

**Hojas con fallas:** en 3 hojas no se leyó el QR: `syn_01`, `syn_14` y `syn_29`, las tres muy arrugadas. Las burbujas sí se leyeron bien. En esos casos la pantalla de revisión le pide al maestro elegir el estudiante. Sin contar las hojas muy arrugadas, el QR se lee en ≥ 95 % de las hojas, que es lo que exige el test.

## 2. Casos obligatorios

| Caso | ¿Lo simulan las sintéticas? | Resultado |
|---|---|---|
| Lápiz | sí (`pencil`, `lightPencil`) | sin errores |
| Bolígrafo | sí (`pen`) | sin errores |
| Burbuja rellenada a medias | sí (rellenos parciales descuidados) | sin errores; las débiles quedan como dudosas |
| Borrada | sí (borradas a medias) | no se leen como marcadas |
| Doble marca | sí | siempre queda **dudosa** (`multiple`), nunca como respuesta válida (test `double mark` en `bubble_classifier_test.dart`) |
| Arrugada | sí (`crumpled`, `crumpled_heavy`) | burbujas bien; el QR puede fallar en las muy arrugadas |
| Fotocopia | sí (`photocopy`) | sin errores |
| Poca tinta | sí (`lightPencil`, `dim`) | sin errores |
| Sombra | sí (`shadow`) | sin errores |
| Ángulo | sí (`angled`, `180`) | sin errores |

Las sintéticas son una simulación. **No sustituyen la prueba con fotos reales.**

## 3. Fotos reales: pendiente

`app/test/fixtures/sheets/real/` todavía no tiene fotos. El test exige el 99 % a partir de **30 fotos reales**, cada una con su `.json` de respuestas esperadas.

Cómo prepararlas: `app/test/fixtures/sheets/README.md`, sección "Cómo agregar fotos reales". Hay que cubrir todos los casos de la tabla del §2.

Cuando estén las fotos:
1. Correr el test y actualizar este reporte con los resultados reales.
2. Si quedan bajo el 99 %, ajustar umbrales o algoritmo y repetir.
3. Marcar la tarea 1.0. La tarea 1.7 no empieza hasta pasar este punto.
