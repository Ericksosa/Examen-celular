# Documento de Visión — App de exámenes para maestros

> Nombre del producto: **por definir** (nombre de trabajo: "Examen en Celular").
> Autor: Erick Sosa · Última actualización: 2026-11-16
> Este documento es la fuente de verdad del producto. Antes de implementar algo, revisa las **Decisiones tomadas** (sección 3) y la **fase actual** (sección 11).

---

## 1. Visión

Una app gratuita, para PC, iOS y Android, con la que cualquier maestro del mundo crea exámenes, los corrige con la cámara del celular si son impresos, o los toma en vivo dentro del aula con un anti-trampa pensado para el salón de clases.

**Frase guía:** *la app no reemplaza al maestro, le da ojos extra dentro del aula.*

## 2. Problema y oportunidad

- Corregir exámenes a mano consume horas del maestro cada semana.
- Las herramientas digitales actuales (Kahoot, Google Forms, Quizizz) no están pensadas para evitar la trampa en un examen que cuenta, y no conocen el currículo de cada país.
- Los correctores con cámara (ZipGrade) solo corrigen, no traen banco de preguntas por currículo ni modo digital.
- En muchas escuelas de Latinoamérica el internet es poco confiable, así que la app tiene que funcionar sin conexión.

## 3. Decisiones tomadas (no cambiar sin discutir)

| # | Decisión | Motivo |
|---|---|---|
| D1 | La app es **independiente**: no depende de WisEdu ni de que un colegio la adquiera. El maestro la descarga y la usa solo. | WisEdu lo compra un centro; esta app es para el maestro individual. |
| D2 | La meta es **global**. RD es el piloto; después se expande por país e idioma (español → inglés → portugués). | Así se ve el retorno real de la app. |
| D3 | El currículo de cada país es un **módulo**. El núcleo de la app es igual en todas partes. El primer módulo es RD (MINERD). | Permite expandirse sin reescribir el producto. |
| D4 | El anti-trampa **solo se promete en el Modo Aula** (con el maestro presente). Lo remoto es Modo Tarea/Práctica y no promete nada. | Ningún software evita un segundo celular en casa. |
| D5 | **No** se vigila al estudiante con cámara web ni micrófono. | Privacidad, sobre todo con menores. |
| D6 | **Anuncios solo del lado del maestro.** El lado del estudiante no tiene anuncios. | Política de Familias de Google Play / COPPA, y un anuncio en pleno examen es una salida de la app. |
| D7 | El examen impreso se corrige escaneando una **hoja de respuestas** generada por la app, no el examen. | Lectura confiable con marcadores y QR. |
| D8 | Clientes en **Flutter** (Android, iOS, Windows, macOS). Backend en **Laravel + MySQL + Reverb**. | Flutter compila apps de escritorio nativas (necesarias para el Modo Aula) y permite un servidor local en Dart. |
| D9 | **Offline-first**: crear, imprimir, corregir con cámara y el Modo Aula funcionan sin internet. | Conectividad de las escuelas. |
| D10 | Modelo **freemium**: gratis con anuncios + premium individual. Los planes de grupo son opcionales y solo dan descuento por volumen, sin integración. | Ingreso sin depender de ventas a instituciones. |
| D11 | El dispositivo del maestro sirve también una **versión web del examen** por la red local: el estudiante puede tomarlo desde el navegador **sin descargar la app**. | Sin internet nadie puede descargar la app en el aula; quita la barrera de entrada. |

## 4. Usuarios

| Usuario | Qué necesita | Cuenta |
|---|---|---|
| **Maestro** (usuario principal) | Crear exámenes rápido, corregir sin esfuerzo, saber qué temas reforzar, evitar la trampa en el aula. | Sí (correo/Google/Apple). |
| **Estudiante** | Entrar al examen sin complicaciones y verlo igual en cualquier dispositivo. | **No.** Entra con código/QR y su nombre o número de lista, desde la app o desde el navegador. |
| **Coordinador / centro** (secundario) | Comprar premium para varios maestros (plan de grupo). | Opcional, fase 3. |

## 5. Alcance funcional

### 5.1 Crear exámenes
- Editor de exámenes con tipos de pregunta: selección múltiple, verdadero/falso, emparejar, respuesta corta, desarrollo.
- Banco de preguntas personal y compartido, organizado por país → nivel → grado → área/materia.
- **Versiones A/B/C/D automáticas:** mismas preguntas en distinto orden y con las opciones barajadas.
- Exportar el examen a PDF para imprimir.
- (Premium, fase 3) Generar preguntas con IA desde un tema, un PDF o una foto de una página del libro.

### 5.2 Examen impreso + corrección con cámara
- La app genera una **hoja de respuestas** con:
  - burbujas para marcar,
  - marcadores fiduciales en las esquinas (tipo ArUco) para corregir perspectiva, rotación y luz,
  - un **QR** con: id del examen, versión, id del estudiante en la lista.
- El maestro pasa la cámara sobre la pila de hojas: cada hoja se detecta, corrige y asigna sola.
- Corrección **dentro del dispositivo**, sin internet.
- Pantalla de revisión: el maestro puede corregir manualmente una burbuja dudosa.
- Análisis por pregunta: porcentaje de aciertos y qué tema/competencia hay que reforzar.

### 5.3 Examen digital en vivo
- El estudiante entra con un código o un QR, sin cuenta.
- Puede tomarlo **desde la app** o **desde el navegador**, sin instalar nada (D11, sección 8.2).
- El examen se ve igual en Android, iOS, Windows, macOS y en el navegador.
- Dos modos (ver sección 6): **Modo Aula** y **Modo Tarea/Práctica**.
- Corrección automática al terminar; las preguntas abiertas quedan para revisión del maestro (o IA en premium).

### 5.4 Currículo por país (módulos)
Cada módulo define:
- **Estructura:** niveles, ciclos, grados y áreas del sistema educativo.
- **Competencias/estándares:** cada pregunta puede etiquetarse con la competencia que evalúa (en RD: competencia específica e indicador de logro).
- **Reportes:** escala de calificación, períodos y formato del registro de notas del país.
- **Pruebas nacionales:** práctica con el estilo de las pruebas oficiales (en RD: Pruebas Nacionales).
- **Vocabulario:** los términos propios del sistema ("período", "registro", "indicador de logro").
- Fuera de los países con módulo, se usa un **banco genérico** por materia y grado.

> ⚠️ Pendiente de validar: la estructura del currículo de RD debe tomarse de los documentos oficiales vigentes del MINERD y confirmarse con 2–3 maestros (escala de calificación, períodos, formato del registro).

### 5.5 Reportes y exportación
- Notas por examen, por estudiante y por período.
- Exportar a Excel y PDF, para que el maestro las suba al sistema que use su centro.
- Análisis por pregunta y por competencia.

## 6. Anti-trampa

### 6.1 Modo Aula (presencial) — anti-trampa completo
| Medida | Detalle |
|---|---|
| Entrada con **QR rotativo** | Proyectado en la pantalla del maestro; cambia cada pocos segundos. Evita pasar el código a alguien que está fuera del aula. |
| Verificar presencia | El dispositivo del estudiante debe estar en la misma red Wi-Fi que el del maestro (o cerca por Bluetooth). |
| Aprobación del maestro | El maestro ve la lista de quienes entran y confirma a cada uno. |
| **Semáforo en vivo** | 🟢 en la app · 🟡 salió un momento · 🔴 cambió de app, partió la pantalla o perdió conexión. |
| Reingreso con permiso | Si un estudiante sale de la app, solo vuelve a entrar si el maestro lo aprueba. |
| Bloqueo nativo | iOS/macOS: Automatic Assessment Configuration (modo examen de Apple). Android: lock task / screen pinning, bloqueo de capturas (`FLAG_SECURE`), detección de multiventana. Windows: app de escritorio en modo restringido (referencia: Safe Exam Browser). |
| Diseño del examen | Preguntas y opciones distintas por estudiante, una pregunta a la vez, sin volver atrás, tiempo por pregunta. |
| Sin internet | El dispositivo del maestro levanta un **servidor local** (HTTP/WebSocket en Dart) y todo se sincroniza con el backend al terminar (sección 8.2). |

**App vs. navegador en el Modo Aula:**

| Medida | Estudiante con la app | Estudiante en el navegador |
|---|---|---|
| QR rotativo, verificación de red, aprobación del maestro | ✅ | ✅ |
| Semáforo (salir de la pestaña, perder conexión) | ✅ | ✅ (eventos `visibilitychange`, `blur`, salir de pantalla completa) |
| Bloqueo nativo (modo examen, capturas, multiventana) | ✅ | ❌ |
| Indicador en el panel del maestro | "App" | "Navegador" |

El maestro elige por examen: **"Solo app"** (máxima seguridad) o **"App o navegador"** (máximo acceso).

### 6.2 Modo Tarea / Práctica (remoto)
- Se puede hacer desde casa, con preguntas al azar y tiempo límite.
- La app dice claramente que **no** es para evaluaciones importantes.
- No promete evitar la trampa.

### 6.3 Común a ambos modos
- El reporte marca señales raras: tiempos de respuesta anómalos y respuestas incorrectas idénticas entre dos estudiantes.
- Sin cámara web ni micrófono (D5).

## 7. Requisitos no funcionales

- **Offline-first** (D9): base de datos local en cada dispositivo; sincronización cuando hay conexión.
- **Rendimiento del escáner:** leer y corregir una hoja en menos de 1 segundo en un Android de gama media.
- **Exactitud del escáner:** ≥ 99% de burbujas bien leídas en un set de prueba con hojas arrugadas, mala luz y ángulos.
- **Escala del Modo Aula:** al menos 40 estudiantes conectados al dispositivo del maestro.
- **Privacidad:** datos mínimos de estudiantes (nombre o número de lista); nada de identificadores publicitarios en el lado del estudiante; cumplir COPPA y la política de Familias de Google Play.
- **Idiomas:** i18n desde el día 1 (español primero; inglés y portugués después).
- **Accesibilidad:** tamaños de letra ajustables y buen contraste en el modo examen.

## 8. Arquitectura propuesta

```
┌──────────────────────────────────────────────────────────────┐
│ App Flutter (una sola base de código)                        │
│  ├─ Modo Maestro: editor, banco, PDF, escáner, panel en vivo │
│  ├─ Modo Estudiante: unirse por QR/código, tomar el examen   │
│  ├─ BD local (SQLite, p. ej. Drift) — offline-first          │
│  ├─ Escáner: cámara + OpenCV (opencv_dart) en el dispositivo │
│  └─ Servidor local del maestro (shelf: HTTP + WebSocket)     │
│       ├─ API del examen (WebSocket) para app y navegador     │
│       └─ Sirve la versión web del estudiante (Flutter web,   │
│          empaquetada dentro de la app, sin CDN)              │
│        ▲ LAN del aula (Modo Aula, sin internet)              │
│        │  ├─ estudiantes con la app                          │
│        │  └─ estudiantes en el navegador (sin instalar)      │
│        │                                                     │
│  Módulos nativos por plataforma (anti-trampa):               │
│   iOS/macOS AAC · Android lock task/FLAG_SECURE · Windows    │
└────────┬─────────────────────────────────────────────────────┘
         │ HTTPS / WebSocket (cuando hay internet)
┌────────▼─────────────────────────────────────────────────────┐
│ Backend Laravel + MySQL                                      │
│  ├─ API REST (auth con Sanctum)                              │
│  ├─ Reverb (tiempo real: Modo Tarea y sincronización)        │
│  ├─ Sync de exámenes, bancos, resultados                     │
│  ├─ Módulos de currículo por país                            │
│  ├─ Suscripciones (validación de compras de las tiendas)     │
│  └─ Almacenamiento de archivos (S3 compatible)               │
└──────────────────────────────────────────────────────────────┘
```

**Librerías candidatas (por validar):** `google_mobile_ads` (AdMob), `in_app_purchase` o RevenueCat (suscripciones), `pdf`/`printing` (PDF), `camera` + `opencv_dart` (escáner), `mobile_scanner` (QR), `shelf` + `shelf_web_socket` (servidor local), `drift` (BD local).

**Builds de iOS/macOS:** en la nube (p. ej. Codemagic) mientras no haya Mac.

### 8.1 Flujo del Modo Aula (borrador)
1. El maestro abre una sesión → su app levanta el servidor local y muestra un QR rotativo. El QR es una **URL local** (p. ej. `http://192.168.0.10:8080/s/<token>`) con id de sesión y un token que cambia cada ~10 s.
2. El estudiante escanea:
   - **con la cámara del teléfono** → se abre el navegador con la versión web, sin instalar nada;
   - **con la app** → la app lee la misma URL y se conecta en modo nativo.
   Luego verifica que está en la misma subred y envía nombre/número de lista.
3. El maestro aprueba → el estudiante recibe su versión del examen (orden y opciones propias).
4. El dispositivo del estudiante envía un *heartbeat* cada pocos segundos y eventos de integridad (app en segundo plano, multiventana, pérdida de red).
5. El panel del maestro actualiza el semáforo; si alguien sale, queda bloqueado hasta que el maestro lo apruebe.
6. Al terminar, las respuestas se corrigen en el dispositivo del maestro y se sincronizan con el backend cuando hay internet.

### 8.2 Modo Aula sin internet (especificación)

**Principio:** no hace falta internet, solo una **red local** entre el dispositivo del maestro y los de los estudiantes. El maestro es el servidor.

**Redes soportadas:**

| Red | Estudiantes | Notas |
|---|---|---|
| Wi-Fi de la escuela sin internet | Lo que aguante el router | El router crea la red local aunque no tenga internet. |
| Hotspot del maestro (celular o laptop) | Pocos: los teléfonos suelen limitar a ~5–10 equipos (varía) y Windows a 8 | No gasta datos: el tráfico no sale a internet. Para grupos pequeños. |
| Router portátil del maestro | 30–50 | Opción confiable para un aula completa; accesorio recomendado. |

No se usan conexiones directas sin router (Nearby Connections, Multipeer) porque no funcionan entre Android y iPhone.

**Descubrimiento de la sesión:**
- Principal: el QR con la URL local.
- Respaldo: descubrimiento automático en la red (mDNS/Bonjour, servicio tipo `_examen._tcp`); en la app el estudiante solo toca "Unirme".
- Respaldo manual: el maestro muestra la dirección corta para escribirla en el navegador.

**Versión web del estudiante (D11):**
- Build de Flutter web **empaquetado dentro de la app del maestro** y servido por el servidor local.
- Debe funcionar 100% offline: configurar el build para **no cargar recursos desde CDN** (CanvasKit, fuentes) y servir todo localmente.
- Solo usa APIs que funcionan sobre `http://` en una IP local (sin service workers ni APIs que exijan contexto seguro).
- Pantalla completa al empezar; salir de ella o cambiar de pestaña cuenta como evento de integridad.
- Si el maestro eligió "Solo app", la web muestra: "Este examen requiere la app".

**Sesión y datos:**
- WebSocket entre cada estudiante y el maestro.
- Cada respuesta se guarda **primero en el dispositivo del estudiante** (BD local en la app; almacenamiento del navegador en la web) y luego se envía. Si se cae la red, se reenvía al reconectar; no se pierde nada.
- *Heartbeat* cada pocos segundos → alimenta el semáforo.
- El dispositivo del maestro guarda todo, corrige al terminar y sincroniza con el backend cuando haya internet.

**Seguridad:**
- El token del QR también deriva una clave de sesión para **cifrar** el examen y las respuestas: nadie en la misma red puede leerlos ni hacerse pasar por el maestro.
- El token rota; un enlace copiado deja de servir en segundos.

**Detección de problemas de red:**
- Al abrir la sesión, la app prueba si la red permite conexión entre dispositivos. Si hay **aislamiento de clientes** (común en redes públicas o de escuelas), avisa: "Esta red no permite el Modo Aula; usa tu hotspot o un router".

**Permisos y plataforma:**
- iOS pide el permiso de **red local** la primera vez (declarar `NSLocalNetworkUsageDescription`).
- Android: configurar la seguridad de red para permitir tráfico HTTP en la red local.
- Si el maestro usa un celular como servidor, la app mantiene la pantalla encendida y debe quedarse en primer plano: Android e iOS pueden cerrar un servidor en segundo plano. Para 40 estudiantes se recomienda laptop.

## 9. Modelo de datos (borrador)

| Entidad | Campos clave | Notas |
|---|---|---|
| `teacher` | id, nombre, correo, país, idioma, plan | Usuario con cuenta. |
| `group` | id, teacher_id, nombre, grado, área, año escolar | Una sección/curso. |
| `student` | id, group_id, nombre, número de lista | Sin cuenta. |
| `curriculum_module` | id, país, versión | Estructura del currículo de un país. |
| `curriculum_node` | id, module_id, tipo (nivel/ciclo/grado/área/competencia/indicador), parent_id, código, nombre | Árbol del currículo. |
| `question` | id, autor_id, tipo, enunciado, opciones, respuesta, curriculum_node_ids, visibilidad (privada/compartida) | Banco de preguntas. |
| `exam` | id, teacher_id, group_id, título, modo (impreso/aula/tarea), configuración | |
| `exam_version` | id, exam_id, letra (A/B/C/D), orden de preguntas y opciones | |
| `answer_sheet` | id, exam_version_id, student_id, qr_payload | Hoja impresa. |
| `live_session` | id, exam_id, modo, estado, iniciada_en, terminada_en | Modo Aula o Tarea. |
| `submission` | id, exam_version_id, student_id, respuestas, nota, origen (escáner/digital) | |
| `integrity_event` | id, session_id, student_id, tipo, timestamp | Para el semáforo y el reporte. |
| `subscription` | id, teacher_id, plan, tienda, estado, vence_en | |

## 10. Modelo de negocio

| Fuente | Cómo cobra | Precio sugerido (US$) | Desde |
|---|---|---|---|
| Premium individual | Sin anuncios, IA, análisis avanzados, exámenes ilimitados | 2.99/mes o 24.99/año | Fase 1 |
| Anuncios (solo maestro) | Banner en el panel; pantalla completa al terminar de corregir o exportar | Según eCPM | Fase 1 |
| Anuncio con recompensa | Ver un video para usar una función premium una vez | — | Fase 1 |
| Créditos de IA | Paquetes para corregir respuestas abiertas o generar exámenes | 1.99 por paquete | Fase 3 |
| Planes de grupo | Varios maestros de un centro compran premium con descuento | ~2.00/maestro/mes, mínimo 5 | Fase 3 |
| Marketplace de bancos | Maestros venden bancos/exámenes; la app cobra comisión | 30% | Después de fase 3 |

**Límites del plan gratis (propuesta):** hasta 3 exámenes activos, hasta 40 estudiantes por examen, análisis básico.

**Proyección a 36 meses (estimados propios, ver documento de factibilidad):**

| Escenario | Maestros al mes 36 | Ganancia en efectivo | ROI en efectivo | ROI con tiempo | Recupera efectivo / tiempo |
|---|---|---|---|---|---|
| Conservador (solo RD) | 8,000 | -US$300 | -3% | -59% | No / No |
| Base | 25,000 | US$25,800 | 190% | 43% | Mes 13 / Mes 29 |
| Optimista | 80,000 | US$136,800 | 490% | 293% | Mes 8 / Mes 16 |
| **Global** | 150,000 | US$224,200 | 431% | 318% | Mes 9 / Mes 16 |

Inversión: ~US$2,000 en efectivo el primer año; ~1,400 horas de desarrollo en 3 años.

## 11. Hoja de ruta

### Fase 1 — Primera versión (meses 1–4)
**Objetivo:** competir con ZipGrade, con currículo de RD.
- [ ] Cuentas de maestro (correo, Google, Apple).
- [x] Grupos y listas de estudiantes (importar desde Excel/CSV).
- [x] Editor de exámenes (selección múltiple y verdadero/falso primero).
- [ ] Banco de preguntas personal con la estructura del currículo de RD.
- [x] Versiones A/B/C/D.
- [ ] PDF del examen + hoja de respuestas con marcadores y QR.
- [ ] Escáner con cámara (offline) + pantalla de revisión.
- [ ] Reporte por examen y análisis por pregunta; exportar a Excel/PDF.
- [ ] AdMob del lado del maestro + premium (suscripción).

**Criterios de salida:** escáner ≥ 99% de exactitud en el set de prueba; 20 maestros piloto en RD usándolo en exámenes reales.

### Fase 2 — Modo Aula en vivo (meses 5–7)
- [x] Modo Estudiante (unirse sin cuenta).
- [x] Servidor local del maestro + QR rotativo (URL local) + verificación de red.
- [x] Versión web del estudiante servida por el dispositivo del maestro, 100% offline.
- [ ] Descubrimiento por mDNS y detección de aislamiento de clientes. *(Aislamiento: hecho. mDNS: pospuesto.)*
- [x] Guardado local de respuestas y reenvío al reconectar.
- [x] Opción por examen: "Solo app" o "App o navegador".
- [x] Semáforo en vivo y reingreso con permiso.
- [ ] Bloqueo nativo: iOS/macOS (AAC), Android (lock task, FLAG_SECURE), Windows. *(Android y Windows: hechos. iOS/macOS: espera el permiso de Apple.)*
- [ ] Modo Tarea/Práctica (con aviso claro de que no es anti-trampa).
- [ ] Señales de integridad en el reporte.

**Criterios de salida:** un examen de 40 estudiantes en un aula sin internet, sin caídas, mezclando estudiantes con app y en navegador.

### Fase 3 — IA, premium completo y expansión (meses 8–12)
- [ ] Generar preguntas con IA (tema, PDF, foto).
- [ ] Corregir respuestas abiertas con IA (créditos).
- [ ] Banco compartido entre maestros.
- [ ] Planes de grupo.
- [ ] Segundo módulo de currículo (primer país fuera de RD) + inglés.

## 12. Métricas clave

- Maestros activos al mes (MAU).
- Exámenes creados por maestro al mes.
- Hojas escaneadas al mes y exactitud del escáner.
- Sesiones de Modo Aula al mes y estudiantes por sesión.
- Conversión de gratis a premium (meta: 3%).
- Retención de maestros a 30 y 90 días.
- Ingreso por maestro activo (anuncios + premium).

## 13. Riesgos

| Riesgo | Impacto | Mitigación |
|---|---|---|
| El escáner falla con hojas reales (luz, arrugas, fotocopias) | Alto | Set de prueba con hojas reales desde el inicio; pantalla de revisión manual. |
| Las APIs de bloqueo varían por plataforma y versión del sistema | Medio | Prometer solo lo que cada plataforma permite; el semáforo funciona aunque el bloqueo no. |
| Los maestros no pagan premium o no tienen tarjeta | Alto | Validar en el piloto; anuncio con recompensa; plan anual barato. |
| Pagos de anuncios bajos en Latinoamérica | Medio | El ingreso principal es premium; la expansión global sube el eCPM promedio. |
| Rechazo en las tiendas por la audiencia infantil | Medio | Lado del estudiante sin anuncios ni rastreo; declarar bien la audiencia. |
| La red del aula bloquea la conexión entre dispositivos (aislamiento de clientes) | Alto | Detectarlo al abrir la sesión; recomendar hotspot o router portátil. |
| La versión web es más fácil de burlar (sin bloqueo nativo) | Medio | Semáforo por cambio de pestaña y pantalla completa; el maestro puede exigir "Solo app". |
| El celular del maestro no aguanta 40 conexiones o cierra el servidor | Medio | Pantalla encendida y app al frente; recomendar laptop para grupos grandes; pruebas de carga. |
| Proyecto de una sola persona | Alto | Fases cortas con criterios de salida; no empezar la fase 2 sin cerrar la fase 1. |

## 14. Preguntas abiertas

- [ ] Nombre del producto y dominio.
- [x] ¿Una sola app con rol maestro/estudiante, o dos apps en las tiendas? → **Una sola app** con "Soy estudiante"; el modo estudiante no carga anuncios (decidido el 2026-11-17).
- [ ] Estructura exacta del currículo de RD (validar con documentos oficiales del MINERD y maestros).
- [ ] ¿Cómo pagarían los maestros en RD (tarjeta en la tienda, otro método)?
- [ ] ¿Cuál es el primer país después de RD?
- [ ] ¿Qué proveedor de IA y cuánto cuesta por corrección?

## 15. Glosario

- **Modo Aula:** examen en vivo con el maestro presente y el anti-trampa completo.
- **Modo Tarea / Práctica:** examen remoto, sin promesa de anti-trampa.
- **Semáforo:** indicador por estudiante en el panel del maestro (verde, amarillo, rojo).
- **Hoja de respuestas:** hoja impresa generada por la app con burbujas, marcadores y QR.
- **Módulo de currículo:** estructura del sistema educativo de un país (niveles, grados, áreas, competencias).
- **Servidor local:** servidor que corre en el dispositivo del maestro para el Modo Aula sin internet.
- **Versión web del estudiante:** el examen en el navegador, servido por el dispositivo del maestro; no requiere instalar la app.
- **Aislamiento de clientes:** configuración de algunas redes Wi-Fi que impide que los dispositivos se comuniquen entre sí.
