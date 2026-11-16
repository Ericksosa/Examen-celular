# PLAN.md — Plan de ejecución

> Plan detallado para construir **Examen en Celular** de principio a fin.
> Fuente de verdad del producto: `VISION.md`. Reglas de código: `CLAUDE.md`.
> Este archivo es el **tablero de trabajo**: Claude Code lo sigue en orden y marca cada tarea al terminarla.

---

## 0. Cómo ejecutar este plan

### Ciclo de cada tarea
1. **Leer** la tarea completa, `VISION.md` y `CLAUDE.md`.
2. **Proponer** un plan corto (archivos, modelos, dependencias nuevas). Si la tarea está marcada 🛑, **detenerse y esperar aprobación**. Si no, continuar.
3. **Implementar** solo lo que pide la tarea.
4. **Probar:** tests unitarios y de widgets indicados en la tarea.
5. **Verificar** (todas deben pasar):
   - `app/`: `dart run build_runner build`, `flutter analyze` (0 advertencias), `flutter test`, `flutter build web`, `flutter build apk --debug`, `flutter build windows`.
   - `backend/` (cuando exista): `php artisan test`, `./vendor/bin/pint --test`.
6. **Marcar** la casilla de la tarea aquí y la equivalente en `VISION.md` §11.
7. **Commit** con Conventional Commits, uno por tarea o subtarea lógica.
8. Pasar a la siguiente tarea.

### Reglas
- **Orden:** seguir las tareas en el orden del plan. No saltarse una tarea salvo que esté bloqueada.
- **Bloqueos:** si una tarea necesita algo de Erick (cuentas, llaves, fotos, decisiones), anotarlo en §5 *Registro de bloqueos*, avisar y continuar con la siguiente tarea que no dependa de ella.
- **🛑 = punto de parada:** requiere decisión o acción de Erick antes de implementar.
- **Nunca** inventar llaves, IDs de anuncios, credenciales ni contenido curricular oficial. Usar placeholders claramente marcados (`TODO(erick): ...`).
- **Nunca** romper las reglas del producto de `CLAUDE.md` (offline-first, sin anuncios para estudiantes, sin cámara web, currículo como datos, i18n, sin integración con WisEdu).
- Cada fase termina con su **revisión de cierre**: todos los criterios de salida verificados y un resumen para Erick.

### Definición de terminado (para toda tarea)
- Funciona **sin internet** (salvo lo que por naturaleza requiere backend: login, sync, compras).
- Todos los textos visibles en `app_es.arb`.
- Tests de la lógica nueva.
- Verificaciones del paso 5 en verde.
- Sin `TODO` sin dueño: todo pendiente lleva `TODO(erick)` o `TODO(fase-N)`.

---

## 1. Estado actual

- [x] Estructura del repositorio, `VISION.md`, `CLAUDE.md`, `docs/factibilidad.md`.
- [x] App Flutter creada (Android, iOS, Windows, macOS, web), `lib/core/` (tema, router, i18n, BD vacía), carpetas de `lib/features/`.
- [x] Riverpod con generador, Drift (incluido web sin CDN), builds de web/Android/Windows verdes.
- [x] Fuente Noto Sans local; web probada sin conexión.
- [x] Prototipo del escáner (hoja de respuestas PDF + lectura).
- [ ] **Pendiente:** confirmar exactitud ≥ 99% con fotos reales (tarea 1.0).

---

## 2. Fase 1 — Primera versión

**Objetivo:** crear exámenes, imprimirlos con hoja de respuestas y corregirlos con la cámara, sin internet, con currículo de RD, anuncios para el maestro y premium.

**Criterios de salida de la fase:**
- Escáner ≥ 99% de burbujas bien leídas en el set de fotos reales.
- Flujo completo sin internet: grupo → examen → versiones → PDF → escanear → notas → exportar.
- 20 maestros piloto en RD usándolo en exámenes reales (acción de Erick).

### 1.0 Cerrar el escáner
- [ ] Correr el test de exactitud con las fotos reales de `app/test/fixtures/sheets/` (necesita las fotos y el archivo de respuestas reales de Erick 🛑 si no están).
- [ ] Reporte en `docs/escaner-exactitud.md`: % de burbujas bien leídas, hojas fallidas y causa. *(Hecho con las sintéticas; falta la sección de fotos reales.)*
- [ ] Si < 99%: ajustar umbrales/algoritmo y repetir. No avanzar a 1.7 hasta pasar.
- [ ] Casos obligatorios: lápiz, bolígrafo, burbuja a medias, borrada, doble marca, arrugada, fotocopia, poca tinta, sombra, ángulo.
**Criterio:** ≥ 99% y ninguna doble marca leída como respuesta válida (debe quedar como "dudosa").

### 1.1 Grupos y estudiantes (`features/groups`)
- [x] Tablas Drift: `groups` (id UUID, nombre, grado, área, año escolar, archivado, timestamps, `deleted_at`), `students` (id UUID, group_id, nombre, número de lista, timestamps, `deleted_at`).
- [x] **Todas las tablas sincronizables** usan UUID generado en el cliente, `updated_at` y borrado lógico (`deleted_at`). Aplicar este patrón al resto del plan.
- [x] Pantallas: lista de grupos, crear/editar/archivar grupo, detalle con estudiantes, agregar/editar/eliminar estudiante, reordenar número de lista.
- [x] Importar estudiantes desde Excel (.xlsx) y CSV con vista previa, mapeo de columnas y reporte de filas descartadas.
- [x] Tests: importación con columnas en otro orden, filas vacías, duplicados, tildes y ñ, archivos de 200+ filas.
**Criterio:** crear un grupo con 40 estudiantes importados desde Excel sin internet.

### 1.2 Módulos de currículo (`features/curriculum`)
- [x] Tablas Drift: `curriculum_modules` (id, país, nombre, versión, idioma), `curriculum_nodes` (id, module_id, parent_id, tipo: nivel/ciclo/grado/área/competencia/indicador, código, nombre, orden).
- [x] Formato de módulo como **JSON en assets** (`assets/curriculum/<pais>.json`) + cargador que lo importa a Drift en el primer arranque y al actualizar versión.
- [x] Módulo **genérico** (materias y grados universales) para países sin módulo.
- [ ] Módulo **RD**: solo estructura de niveles, ciclos, grados y áreas. Competencias e indicadores **vacíos** con `TODO(erick): validar con documentos oficiales del MINERD` 🛑 (no inventar contenido curricular). *(Estructura en borrador hecha en `assets/curriculum/do.json`; falta la validación de Erick, ver §5.)*
- [ ] Selector de país/currículo en el onboarding (se usa en 1.10). *(Listo el proveedor `curriculumModulesProvider`; la pantalla se hace en 1.10.)*
- [x] Documentar el formato en `docs/formato-curriculo.md` para agregar países sin tocar código.
- [x] Tests: carga del JSON, árbol consistente, actualización de versión sin perder datos del maestro.

### 1.3 Banco de preguntas (`features/question_bank`)
- [x] Tabla `questions`: id, autor, tipo (`multiple_choice`, `true_false` en fase 1), enunciado, opciones (JSON), respuesta correcta, puntos por defecto, `curriculum_node_ids`, visibilidad (privada; compartida queda para fase 3), timestamps.
- [x] Editor de pregunta: enunciado con texto enriquecido básico (negrita, cursiva, símbolos matemáticos comunes), 2–6 opciones, imagen opcional (desde galería o cámara, guardada localmente).
- [x] Etiquetado con nodos del currículo (grado, área, competencia si existe).
- [x] Lista con búsqueda y filtros (grado, área, tipo, etiqueta).
- [x] Duplicar y eliminar preguntas.
- [x] Tests: validación (al menos una correcta, opciones no vacías), filtros.

### 1.4 Editor de exámenes (`features/exams`)
- [x] Tablas: `exams` (id, teacher, group_id, título, instrucciones, modo: `printed` en fase 1, puntaje total, escala, estado: borrador/listo/corregido, timestamps), `exam_questions` (exam_id, question_id, orden, puntos). *(El puntaje total no se guarda: se calcula sumando `exam_questions.points`.)*
- [x] Crear examen: elegir grupo, título, instrucciones; agregar preguntas desde el banco o crear nuevas en el momento (se guardan en el banco).
- [x] Reordenar preguntas, asignar puntos, ver puntaje total.
- [x] Vista previa del examen.
- [x] Límite del plan gratis aplicado vía un servicio de "entitlements" (ver 1.14; en esta tarea solo el gancho, sin compras).
- [x] Tests: puntaje total, reordenamiento, edición de una pregunta compartida entre exámenes.

### 1.5 Versiones A/B/C/D (`features/exams`)
- [ ] Tabla `exam_versions`: id, exam_id, letra, semilla, orden de preguntas, orden de opciones por pregunta, clave de respuestas.
- [ ] Barajado **determinista** con semilla (misma semilla = misma versión, en cualquier dispositivo).
- [ ] Opciones de barajado: solo preguntas, solo opciones, ambas; fijar preguntas que no deben moverse.
- [ ] Clave de respuestas por versión.
- [ ] Tests: determinismo, que ninguna versión pierda o duplique preguntas, clave correcta tras barajar.

### 1.6 Impresión (`features/print`)
- [ ] PDF del examen por versión (encabezado con nombre, grupo, fecha, versión).
- [ ] PDF de hojas de respuestas: **una por estudiante** del grupo con su nombre y QR (examen, versión, estudiante); asignación de versiones alternada o aleatoria.
- [ ] Hojas en blanco extra (QR sin estudiante; se asignan al escanear).
- [ ] Clave de respuestas imprimible para el maestro.
- [ ] Soporte de hasta 100 preguntas por hoja (varias columnas/páginas) — validar con el escáner.
- [ ] Tamaños carta y A4.
- [ ] Imprimir o compartir (Android/iOS/Windows/macOS); en web, descargar.
- [ ] Tests: QR decodifica a los datos correctos; número de páginas esperado.

### 1.7 Escaneo integrado (`features/scanner`)
- [ ] Sesión de escaneo por examen: escaneo continuo de una pila de hojas (detectar hoja nueva, evitar repetir la misma).
- [ ] Asignación automática por QR; hojas en blanco → elegir estudiante.
- [ ] Hoja ya escaneada → avisar y preguntar si reemplazar.
- [ ] Pantalla de revisión: imagen recortada con burbujas detectadas superpuestas; tocar para corregir manualmente; dudosas resaltadas.
- [ ] Guardar la imagen recortada (para auditoría) con opción de borrar.
- [ ] Funciona en Android, iOS y Windows (cámara web del PC para escanear) — web no requerida.
- [ ] Rendimiento: < 1 s por hoja en Android de gama media.
**Criterio:** escanear 40 hojas seguidas sin salir de la pantalla.

### 1.8 Corrección y notas (`features/grading`)
- [ ] Tabla `submissions`: id, exam_version_id, student_id, respuestas, puntaje, nota, origen (`scanner`), dudosas, timestamps.
- [ ] Cálculo de puntaje y nota con escala configurable (0–100 por defecto; mínimo de aprobación configurable).
- [ ] Recalcular notas si el maestro cambia la clave o anula una pregunta.
- [ ] Tests: escalas, preguntas anuladas, cambio de clave, preguntas sin responder.

### 1.9 Reportes y exportación (`features/reports`)
- [ ] Reporte por examen: lista de estudiantes con nota, promedio, máxima, mínima, distribución, aprobados/reprobados.
- [ ] Análisis por pregunta: % de aciertos, opción más elegida entre los que fallaron, ordenado de peor a mejor.
- [ ] Análisis por competencia (si las preguntas tienen etiqueta).
- [ ] Reporte por estudiante: sus respuestas vs. la clave.
- [ ] Exportar a Excel (.xlsx) y PDF.
- [ ] Tests: cálculos estadísticos, exportación abre y tiene las columnas esperadas.

### 1.10 Onboarding y ajustes (`core` / `features/settings`)
- [ ] Primer arranque: idioma, país/currículo, nombre del maestro, explicación de 3 pantallas.
- [ ] Ajustes: idioma, currículo, escala de notas por defecto, tamaño de papel, tema claro/oscuro.
- [ ] Respaldo/exportación local de todos los datos (archivo) e importación.

### 1.11 Backend Laravel (`backend/`) 🛑
🛑 Antes de empezar, Erick decide: **hosting** del backend y si la cuenta es **opcional** (recomendado: la app funciona sin cuenta; la cuenta sirve para respaldo, sincronización y premium).
- [ ] Crear proyecto Laravel; MySQL; Sanctum; Pest; Pint; `.env.example` sin secretos.
- [ ] Auth: registro/login con correo y contraseña, verificación de correo, recuperar contraseña.
- [ ] Login con Google y Apple 🛑 (requiere credenciales de Erick; dejar listo con `TODO(erick)`).
- [ ] API `/api/v1`: perfil del maestro.
- [ ] **Sincronización:** endpoints `pull` (cambios desde un `updated_at`) y `push` (lote de cambios) para groups, students, questions, exams, exam_questions, exam_versions, submissions. Estrategia: UUID del cliente, last-write-wins por `updated_at`, borrado lógico.
- [ ] Almacenamiento de imágenes de preguntas (S3 compatible; local en desarrollo).
- [ ] Rate limiting y validación con Form Requests.
- [ ] Tests Pest de auth y sync (conflictos, borrados, lotes grandes).
- [ ] `docs/api.md` con los endpoints.

### 1.12 Cuenta y sincronización en la app (`features/auth`, `core/sync`)
- [ ] Pantallas de registro, login, recuperar contraseña; botón "Respaldar mis datos" que invita a crear cuenta.
- [ ] Al iniciar sesión por primera vez: subir datos locales existentes.
- [ ] Sincronización en segundo plano cuando hay internet; indicador de estado (sincronizado, pendiente, error).
- [ ] La app sigue funcionando completa sin sesión y sin internet.
- [ ] Tests: cola de cambios offline, reintentos, conflicto entre dos dispositivos.

### 1.13 Anuncios (`features/ads`) 🛑
🛑 Erick crea la cuenta de AdMob y entrega los IDs de app y de bloques. Hasta entonces, usar **IDs de prueba** de Google.
- [ ] `google_mobile_ads` en Android e iOS (Windows/macOS/web sin anuncios por ahora).
- [ ] Banner en el panel del maestro; anuncio de pantalla completa al terminar una sesión de escaneo o una exportación (máximo 1 cada X minutos, configurable).
- [ ] Anuncio con recompensa: desbloquear una vez una función premium.
- [ ] Consentimiento (UMP/GDPR) antes de cargar anuncios.
- [ ] **Garantía:** ningún anuncio en el modo estudiante. Test que falle si se intenta cargar un anuncio fuera del modo maestro.
- [ ] Usuarios premium: cero anuncios.

### 1.14 Premium y suscripciones (`features/subscription`) 🛑
🛑 Erick decide **RevenueCat o `in_app_purchase`**, crea los productos en las tiendas (2.99/mes, 24.99/año) y confirma los límites del plan gratis.
- [ ] Servicio de "entitlements" central: `isPremium`, límites (3 exámenes activos, 40 estudiantes por examen, análisis básico).
- [ ] Pantalla de planes (paywall) que aparece al chocar con un límite.
- [ ] Compra, restaurar compras, estado de la suscripción.
- [ ] Validación de compras en el backend (webhook/endpoint) y guardado en `subscriptions`.
- [ ] Funciona offline: el último estado conocido se respeta por un período de gracia.
- [ ] Tests: límites, expiración, período de gracia.

### 1.15 Calidad y endurecimiento
- [ ] Estados vacíos, de carga y de error en todas las pantallas.
- [ ] Accesibilidad: tamaños de letra del sistema, contraste, etiquetas para lectores de pantalla.
- [ ] Rendimiento en Android de gama media (listas largas, PDF de 40 hojas).
- [ ] Reporte de errores 🛑 (Erick elige: Sentry, Crashlytics o ninguno). Nunca en modo estudiante.
- [ ] Política de privacidad y términos (borrador en `docs/legal/` para que Erick revise) 🛑.
- [ ] Revisión de privacidad: qué datos salen del dispositivo y cuándo.

### 1.16 Preparar el lanzamiento 🛑
🛑 Requiere: nombre final del producto, ícono, cuentas de Google Play (US$25) y Apple Developer (US$99/año), dominio.
- [ ] Ícono, splash, nombre de la app; cambiar `com.examenencelular` al identificador final.
- [ ] Builds de release firmados (Android); iOS/macOS en la nube (Codemagic) con `codemagic.yaml`.
- [ ] Ficha de las tiendas en español: textos y capturas.
- [ ] Declarar audiencia y anuncios en Play Console de forma coherente con la política de Familias.
- [ ] Pista de pruebas internas / TestFlight para el piloto.
- [ ] Checklist del piloto con 20 maestros en `docs/piloto.md` (qué medir, cómo recoger feedback).

### Revisión de cierre de la Fase 1
- [ ] Verificar los criterios de salida de la fase.
- [ ] Resumen para Erick: qué se hizo, qué quedó pendiente, bloqueos abiertos, métricas del escáner.

---

## 3. Fase 2 — Modo Aula en vivo (sin internet) y Modo Tarea

**Objetivo:** examen digital en vivo en el aula, sin internet, con estudiantes en la app o en el navegador, semáforo y anti-trampa.

**Criterio de salida:** un examen de 40 estudiantes en un aula sin internet, sin caídas, mezclando app y navegador.

### 2.0 Especificación del protocolo 🛑
- [ ] Escribir `docs/protocolo-modo-aula.md` **antes de programar**: mensajes WebSocket (unirse, aprobado, examen, respuesta, ack, heartbeat, evento de integridad, reingreso, fin), estados de la sesión y del estudiante, rotación del token, derivación de la clave de sesión y cifrado, reconexión.
- [ ] 🛑 Erick aprueba la especificación.

### 2.1 Modo estudiante (`features/student`)
- [ ] Pantalla de unirse: escanear QR o escribir código; nombre o número de lista.
- [ ] Pantalla de examen: una pregunta a la vez, navegación según configuración (con o sin volver atrás), temporizador, progreso, entregar.
- [ ] Guardado local de cada respuesta antes de enviarla (Drift en la app; almacenamiento del navegador en web).
- [ ] Sin anuncios, sin analíticas, sin identificadores publicitarios.
- [ ] La misma UI compila para app y para web.

### 2.2 Servidor local del maestro (`features/live_session/server`)
- [ ] Servidor `shelf` + WebSocket dentro de la app del maestro (Android, iOS, Windows, macOS).
- [ ] Sirve el build web del estudiante empaquetado en la app (sin CDN).
- [ ] Mantener pantalla encendida y avisar si la app pasa a segundo plano.
- [ ] Prueba de carga con 40 clientes simulados (script en `tools/`).

### 2.3 Conexión y descubrimiento
- [ ] QR rotativo con URL local (`http://<ip>:<puerto>/s/<token>`), rota cada ~10 s.
- [ ] Descubrimiento mDNS (`_examen._tcp`) como respaldo; dirección corta para escribir a mano.
- [ ] Detección de aislamiento de clientes al abrir la sesión, con aviso y recomendaciones (hotspot, router).
- [ ] Verificación de misma subred.
- [ ] Permisos: `NSLocalNetworkUsageDescription` (iOS/macOS), configuración de red local en Android.

### 2.4 Seguridad de la sesión
- [ ] Implementar cifrado y rotación según `docs/protocolo-modo-aula.md`.
- [ ] Rechazar conexiones con token vencido; impedir que un cliente se haga pasar por el maestro.
- [ ] Tests del protocolo (mensajes alterados, repetidos, fuera de orden).

### 2.5 Panel del maestro en vivo (`features/live_session/panel`)
- [ ] Lista de estudiantes con semáforo (verde, amarillo, rojo) y etiqueta "App" / "Navegador".
- [ ] Aprobar entradas y reingresos; expulsar; extender tiempo; terminar examen.
- [ ] Configuración por examen: "Solo app" o "App o navegador"; con o sin volver atrás; tiempo total o por pregunta.

### 2.6 Eventos de integridad
- [ ] App: ciclo de vida (segundo plano), multiventana/pantalla dividida, pérdida de red.
- [ ] Web: `visibilitychange`, `blur`, salir de pantalla completa.
- [ ] Heartbeat cada pocos segundos; umbrales para amarillo y rojo configurables.
- [ ] Registro en `integrity_events`.

### 2.7 Bloqueo nativo 🛑
- [ ] Android: lock task / screen pinning, `FLAG_SECURE`.
- [ ] iOS/macOS: Automatic Assessment Configuration. 🛑 Probablemente requiere solicitar a Apple el permiso correspondiente (entitlement); verificar y preparar la solicitud para Erick.
- [ ] Windows: pantalla completa y medidas disponibles; documentar límites.
- [ ] Si el bloqueo falla o no está disponible, el semáforo sigue funcionando y el panel lo indica.

### 2.8 Entrega, corrección y sincronización
- [ ] Reenvío de respuestas al reconectar; confirmación (ack) por respuesta.
- [ ] Corrección en el dispositivo del maestro al terminar; las notas entran al mismo sistema de `submissions` (origen `live`).
- [ ] Sincronización con el backend cuando haya internet.

### 2.9 Modo Tarea / Práctica (remoto, con internet)
- [ ] Sesiones por backend con Reverb; unirse con código desde cualquier lugar.
- [ ] Aviso visible: "No es para evaluaciones importantes; no evita la trampa".
- [ ] Fecha límite, intentos, preguntas al azar.

### 2.10 Señales de integridad en el reporte
- [ ] Tiempos de respuesta anómalos.
- [ ] Pares de estudiantes con respuestas incorrectas idénticas por encima de un umbral.
- [ ] Resumen de eventos del semáforo por estudiante.
- [ ] Redactado como "señales", nunca como acusación.

### 2.11 Prueba en aula real 🛑
- [ ] Guía de prueba en `docs/prueba-aula.md`.
- [ ] 🛑 Erick hace la prueba con 40 estudiantes (o la mayor cantidad posible) sin internet y reporta resultados.

### Revisión de cierre de la Fase 2
- [ ] Verificar el criterio de salida y resumen para Erick.

---

## 4. Fase 3 — IA, premium completo y expansión

### 3.1 Más tipos de pregunta
- [ ] Emparejar, respuesta corta, desarrollo (en digital; en impreso, desarrollo se califica a mano y se ingresa la nota).

### 3.2 Proveedor de IA 🛑
- [ ] 🛑 Erick elige proveedor y presupuesto por corrección.
- [ ] Capa de abstracción en el backend (la app nunca guarda llaves de IA).
- [ ] Créditos de IA: saldo, consumo, compra de paquetes.

### 3.3 Generar preguntas con IA
- [ ] Desde un tema, un PDF o una foto de una página.
- [ ] El maestro revisa y edita antes de guardar en el banco.
- [ ] Etiquetado sugerido con el currículo.

### 3.4 Corregir respuestas abiertas con IA
- [ ] Rúbrica definida por el maestro; propuesta de nota + justificación.
- [ ] El maestro aprueba o cambia cada nota.

### 3.5 Banco compartido
- [ ] Publicar preguntas como compartidas; buscar en el banco comunitario por currículo.
- [ ] Reportar contenido inapropiado; moderación básica.

### 3.6 Planes de grupo
- [ ] Un administrador compra N licencias premium y las asigna a maestros por correo.

### 3.7 Expansión 🛑
- [ ] 🛑 Erick elige el primer país después de RD.
- [ ] Segundo módulo de currículo + traducción al inglés (`app_en.arb`) y, después, portugués.
- [ ] Revisar textos de las tiendas por idioma.

### Revisión de cierre de la Fase 3
- [ ] Resumen para Erick y propuesta de siguiente etapa (marketplace de bancos, más países).

---

## 5. Registro de bloqueos (lo mantiene Claude Code)

| Fecha | Tarea | Qué falta | Quién | Estado |
|---|---|---|---|---|
| 2026-11-16 | 1.0 (y por lo tanto 1.7) | ≥ 30 fotos reales de hojas llenadas a mano en `app/test/fixtures/sheets/real/`, cada una con su `.json` de respuestas (ver el README de esa carpeta). Las sintéticas ya pasan: 100 % de burbujas, 0 errores silenciosos (`docs/escaner-exactitud.md`). | Erick | Abierto |
| 2026-11-16 | 1.2 (y 1.3 para etiquetar con competencias) | Validar `app/assets/curriculum/do.json` con documentos oficiales del MINERD y 2–3 maestros: niveles, ciclos, grados y áreas; Nivel Inicial; modalidades de Secundario 2.º ciclo; Lenguas Extranjeras en Primario; competencias e indicadores. Pendientes en el campo `_todo` del archivo. | Erick | Abierto |

## 6. Lo que necesita Erick (resumen)

| Cuándo | Qué |
|---|---|
| Tarea 1.0 | Fotos reales de hojas marcadas + archivo con las respuestas reales |
| Tarea 1.2 | Validar la estructura del currículo de RD (documentos del MINERD y 2–3 maestros) |
| Tarea 1.11 | Hosting del backend; confirmar cuenta opcional |
| Tarea 1.11 | Credenciales de Google y Apple Sign-In |
| Tarea 1.13 | Cuenta de AdMob e IDs de bloques |
| Tarea 1.14 | RevenueCat o `in_app_purchase`; productos creados en las tiendas |
| Tarea 1.15 | Herramienta de reporte de errores; revisar política de privacidad |
| Tarea 1.16 | Nombre final, ícono, dominio, cuentas de Google Play y Apple Developer |
| Fase 1 | Conseguir 20 maestros piloto |
| Tarea 2.0 | Aprobar el protocolo del Modo Aula |
| Tarea 2.7 | Solicitud a Apple para el modo examen (si aplica) |
| Tarea 2.11 | Prueba en aula real |
| Tarea 3.2 | Proveedor de IA y presupuesto |
| Tarea 3.7 | Primer país después de RD |
