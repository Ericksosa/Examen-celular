# Hojas de prueba del escáner

El test `test/features/scanner/domain/sheet_reader_accuracy_test.dart` lee estas imágenes y escribe el reporte en `app/build/scanner_accuracy_report.md`.

```bash
cd app
flutter test test/features/scanner/domain/sheet_reader_accuracy_test.dart
# Para guardar también las fotos sintéticas y las hojas enderezadas en build/synthetic_sheets/:
DUMP_SHEETS=1 flutter test test/features/scanner/domain/sheet_reader_accuracy_test.dart
```

## Carpetas

| Carpeta | Contenido |
|---|---|
| `templates/` | La hoja de respuestas vacía, rasterizada desde el PDF real. Es la base de las hojas sintéticas. |
| `real/` | Fotos de hojas impresas y llenadas a mano, cada una con su `.json` de respuestas esperadas. |

Las **hojas sintéticas** no se guardan en el repositorio: el test las genera en memoria al correr (semilla fija, siempre las mismas). Simulan lápiz, bolígrafo, marcas dobles, borradas a medias, rayas fuera de las burbujas, arrugas, sombras, fotocopias, ángulo, la hoja al revés, desenfoque y compresión JPEG.

### Regenerar la plantilla

Si cambia el diseño de la hoja (`AnswerSheetLayout`), hay que regenerar `templates/layout1_demo_B_17.png`:

1. Generar el PDF de ejemplo (examen `demo`, versión B, estudiante 17) con `AnswerSheetPdfBuilder`.
2. Rasterizarlo a 200 ppp en escala de grises, por ejemplo con `pdftoppm -r 200 -gray -png -singlefile hoja.pdf layout1_demo_B_17`.

## Cómo agregar fotos reales

La meta (VISION §7) es **≥ 99 % de burbujas bien leídas** con hojas reales. El test la exige a partir de 30 fotos reales. Con menos, solo las reporta.

1. Abre la app → **Hoja de respuestas (prueba)** e imprime las 4 hojas en papel carta, al 100 % (sin "ajustar a la página").
2. Llena cada hoja como lo haría un estudiante. Varía las condiciones:
   - lápiz, bolígrafo azul y negro, marcas tenues;
   - preguntas en blanco, marcas dobles, una respuesta **borrada a medias** y cambiada por otra;
   - rayas o vistos fuera de las burbujas;
   - hojas arrugadas y vueltas a alisar, fotocopias de la hoja vacía, mala luz, sombra del celular, en ángulo, al revés.
3. Toma la foto con el celular (que se vean las 4 esquinas) y guárdala en `real/` como `.jpg`.
4. Crea al lado un `.json` con el mismo nombre:

```json
{
  "qr": { "examId": "demo", "version": "A", "studentId": "1" },
  "answers": ["A", "", "BD", "C", "A", "B", "C", "D", "A", "B",
              "C", "D", "A", "B", "C", "D", "A", "B", "C", "D"],
  "erased":  ["", "", "", "A", "", "", "", "", "", "",
              "", "", "", "", "", "", "", "", "", ""],
  "notes": "lápiz, luz de ventana, arrugada"
}
```

- `qr`: lo que dice el QR de esa hoja (está impreso en la línea bajo el título). Pon `null` si el QR quedó tapado o roto a propósito.
- `answers`: 20 entradas, una por pregunta: las letras **rellenadas** (`""` en blanco, `"BD"` si hay dos marcas).
- `erased`: opcional, las letras **borradas a medias**. Una borrada cuenta como bien leída si el escáner no la toma como marcada.

## Qué mide el reporte

- **Burbujas bien leídas**: marcadas leídas como marcadas y vacías como vacías.
- **Preguntas dudosas**: las que el escáner manda a revisión (doble marca, marca débil o borrada).
- **Errores silenciosos**: preguntas leídas mal **sin** marcarse como dudosas. Es la métrica crítica: una dudosa la revisa el maestro, un error silencioso pasa sin que nadie lo vea. Debe ser 0.
