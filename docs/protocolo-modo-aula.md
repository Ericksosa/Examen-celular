# Protocolo del Modo Aula (v1)

> Estado: **implementado en la app y aprobado por Erick el 2026-11-17** (PLAN 2.0).
> Lo que esta versión todavía no hace está marcado como **Pendiente**.

## 1. Piezas

- **Servidor del maestro:** la app del maestro levanta un servidor `shelf` en la red local (puerto 8080, o el siguiente libre).
  - `GET /` y `GET /s`: sirven la versión web del estudiante (Flutter web empaquetado en la app, sin CDN).
  - `GET /ws`: WebSocket con el protocolo de abajo.
- **Cliente del estudiante:** la versión web (`lib/main_student.dart`). Con la app nativa, la misma UI se conecta igual: ruta `/student` ("Soy estudiante" en la bienvenida), que lee el QR con la cámara y envía `platform: app`.
- **Datos:** el servidor guarda todo en la BD del maestro.
  - `live_sessions`: una por examen en vivo.
  - `integrity_events`: los eventos del semáforo.
  - `submissions` con origen `live`: las respuestas, guardadas al momento.

## 2. Entrada

1. El panel muestra un QR con `http://<ip>:<puerto>/s#<token>`.
   - El `token` tiene 20 caracteres (unos 100 bits) y **rota cada 10 s**.
   - Va después de `#`: el navegador nunca manda esa parte por la red, así que quien escuche la red no lo ve.
   - Para **abrir la conexión** (`hello`), el servidor acepta los últimos 12 tokens (unos 2 minutos): una recarga de la página o un escaneo lento no dicen "código vencido".
   - **Entrada escribiendo (sin cámara):** debajo del QR, el panel muestra la dirección y un **código de 6 caracteres** que rota cada minuto (se acepta el actual y el anterior). Ver el paso 2b.
2. El navegador abre la página, lee el `token` y abre `ws://<mismo host>/ws`.
   - Envía en claro `hello` con `kid`, un id público del token (SHA-256), para que el maestro sepa qué clave usar.
   - Desde ahí, todo va cifrado (§6).
   - **2b. Con el código escrito:** el cliente pide la sal de la sesión con `hello {want: salt}` (respuesta en claro `salt {s}`; la sal no es secreta). Deriva la clave con PBKDF2-HMAC-SHA256 (20 000 iteraciones, sal de la sesión) y envía `hello {kid}`, donde `kid` sale de la clave, no del código. Si el maestro no reconoce el `kid`: `error: expired_token` y el estudiante escribe el código otra vez.
   - Si el token del QR ya es muy viejo, el cliente no se queda en un callejón sin salida: pasa a pedir el código.
3. El estudiante escribe su nombre y su número de lista y envía `join`.
   - El token (o código) se verifica **una sola vez, al abrir la conexión**: tardar escribiendo el nombre nunca lo vence.
4. El servidor busca el número de lista en el grupo del examen y lo pone en **esperando aprobación**.
   - Si el número no existe, rechaza con `error: unknown_student`.
   - Si el token venció antes de abrir la conexión, rechaza con `error: expired_token` (en el `hello`).
5. El maestro **aprueba**. El servidor responde `approved` con:
   - `sid`, un id público del estudiante;
   - `key`, la **clave propia** del estudiante (AES-256 aleatoria). Desde ese momento, el estudiante usa esa clave para todo y para reconectarse;
   - el examen de **su versión**: A, B, C, D alternadas por posición en la lista, igual que en papel.
   - El examen va sin la clave: la clave nunca sale del dispositivo del maestro.

## 3. Mensajes (JSON, campo `t` = tipo)

| Dirección | `t` | Campos | Notas |
|---|---|---|---|
| E→M | `hello` | `kid` (entrar), `sid` (reconectar) o `want: salt` (pedir la sal del código) | **En claro.** El único mensaje sin cifrar. |
| M→E | `salt` | `s` | **En claro.** Sal de la sesión para el código escrito. |
| E→M | `join` | `name`, `listNumber`, `platform` (`web`/`app`) | Cifrado con la clave del token. |
| E→M | `answer` | `q` (posición en su versión), `o` (opción o `null`) | Idempotente: la última gana. |
| E→M | `answers` | `a`: lista completa | Se envía al reconectar; reemplaza todo. |
| E→M | `hb` | `q` (pregunta actual), `lock` (`on`/`partial`/`none`) | Heartbeat cada 3 s. `lock`: bloqueo nativo (`docs/bloqueo-nativo.md`). |
| E→M | `event` | `kind`: `blur`, `hidden`, `fullscreen_exit`, `visible`, `split_screen` | `split_screen` (app Android: pantalla dividida, ventana libre o PiP) bloquea como `hidden`. |
| E→M | `submit` | | Entregar. |
| M→E | `info` | `title`, `group`, `questions`, `minutes` | Al conectar: datos para la pantalla de unirse. |
| M→E | `waiting` | `reason`: `join` / `reentry` | |
| M→E | `approved` | `sid`, `key`, `version`, `exam`: `{questions:[{stem, options}], allowBack, secondsPerQuestion}`, `endsAt`, `answers`, `lastSeq` | `answers` va al reconectar. |
| M→E | `ack` | `q` | La respuesta quedó en el dispositivo del maestro. |
| M→E | `time` | `endsAt` (ms epoch del maestro) y `now` | Al cambiar el tiempo (+5 min). |
| M→E | `ended` | | Examen terminado o entregado. |
| M→E | `kicked` | | |
| M→E | `error` | `code` | `expired_token`, `unknown_student`, `bad_secret`, `session_closed`, `bad_message`, `other_network` (en claro, antes del `hello`, y se cierra), `app_only`. |

El cliente calcula el reloj con `endsAt - now` del maestro, para no depender de su propia hora.

## 4. Estados del estudiante y semáforo

`waiting` → (aprobar) → `active` → (`submit` o fin) → `done`.

| Situación | Color | Texto en el panel |
|---|---|---|
| Heartbeat al día y sin eventos | 🟢 | `App · 14/20` / `Navegador · 11/20` |
| `blur` o `fullscreen_exit` (salió un momento) | 🟡 | `Salió hace 8 s` |
| Sin heartbeat por más de 8 s | 🟡 | `Sin señal 12 s` |
| `hidden` (cambió de pestaña o de app) | 🔴, y queda **bloqueado** | `Cambió de app · 1 min` |
| Sin heartbeat por más de 60 s | 🔴 | `Sin señal 1 min` |

- Un estudiante bloqueado ve "Pídele a tu maestra que te deje volver".
- En el panel, el estudiante bloqueado aparece en "Esperando tu aprobación" con **Permitir**.
- `visible` vuelve a verde solo si no estaba bloqueado.
- Cada evento se guarda en `integrity_events`.

## 5. Guardado y reconexión

- **Estudiante:** cada respuesta se guarda primero en `localStorage` y después se envía. Si se cae la red, al reconectar envía `hello` con su `sid` y luego `answers` con todo.
- **Maestro:** cada `answer` actualiza al momento la `submission` (origen `live`, `sheet_id = live-<student_id>`). La nota se calcula con la clave de la versión, igual que en papel, y aparece en Resultados.

## 6. Seguridad

**Cifrado:** AES-256-GCM (librería `pointycastle`, en Dart puro: funciona en el navegador por `http://`, donde WebCrypto no está disponible).

- **Trama:** `{"e": base64(nonce de 12 bytes ‖ texto cifrado ‖ etiqueta de 16 bytes)}`, con datos asociados `examen-aula-v1`. Si alguien cambia un byte, la etiqueta no coincide y la trama se descarta.
- **Clave del token:** HKDF-SHA256(token, sal `examen-aula-v1`, info `token`). Sirve solo para `info`, `join` y las respuestas antes de la aprobación.
- **Clave del estudiante:** 32 bytes aleatorios, enviados dentro de `approved` (cifrado con la clave del token). Todo lo demás usa esta clave.
  - Alguien que solo vio el QR **no puede responder ni reconectarse** como otro estudiante.
- **Repeticiones:** cada mensaje cifrado lleva `n`.
  - El maestro descarta los mensajes del estudiante cuyo `n` no sea mayor que el último recibido (`lastSeq`). El estudiante guarda su contador en `localStorage`.
  - El estudiante descarta los del maestro con `n` repetido en la misma conexión.
- **En claro solo viajan:** `hello` (con `kid` o `sid`, que no revelan claves) y los errores anteriores al saludo.
- **Además:** aprobación del maestro, la clave de respuestas nunca sale del dispositivo del maestro, y solo se aceptan números de lista del grupo.
- **Límite conocido del código escrito:** tiene unos 30 bits. Quien capture en la red el `join` cifrado con el código podría adivinarlo probando códigos, pero cada intento cuesta 20 000 iteraciones de PBKDF2 con la sal de esa sesión: en un portátil, horas; con una tarjeta gráfica potente, del orden de decenas de minutos. Con eso podría leer la aprobación de ese estudiante y hacerse pasar por él; para entrar por su cuenta igual necesita la aprobación del maestro. Es un riesgo bajo en un aula, pero el QR (100 bits) sigue siendo la vía más segura. El QR (100 bits) sigue siendo la vía más segura.
- **Límite conocido:** la página web y su código se sirven sin cifrar (no hay HTTPS en una IP local sin certificado). Alguien en la red podría modificarlos en tránsito; para eso haría falta además que esté activo durante el examen. Queda documentado para la prueba en aula.

## 7. Red y opciones del examen

- **Misma red:** el servidor solo acepta el WebSocket de direcciones privadas con los dos primeros números iguales a los de una dirección del maestro (/16; Dart no da la máscara). Las demás reciben `error: other_network`. `127.x` se acepta (el propio dispositivo).
- **Aislamiento de clientes:** si a los 45 s de abrir la sesión ningún otro dispositivo pidió nada al servidor, el panel avisa y recomienda hotspot o router portátil.
- **Solo app:** `join` con `platform` distinto de `app` recibe `error: app_only`. La plataforma la declara el cliente: deja fuera al navegador honesto, no a un cliente modificado.
- **Tiempo por pregunta:** `approved.exam.secondsPerQuestion` (o `null`). Con límite, `allowBack` va en `false` y la app del estudiante pasa sola a la siguiente (o entrega en la última). Al reconectar, el reloj de la pregunta vuelve a empezar; el maestro ve la reconexión.

## 8. Pendiente (fuera de esta versión)

- mDNS.
- Bloqueo nativo en iOS/macOS (permiso de Apple).
