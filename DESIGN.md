# DESIGN.md — Sistema de diseño e interfaz

> Fuente visual: lienzo de Claude Design **"Examen en Celular — Diseño de la app"**
> https://claude.ai/artifact/Kd9ZwF7F8gjVDgD9Wr2DGq
> Guía de origen: `docs/guia-implementacion-visual.md` (dirección verde, inventario de pantallas), evolucionada a un estilo sobrio en el azul de WisEdu sobre superficies claras, con los detalles de la hoja de respuestas (sección 1.1). Este archivo es la especificación que se implementa en Flutter. Las capturas de `mocks/` son la verdad visual: cada pantalla debe quedar tal cual su captura. Si una captura y este archivo no coinciden, manda la captura y se actualiza este archivo (ver `CLAUDE.md` → Diseño de las pantallas).

---

## 1. Principios

1. **Claridad primero:** una acción principal por pantalla, siempre el botón azul en píldora, con texto (nunca solo un icono).
2. **Rápido en el aula:** las tareas frecuentes (nuevo examen, escanear, ver notas) a 1–2 toques desde Inicio.
3. **Accesible para todos:** WCAG 2.2 AA. El color nunca es la única señal: siempre icono + texto (+ forma en el semáforo).
4. **Calma en el examen:** el modo estudiante no tiene navegación global, ni anuncios, ni animaciones, ni nada que distraiga.
5. **Offline visible:** el maestro siempre sabe si sus datos están guardados (indicador de estado en Inicio).

**Personalidad:** sobrio, claro y confiable, en la línea de las apps educativas establecidas: superficies claras, tarjetas blancas, un solo azul, tipografía de peso medio y nada estridente. Nada infantil, sin mascotas, sin emojis, sin ilustraciones inventadas del currículo. "Examen en Celular" es nombre provisional.

### 1.1 Identidad visual: «la hoja de respuestas, hecha interfaz»

La app no se parece a una plantilla porque todo su lenguaje sale del objeto que la hace única: la hoja de respuestas.

| Firma | Qué es | Dónde se usa |
|---|---|---|
| **Burbujas** | Círculos de respuesta (vacíos con borde, rellenos en azul) | Marca (4 burbujas, la 3.ª rellena), viñetas de listas, chips de estado (punto), números de pregunta y de lista, progreso del estudiante (una burbuja por pregunta), indicador de pasos, radios y casillas redondas |
| **Encabezado azul** | Bloque superior en `primary` sólido, sin texturas, radio inferior 22 | Inicio, Resultados, Grupo, Unirse, Onboarding, Cuenta; banda del Modo Aula; tarjetas de marca (premium, límite del plan) |
| **Azul claro** | `#D6F1FA` | Cifras grandes y acentos sobre el encabezado azul, botón sobre fondos oscuros, guías del escáner, paso actual. Sin resaltados tipo marcador |
| **Esquinas de escaneo** | Cuatro esquinas en L como los marcadores de la hoja | Todo lo que tiene que ver con escanear o imprimir: tarjeta "seguir escaneando", visor del escáner (en azul claro), QR del Modo Aula, vista previa de impresión, tarjeta premium |
| **Números grandes** | Cifras en Lexend 600 | Notas, contadores, temporizador, número de pregunta ("07 / 20"), estadísticas |
| **Píldoras** | Botones, filtros, pestañas y campos de búsqueda totalmente redondeados | En toda la app; las tarjetas usan radio 16 con sombra muy suave |

Reglas de uso: fondo gris azulado muy claro con tarjetas blancas; el azul sólido solo en la zona superior o en piezas de marca (nunca todo el fondo, salvo el escáner, que es azul profundo); las esquinas solo en contextos de escaneo/impresión para que conserven su significado.


## 2. Tokens

Implementar en `lib/core/theme/` como `ThemeExtension` + `ColorScheme`. Ningún color, tamaño o radio escrito directo en un widget: todo sale de los tokens.

### 2.1 Color

| Token | Claro | Oscuro | Uso |
|---|---|---|---|
| `azulProfundo` | `#063A52` | `#063A52` | Texto sobre `azulClaro`; base del escáner |
| `onPrimary` / `onPrimaryMuted` | `#FFFFFF` / `#EAF7FC` | igual | Texto sobre el encabezado azul (5.2:1 / 4.7:1) |
| `azulClaro` | `#D6F1FA` | `#D6F1FA` | Acento sobre azul (cifras ≥ 24 px, 4.4:1) y fondos de estado activo; texto encima `azulProfundo` (10.3:1) |
| `primary` (azul WisEdu) | `#0075A2` | `#5CC8EC` | Botones, encabezados, selección, enlaces, foco. Tomado del logo de WisEdu (degradado `#0086B1` → `#03B3DA`), oscurecido lo justo para que el texto blanco cumpla AA |
| `primaryContainer` | `#E0F3FA` | `#0B3C52` | Opción seleccionada, segmento activo |
| `info` / `infoContainer` | `#4B57C9` / `#E8EAFB` | `#A9B1FF` / `#232A5C` | "Escaneando", "Listo para imprimir", avisos neutros (índigo, para no confundirse con el azul de acción) |
| `background` | `#F4F8FA` | `#0B1820` | Fondo de las pantallas |
| `surface` | `#FFFFFF` | `#151F35` | Tarjetas: borde `outlineSubtle` + sombra `0 2 8 rgba(0,117,162,.05)` |
| `surfaceVariant` | `#F1F4F9` | `#1D2840` | Chips neutros, pistas de progreso, encabezados de tabla |
| `outlineSubtle` | `#E1EBF0` | `#264050` | Bordes de tarjetas y divisores |
| `outline` | `#77839A` | `#7D8AA6` | Bordes de controles (3.8:1) |
| `text` | `#0F1B33` | `#E8EDF7` | Texto principal (17.1:1) |
| `textMuted` | `#5A6478` | `#A7B1C5` | Texto secundario (6.0:1) |
| `disabledBg` / `disabledText` | `#E8ECF2` / `#667085` | `#222C42` / `#8792A8` | Controles deshabilitados |
| `success` / `successContainer` | `#2B7A2F` / `#E2F2DF` | `#7FD07F` / `#18331A` | Correcto, corregido, semáforo verde |
| `warning` / `warningContainer` / `onWarningContainer` | `#8F5A00` / `#FCEFD6` / `#5A3800` | `#F0B65A` / `#33260F` / `#F0B65A` | Dudoso, descartado, salió un momento |
| `danger` / `dangerContainer` | `#B3261E` / `#FBE3E1` | `#FF8A80` / `#3A1715` | Error, incorrecto, nota baja, semáforo rojo |
| Escáner | fondo `#04202E`, visor `#0A3346` | igual | Siempre oscuro; guías en `azulClaro` |

Todos los pares de texto cumplen WCAG AA (verificados en `app/test/core/theme/contrast_test.dart`). Un estado nunca se comunica solo con color: siempre burbuja/icono + texto.

**Ajustes al implementar (Flutter):**
- En oscuro, blanco sobre `primary` `#5CC8EC` da ~1.9:1. Por eso, en oscuro, `onPrimary` = `azulProfundo` `#063A52` (6.3:1) en botones y selección.
- El encabezado azul y las piezas de marca usan el token `brand` = `#0075A2` con `onBrand` blanco **en ambos temas** (no cambian con `primary`).
- `onDanger`: blanco en claro; en oscuro `#3A1715` (el `danger` oscuro es coral claro).
- `disabledText`/`disabledBg` queda en 4.2:1 (claro) y 4.45:1 (oscuro). WCAG no exige contraste a controles deshabilitados; se garantiza ≥ 3:1.

### 2.2 Tipografía (ambas empaquetadas en la app, licencia OFL; nada se descarga)

Lexend fue diseñada para mejorar la fluidez de lectura y se usa mucho en apps educativas; da carácter sin verse "de plantilla".


| Estilo | Fuente | Tamaño/Interlineado | Peso | Uso |
|---|---|---|---|---|
| `hero` | Lexend | 34–44 / 38–46 | 600 | Saludo, título de pantallas con encabezado azul |
| `screenTitle` | Lexend | 32 / 36 | 600 | Título de secciones principales (Grupos, Exámenes, Banco, Informes, Planes) |
| `appBarTitle` | Lexend | 22 / 28 | 600 | Barra de pantallas de detalle |
| `section` | Lexend | 19 / 24 | 600 | Encabezados de sección, títulos de tarjeta |
| `number` | Lexend | 22–60 | 600, cifras tabulares | Notas, contadores, temporizador, número de pregunta |
| `body` | Noto Sans | 16 / 24 | 400–500 | Texto general, campos |
| `bodySmall` | Noto Sans | 14 / 20 | 400 | Descripciones |
| `label` | Noto Sans | 13–15 | 700 | Botones, etiquetas de campo, chips |
| `caption` | Noto Sans | 12 / 16 | 400 | Metadatos (nunca menor de 11 en etiquetas de navegación) |
| `examQuestion` | Noto Sans | 25 / 34 | 600 | Enunciado en modo examen |
| `examOption` | Noto Sans | 20 / 28 | 500 (700 seleccionada) | Opciones en modo examen |

Respetar el escalado de texto del sistema hasta 200 % sin cortar texto.

### 2.3 Espaciado, forma y elevación

- Retícula de **4 px**. Escala: 4, 8, 12, 16, 20, 24, 32, 48.
- Margen lateral: **16 px** (20 en modo estudiante).
- Radios: campos 14, encabezados azules 22 (solo esquinas inferiores), tarjetas 16, botones/chips/búsqueda/pestañas `full` (píldora).
- Bordes antes que sombras. Sombras solo en: tarjeta de acción que se superpone al encabezado (`0 14 30 rgba(0,117,162,.10)`), tarjetas (`0 2 8 rgba(0,117,162,.05)`), toasts y diálogos.
- Área táctil mínima 48 × 48 (botones de 52; estudiante 56–58).

### 2.4 Iconos

Trazo de 2 px, esquinas redondeadas, 24 px (18–20 dentro de botones y chips). Se usan los iconos redondeados que trae Flutter (`Icons.*_rounded`, y `*_outlined` para destinos inactivos de la navegación): sin dependencia nueva y funcionan sin internet en la web. Los botones que solo tienen icono llevan `tooltip` y `Semantics(label:)`.

### 2.5 Movimiento

150–250 ms, curva `easeOutCubic`. Sin animaciones en el modo examen. Respetar `MediaQuery.disableAnimations` (reducir movimiento).

## 3. Componentes

Implementados en `app/lib/core/widgets/design/` (importar `core/widgets/design_system.dart`). En modo debug, el catálogo (`/debug/catalog`, botón en Inicio) los muestra en claro/oscuro y con texto al 100/150/200 %.

| Componente | Especificación |
|---|---|
| **Botón primario** | Píldora, alto 52 (56–58 estudiante), fondo `primary`, texto blanco `label` 700, icono opcional a la izquierda. Uno por pantalla. |
| **Botón claro** | Píldora `azulClaro` con texto `azulProfundo`. Solo sobre fondos azules u oscuros (escáner, piezas de marca). |
| **Botón contorno** | Píldora, borde 1.5 px `text`, fondo `surface`. |
| **Botón texto** | Sin fondo, texto `primary` 700. |
| **Botón destructivo** | Píldora `danger`, texto blanco; siempre con confirmación. |
| **Deshabilitado** | `disabledBg` / `disabledText`, sin opacidad (mantiene el contraste legible). |
| **Campo de texto** | Etiqueta arriba (`label` 700), alto 52 (56 estudiante), radio 14, borde 1.5 px `outline`; enfocado 2 px `primary`; error 2 px `danger` + icono + mensaje. Búsqueda: píldora con icono. |
| **Selector** | Igual que campo, con chevron; abre una hoja inferior en móvil. |
| **Tarjeta** | `surface`, borde 1 px `outlineSubtle`, radio 16, padding 16, sombra suave. Toda la tarjeta es tocable si navega. Variante **azul** para piezas de marca. |
| **Encabezado azul** | Bloque superior `primary` sólido, radio inferior 22, título `hero` en blanco y 2–3 cifras grandes en `azulClaro`. Una tarjeta de acción blanca puede superponerse 46 px sobre su borde inferior. |
| **Burbuja** | Círculo 22–50 px: vacía (borde 1.5 `outline`), rellena (`primary`), tinta (`text`, marca leída), clave (borde punteado `success`). Lleva letra, número de lista o código de grupo ("3B"). |
| **Esquinas de escaneo** | 4 L de 12–46 px, trazo 3–5 px, en `text`, `primary` o `azulClaro` (oscuro). Ver reglas en 1.1. |
| **Chip de estado** | Píldora con **burbuja de 8 px** del color del estado antes del texto, `label` 700. Borrador = `surfaceVariant`/`textMuted`; Listo para imprimir / Escaneando = `infoContainer`/`info`; Corregido = `successContainer`/`success`; descartado/dudoso = `warningContainer`/`warning`. |
| **Semáforo** | Pill con **forma + icono + texto**: verde = círculo con check "En la app"; ámbar = triángulo con ! "Salió un momento"; rojo = cuadrado con × "Fuera de la app". En el panel, la tarjeta del estudiante en ámbar/rojo cambia fondo a contenedor y borde a 2 px del color. |
| **Opción de respuesta** | Botón ancho completo, alto mín. 70, radio 16, letra en burbuja de 42. Seleccionada = borde 2 px `primary` + fondo `primaryContainer` + círculo relleno + check. `aria-pressed`/`Semantics(selected: true)`. |
| **Burbuja de revisión** | Círculo de 36–40 con letra. Marcada = relleno `text`; correcta según clave = borde punteado `success`; dudosa = fila con fondo `warningContainer` y contorno 2 px `warning`. |
| **Barra de progreso** | Píldora de 8, pista `surfaceVariant`, relleno `primary`. Variantes con identidad: **una burbuja por pregunta** (estudiante: respondidas `primary`, actual `azulClaro` con anillo, pendientes vacías) y **segmentos por hoja** (escáner, en `azulClaro`). Siempre con `Semantics` de valor. |
| **Aviso (banner)** | Fondo de contenedor del estado, icono + texto `onWarningContainer` etc., radio 12. |
| **Toast de escaneo** | Tarjeta blanca flotante (radio 20) con burbuja `azulClaro` y check, nombre, versión y puntaje en número grande; anunciada con `liveRegion`. |
| **Navegación** | Móvil: barra inferior blanca (alto 70, borde superior `outlineSubtle`) con 5 destinos (Inicio, Grupos, Exámenes, Banco, Informes); iconos de trazo 1.8; el activo en `primary` con una rayita de 18×3 px debajo. PC/tableta (≥ 840 px): navegación lateral blanca (activo en píldora `primaryContainer` con texto `primary`) (`NavigationDrawer` fijo o `NavigationRail` extendido, 220–260 px) con Configuración y estado de guardado al pie. Configuración en el encabezado de Inicio en móvil. |
| **Tabla** | Encabezado `surfaceVariant` con `th scope`, filas separadas por `outlineSubtle`, números con cifras tabulares alineados a la derecha; en móvil dentro de un contenedor con desplazamiento horizontal (nunca se ocultan columnas en silencio). |
| **Casilla / interruptor / radio** | Área táctil ≥ 48. Casilla = burbuja de 26 px (marcada `primary` + check blanco). Interruptor 52×32: encendido `primary` con perilla blanca, apagado `outline` con perilla blanca; `role=switch`. Radio = tarjeta con burbuja de 26 px y borde 2 px `primary` al elegir. |
| **Pasos** | Burbujas numeradas de 30 px: hechas = `primary` con check; actual = `azulClaro` con borde `azulProfundo`; pendientes = vacías. Con `aria-current="step"`. |
| **Pestañas y filtros** | Píldoras de 38–40: activa rellena `text` con texto blanco; inactivas con borde `outline`. |
| **Anuncio** | Solo modo maestro y plan gratis. Contenedor con etiqueta visible "Anuncio", encima de la barra de navegación, nunca entre contenido de un examen. |
| **Iconos de trazo** | `AppIcon(AppIcons.x)`: los SVG de `docs/design/pantallas` dibujados en código (trazo 2, 1.8 en la navegación). Sustituyen a `Icons.*`. |
| **Acción flotante** | `AppFloatingAction`: píldora primaria abajo a la derecha, sobre la barra de navegación ("Nuevo grupo", "Nuevo examen", "Nueva pregunta"). |
| **Acciones al pie** | `AppFooterBar` (barra blanca con borde, en formularios) y `AppBottomActions` (sobre el fondo, en listas); ambos con proporción por `flex`. |
| **Burbuja de código** | `CodeBubble`: contorno 2 px `text`; rellena `azulClaro` para el grupo o examen en curso. |
| **Encabezado azul** | Dos variantes: Inicio (marca, `hero`, cifras en tarjetas translúcidas, tarjeta superpuesta) y detalle (`compact`: atrás en línea, título 22, cifras 36). |
| **Lista agrupada** | `AppSettingsGroup` + `AppSettingsRow` (Configuración): etiqueta en mayúsculas y tarjeta con filas de 56 px. |
| **Píldoras de elección** | `AppSegmentPill` (46 px, Mensual/Anual), `AppChoicePill` (48 px con check, Carta/A4), `AppDropdownPill` (filtro con chevron), `AppFilterPill(small:)` (38 px). |
| **Pasos** | `AppSteps` en fila (burbuja + etiqueta al lado) y `AppDotSteps` ("Paso 2 de 3 · …" con puntos) para el importador. |
| **Enlace de texto** | `AppTextLink`: acción en `primary` sin relleno lateral ("Ver todos", "Ver planes"). |

## 4. Pantallas (ver el lienzo)

| Área | Pantallas en el lienzo | Feature Flutter |
|---|---|---|
| Inicio y organización | Inicio (móvil), Inicio (PC con navegación lateral), Grupos, Detalle de grupo y estudiantes, Importar estudiantes (vista previa, columnas y filas descartadas) | `core`, `groups` |
| Preparación del examen | Lista de exámenes (filtros, límite del plan), 1 · Detalles (grupo, escala, papel, instrucciones), 2 · Preguntas, 3 · Versiones A/B/C/D (barajado determinista, claves), Impresión (examen, hojas con QR, hojas extra, clave) | `exams`, `question_bank`, `print` |
| Corrección | Escaneo continuo, Revisión de marcas dudosas/dobles, Resultados por estudiante/pregunta | `scanner`, `grading`, `reports` |
| Contenido y seguimiento | Banco de preguntas, Calificaciones e informes (tabla por grupo y período, exportar) | `question_bank`, `reports` |
| Cuenta y preferencias | Onboarding (nombre, currículo, idioma), Configuración, Cuenta opcional, Planes | `settings`, `auth`, `subscription` |
| Modo Aula (fase 2) | Panel del maestro en PC con QR y semáforo | `live_session` |
| Estudiante | Unirse con código/QR, Pregunta a pregunta | `student` |

Reglas de las pantallas:
- Las marcas dudosas o dobles **nunca** se convierten en respuesta válida sin confirmación del maestro.
- Las etiquetas de competencia se muestran deshabilitadas con un aviso hasta que el currículo RD esté validado; no se inventa contenido curricular.
- Planes muestra "[Precio por definir]" hasta la decisión 🛑 de PLAN.md.
- El modo estudiante no tiene anuncios, analíticas, identificadores publicitarios, cuenta ni compras.
- El estado sin conexión/guardado es visible en Inicio y en la navegación lateral; nada se bloquea por login o red.
- Todos los nombres, notas y métricas del lienzo son datos de muestra.

## 5. Responsive

| Ancho | Diseño |
|---|---|
| < 600 | Una columna, `NavigationBar` inferior |
| 600–839 | Una columna más ancha (máx. 640), `NavigationBar` |
| ≥ 840 | Navegación lateral + contenido (máx. 1120 px) en 2 columnas donde aplique (lista + detalle); tablas completas |
| Panel en vivo | Columna lateral (300–360) + cuadrícula fluida `minmax(168, 1fr)`; en móvil se apilan |

## 6. Accesibilidad (obligatorio)

- Contraste AA con los tokens de arriba; no inventar colores nuevos sin verificar contraste.
- `Semantics` en todo lo interactivo; etiquetas de iconos; orden de foco lógico.
- Foco visible: anillo de 3 px `primary` con separación de 2 px (teclado en PC y web).
- Escalado de texto hasta 200 % sin recortes; probar con `textScaler` 2.0.
- Estados nunca solo por color (icono + texto; forma en el semáforo).
- Anuncios de lector de pantalla (`liveRegion`) para: hoja leída en el escáner, estudiante que sale, respuesta guardada.
- Tema claro y oscuro desde el inicio; el escáner usa siempre su tema oscuro.
- El lienzo HTML es guía visual, no sustituto de las pruebas de accesibilidad nativas.
- Probar con TalkBack (Android) y VoiceOver (iOS) al cerrar cada fase.

## 7. Voz y textos

Tuteo cercano, frases cortas, verbos de acción ("Escanea", "Imprimir", "Unirme"). Sin jerga técnica ("red local" sí, "WebSocket" no). Mensajes de error que dicen qué pasó y qué hacer. Todos los textos en `app_es.arb`.
