# Factibilidad — Examen en Celular

> Resumen del análisis de factibilidad (noviembre 2026). Todas las cifras son **estimados propios** en US$, basados en los supuestos de abajo; no son datos de usuarios reales.

## Factibilidad técnica

| Parte | Dificultad | Comentario |
|---|---|---|
| Crear exámenes + PDF | Baja | CRUD normal |
| Corrector de selección múltiple | Media | Problema resuelto con OpenCV; lo difícil es pulirlo con hojas arrugadas y mala luz |
| Modo en vivo | Media | Servidor local del maestro + WebSockets |
| Anti-trampa del Modo Aula | Media | APIs nativas de iOS/Android/Windows + servidor local |
| Respuestas escritas a mano | Alta y cara | Solo con IA de visión, cobrando por uso |

## Métodos de ingreso

| Fuente | Cómo cobra | Precio sugerido (US$) | Desde |
|---|---|---|---|
| Premium individual | Sin anuncios, IA, análisis avanzados, exámenes ilimitados | 2.99/mes o 24.99/año | Fase 1 |
| Anuncios (solo maestro) | Banner en el panel; pantalla completa al terminar de corregir o exportar | Según eCPM | Fase 1 |
| Anuncio con recompensa | Ver un video para usar una función premium una vez | — | Fase 1 |
| Créditos de IA | Paquetes para corregir respuestas abiertas o generar exámenes | 1.99 por paquete | Fase 3 |
| Planes de grupo | Varios maestros de un centro compran premium con descuento | ~2.00/maestro/mes, mínimo 5 | Fase 3 |
| Marketplace de bancos | Maestros venden bancos/exámenes; la app cobra comisión | 30% | Después de fase 3 |

Los créditos de IA y el marketplace **no** entran en la proyección.

## Inversión

| Concepto | Monto |
|---|---|
| Efectivo antes de lanzar (meses 1–4) | ~US$600 |
| Efectivo del primer año, con marketing | US$1,800–2,400 según escenario (global: ~US$4,000) |
| Capital a tener disponible (peor punto del flujo) | ~US$800 (base) a ~US$1,700 (conservador) |
| Tiempo | 600 h en meses 1–4 + 25 h/mes después = 1,400 h (~US$14,000 a US$10/h) |

## Proyección a 36 meses

| A 36 meses | Conservador | Base | Optimista | Global |
|---|---|---|---|---|
| Maestros activos (mes 12 / 24 / 36) | 1,500 / 4,000 / 8,000 | 4,000 / 12,000 / 25,000 | 8,000 / 30,000 / 80,000 | 10,000 / 50,000 / 150,000 |
| Mercado | Solo RD | RD + inicio Latinoamérica | Latinoamérica hispanohablante | Varios países e idiomas |
| Conversión a premium | 2% | 3% | 5% | 4% |
| Ingresos acumulados | US$9,700 | US$39,400 | US$164,700 | US$276,200 |
| Costos en efectivo | US$10,000 | US$13,600 | US$27,900 | US$52,000 |
| Ganancia en efectivo | -US$300 | US$25,800 | US$136,800 | US$224,200 |
| ROI en efectivo | -3% | 190% | 490% | 431% |
| ROI incluyendo el tiempo | -59% | 43% | 293% | 318% |
| Recupera el efectivo | No | Mes 13 | Mes 8 | Mes 9 |
| Recupera el tiempo | No | Mes 29 | Mes 16 | Mes 16 |

## Supuestos

- **Mercado:** el sistema público dominicano tiene 113,271 docentes (Evaluación de Desempeño Docente 2025), más el sector privado. El escenario base ya requiere salir de RD al año 3.
- **Tiempos:** desarrollo de la fase 1 en meses 1–4, lanzamiento en el mes 5, crecimiento lineal hasta la meta de cada año.
- **Anuncios:** US$0.027 por maestro gratis al mes (12 sesiones; 1 pantalla completa a US$1.50 por mil y 5 banners a US$0.15 por mil). Global: US$0.05 por mezcla de países.
- **Premium:** US$2.99/mes; US$2.55 netos tras el 15% de las tiendas.
- **Planes de grupo:** +15% sobre el ingreso premium desde el año 2.
- **Costos mensuales:** servidor US$20 + US$5 por cada 1,000 maestros; IA US$0.30 por usuario premium; marketing US$100 / 200 / 300 por año (global: 300 / 600 / 1,000); herramientas US$15.
- **Costos fijos:** Apple US$99/año, Google US$25 una vez, legal y diseño US$350 al inicio.
- **No incluye:** créditos de IA, marketplace, baja de uso en vacaciones escolares, impuestos.

## Fuentes

- [Precios de ZipGrade](https://zipgrade.com/pricing/)
- [eCPM por región (Adnimation)](https://www.adnimation.com/?p=14962)
- [Monetización en mercados emergentes (RevenueFlex)](https://revenueflex.com/blog/app-monetization-emerging-markets-strategy/)
- [Audiencia objetivo y política de Familias (Google Play)](https://support.google.com/googleplay/android-developer/answer/9867159)
- [Evaluación del Desempeño Docente 2025 (El Día)](https://eldia.com.do/inicia-segunda-fase-de-la-evaluacion-docente-estos-son-los-pasos/)
