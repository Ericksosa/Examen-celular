# Lo que depende de Erick

Lista única de las decisiones, materiales y cuentas que el desarrollo necesita de ti. La mantiene Claude Code. Cuando resuelvas algo, avísale y se marca aquí y en `PLAN.md`.

Última actualización: 2026-11-17.

## Para cerrar la Fase 1 (piloto)

| # | Qué | Para qué | Tarea | Notas |
|---|---|---|---|---|
| 1 | **≈ 30 fotos reales** de hojas llenadas a mano, cada una con un `.json` de sus respuestas reales | Confirmar que el escáner llega al 99 % con hojas de verdad | 1.0 | Ver `app/test/fixtures/sheets/README.md`. Mezclar lápiz y bolígrafo, borrones, dobles marcas, arrugadas, fotocopias, sombra y ángulo. Incluir hojas de 50 preguntas y A4. **Es lo más importante.** |
| 2 | Validar el currículo de RD (`app/assets/curriculum/do.json`) | Etiquetar preguntas con datos correctos | 1.2 | Con documentos del MINERD y 2–3 maestros: niveles, ciclos, grados, áreas; Nivel Inicial; modalidades de Secundario; competencias e indicadores (lista en el campo `_todo` del archivo). |
| 3 | Crear las suscripciones `examen_premium_mensual` y `examen_premium_anual` en Play Console y App Store Connect, con sus precios | Vender Premium | 1.14 | Los ids tienen que ser exactamente esos. |
| 4 | Confirmar los límites del plan gratis | Paywall | 1.14 | Hoy: 3 exámenes activos y 40 estudiantes por examen. |
| 5 | Subir la app a una pista de **pruebas internas** de Play Console y agregarte como probador | Probar compras reales | 1.14 | Las compras no funcionan en la versión instalada por cable. |
| 6 | Cuenta de **AdMob** e ids de los bloques de anuncios | Anuncios del plan gratis | 1.13 | Banner en el panel del maestro y anuncio al terminar un escaneo o una exportación. |
| 7 | **Hosting del backend** y confirmar que la cuenta es opcional | Respaldo en la nube, sincronización, validar compras en el servidor | 1.11 / 1.12 | Recomendado: la app funciona completa sin cuenta. |
| 8 | Credenciales de **Google** y **Apple** Sign-In | Iniciar sesión | 1.11 | |
| 9 | Herramienta de **reporte de errores**: Sentry, Crashlytics o ninguna | Ver fallos en los teléfonos de los maestros | 1.15 | Nunca se activa en el modo estudiante. |
| 10 | Revisar el **borrador de política de privacidad y términos** (`docs/legal/`) | Publicar en las tiendas | 1.15 | Lo escribe Claude Code; necesita tu revisión (y la de un abogado si es posible). |
| 11 | **Nombre final, ícono, dominio** e identificador de la app (hoy `com.examenencelular`) | Lanzamiento | 1.16 | |
| 12 | Cuentas de **Google Play Console** y **Apple Developer** | Publicar | 1.16 | |
| 13 | Conseguir **20 maestros piloto** | Validar la Fase 1 | Fase 1 | |

## Para la Fase 2 (Modo Aula)

| # | Qué | Tarea | Notas |
|---|---|---|---|
| 14 | ~~Aprobar el protocolo `docs/protocolo-modo-aula.md`~~ | 2.0 | **Aprobado el 2026-11-17.** |
| 15 | Solicitud a Apple para el modo examen (Automatic Assessment Configuration) | 2.7 | Cuando tengas la cuenta de Apple Developer. Datos para la solicitud en `docs/bloqueo-nativo.md`. Android y Windows ya tienen bloqueo. |
| 16 | Prueba en un aula real con hasta 40 estudiantes, sin internet | 2.11 | Guía en `docs/prueba-aula.md`. |
| 17 | ~~Decidir si se agrega un paquete para descubrir la sesión en la red (mDNS)~~ | 2.3 | **Decidido el 2026-11-17: más adelante.** Hoy se entra con el QR o escribiendo la dirección. |

## Fase 3 (más adelante)

| # | Qué | Tarea |
|---|---|---|
| 18 | Proveedor de IA y presupuesto por corrección | 3.2 |
| 19 | Primer país después de RD | 3.7 |

## Decisiones técnicas pendientes

| # | Qué | Tarea | Notas |
|---|---|---|---|
| 21 | Agregar `camera_windows` (plugin oficial de Flutter) | 1.7 / 2.1 | Sin él, en Windows la cámara no funciona ni para escanear hojas ni para unirse como estudiante. Para probarlo hace falta una cámara web. |
| 22 | Permiso para medir rendimiento en un teléfono | 1.15 / 1.7 | Instala una versión de prueba encima de la app (puede borrar sus datos). Mejor en un Android de gama media. Pasos en `docs/rendimiento.md`. |

## Decisiones de diseño pendientes

| # | Pregunta | Dónde |
|---|---|---|
| 20 | ¿Mostrar la foto de la hoja en la pantalla de Revisión? El mock no la tiene; hoy se ve en Resultados → estudiante. | 1.7 |
