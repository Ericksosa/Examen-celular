# Piloto con 20 maestros (Fase 1)

Guía para que Erick haga el piloto de la Fase 1 en RD: a quién invitar, qué deben hacer, qué medir y cómo recoger la opinión. La app **no tiene analíticas** (decisión de privacidad), así que todo se mide con la propia app (Informes, exportar) y con lo que reportan los maestros.

## Antes de empezar

- [ ] La app está en la **pista de pruebas internas** de Play Console (y TestFlight si hay maestros con iPhone). Las compras solo funcionan instaladas desde ahí.
- [ ] Escáner validado con fotos reales (tarea 1.0) o, si todavía no, avisar a los maestros que revisen cada hoja corregida.
- [ ] Un grupo de WhatsApp del piloto para dudas y reportes.
- [ ] Este documento y una hoja de cálculo para anotar resultados (plantilla abajo).

## A quién invitar

- 20 maestros de RD, de **primaria y secundaria**, públicos y privados.
- Al menos 5 con teléfono Android de gama baja o media (el caso más común).
- Al menos 3 que den clase en aulas con mala señal o sin internet.
- Mezcla de materias: matemática, lengua, ciencias, sociales.

## Qué debe hacer cada maestro (en 4 semanas)

1. **Semana 1 — Preparar:** instalar, onboarding, crear 1 grupo (escribiendo o importando desde Excel) y 10 preguntas en el banco.
2. **Semana 2 — Primer examen impreso:** crear un examen con versiones A/B, imprimirlo con las hojas de respuestas, aplicarlo, escanear las hojas y revisar las dudosas.
3. **Semana 3 — Resultados:** ver los resultados y el análisis por pregunta, exportar a Excel o PDF, corregir alguna nota (anular una pregunta o cambiar la clave).
4. **Semana 4 — Segundo examen** (para ver si vuelven a usarla sin ayuda). Opcional: probar el Modo Aula con pocos estudiantes (guía en `docs/prueba-aula.md`).

## Qué medir

| Métrica | Cómo se obtiene | Meta del piloto |
|---|---|---|
| Maestros que completan el primer examen escaneado | Lo reportan en el grupo | ≥ 15 de 20 |
| Maestros que hacen un segundo examen sin ayuda | Lo reportan en la semana 4 | ≥ 12 de 20 |
| Exactitud del escáner | Por examen: burbujas que el maestro tuvo que corregir ÷ total de burbujas | ≥ 99 % |
| Hojas que la app no pudo leer | Lo anota el maestro (y foto de la hoja si puede) | < 2 % |
| Tiempo de corrección de un grupo de 30–40 | El maestro lo cronometra | < 10 min |
| Tiempo para crear un examen de 20 preguntas | El maestro lo cronometra | < 20 min |
| Problemas de impresión (no cabe, se corta, sale mal) | Reportes | 0 bloqueantes |
| Intención de pagar Premium | Encuesta final | Referencia para la meta de 3 % |
| ¿Lo recomendaría a otro maestro? (0–10) | Encuesta final | Promedio ≥ 8 |

## Cómo recoger la opinión

- **Reportes en el momento:** en el grupo de WhatsApp, con captura de pantalla y, si es del escáner, foto de la hoja.
- **Llamada corta (10 min) al final de la semana 2**, con estas preguntas:
  - ¿Qué fue lo más difícil la primera vez?
  - ¿Hubo algún momento en que no supiste qué hacer?
  - ¿Confías en las notas que da la app? ¿Revisaste alguna a mano?
- **Encuesta final (semana 4):**
  - ¿Lo seguirás usando? ¿Para qué tipo de exámenes?
  - ¿Qué falta para que lo uses siempre?
  - ¿Pagarías Premium (sin anuncios, exámenes ilimitados)? ¿Cuánto y cómo pagarías?
  - ¿Usarías el examen en vivo en el aula? ¿Tus estudiantes tienen celular?
  - Recomendación de 0 a 10.

## Plantilla de registro

| Maestro | Nivel / materia | Teléfono | Sem. 1 | Sem. 2 (examen escaneado) | Burbujas corregidas / total | Hojas no leídas | Tiempo de corrección | Sem. 4 (2.º examen) | Problemas reportados | Recomendación |
|---|---|---|---|---|---|---|---|---|---|---|
| | | | | | | | | | | |

## Al terminar

- Resumir resultados contra las metas y pasar a Claude Code los problemas reportados (con capturas y fotos) para priorizarlos.
- Las fotos de hojas que fallaron se agregan a `app/test/fixtures/sheets/real/` con su `.json` de respuestas, para que el escáner aprenda de ellas.
- Revisión de cierre de la Fase 1 en `PLAN.md`.
