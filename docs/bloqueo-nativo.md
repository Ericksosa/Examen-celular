# Bloqueo nativo del Modo Aula (PLAN 2.7)

Qué hace la app del estudiante cuando el maestro lo aprueba y empieza el examen, y qué **no** puede hacer. El semáforo (eventos de foco y heartbeat) funciona siempre, haya bloqueo o no.

## Estado que ve el maestro

Cada heartbeat (3 s) lleva `lock`: `on`, `partial` o `none`. Si un estudiante de la app no está en `on`, su tarjeta del panel dice **"App sin bloqueo"** en lugar de "App". El navegador nunca tiene bloqueo (solo pantalla completa, y salir de ella es un evento).

## Android

- `FLAG_SECURE`: no se pueden tomar capturas ni grabar la pantalla; la app sale en blanco en "Recientes".
- **Fijar la app** (`startLockTask`): sin ser administrador del dispositivo, Android **le pregunta al estudiante** si acepta fijarla.
  - Si no acepta, o la función está apagada en ese teléfono: estado `partial` → "App sin bloqueo".
  - Puede desfijarla (Atrás + Recientes): el siguiente heartbeat lo informa y, si sale de la app, el semáforo lo marca en rojo.
- Pantalla dividida, ventana libre o PiP: evento `split_screen`, bloquea como cambiar de app.
- Bloqueo total sin preguntar (kiosco) requiere que el teléfono sea administrado por el centro (*device owner*): fuera del alcance de una app que el maestro usa sola.

## Windows

- Pantalla completa sin bordes, siempre encima, en el monitor donde está la ventana.
- Se bloquean las teclas que cambian de app: Win, Alt+Tab, Alt+Esc, Ctrl+Esc, Alt+F4.
- La ventana se excluye de capturas y grabaciones (Windows 10 versión 2004 o más nueva).
- **No se puede bloquear:** Ctrl+Alt+Supr, el Administrador de tareas, un segundo monitor ni otra cuenta de usuario. Si la ventana pierde el foco, el semáforo lo marca.
- Si la app se cierra de golpe, el bloqueo de teclas se va con ella: el teclado nunca queda bloqueado.

## iOS / iPadOS / macOS — pendiente 🛑

- Apple ofrece **Automatic Assessment Configuration** (`AEAssessmentSession`): bloquea el dispositivo durante un examen (sin otras apps, sin capturas, sin dictado, etc.).
- Requiere un permiso especial (*entitlement* `com.apple.developer.automatic-assessment-configuration`) que Apple da **a pedido**, con la cuenta de Apple Developer. Erick debe solicitarlo cuando tenga la cuenta (`docs/pendientes-erick.md` #15). Verificar el formulario vigente en el portal de Apple Developer antes de enviarlo.
- Datos para la solicitud: nombre de la app, identificador (`com.examenencelular…`, final en 1.16), descripción ("exámenes en el aula, sin internet, para maestros; el estudiante no tiene cuenta"), y que se usa solo durante un examen aprobado por el maestro.
- Hasta tenerlo: en iPhone/iPad/Mac la app manda `lock: none` ("App sin bloqueo") y queda el semáforo.
- Se compila y prueba en la nube (Codemagic): no hay Mac en el desarrollo.
