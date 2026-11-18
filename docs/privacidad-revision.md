# Revisión de privacidad: qué datos salen del dispositivo

Estado del código al 2026-11-17 (Fase 1 + Modo Aula). Sirve de base para la política de privacidad (`docs/legal/`) y para los formularios de las tiendas (Play Data safety y App Privacy de Apple).

## Datos que maneja la app

| Dato | Dónde vive | ¿Sale del dispositivo? |
|---|---|---|
| Nombre del maestro (opcional), preferencias | BD local (`app_preferences`) | No. Solo dentro de una copia de seguridad que el maestro exporta. |
| Grupos y estudiantes: nombre y número de lista | BD local | No. Solo en la copia de seguridad o en archivos que el maestro exporta (Excel/PDF). |
| Preguntas, exámenes, versiones, claves | BD local | No (ídem). |
| Respuestas y notas | BD local | No (ídem). |
| Foto enderezada de cada hoja escaneada | BD local (`submissions.scan_image`) | No. El maestro puede borrarla. |
| Fotos de la cámara al escanear | Memoria, solo durante la lectura | No se guardan ni se envían. |
| Eventos del semáforo del Modo Aula | BD local (`integrity_events`) | No. |
| Estado de Premium | BD local (fecha de la última confirmación de la tienda) | La compra la gestiona Google Play o App Store. |

## Conexiones de red

| Conexión | Cuándo | Qué viaja |
|---|---|---|
| **Modo Aula, solo red local** | Durante un examen en vivo | Examen y respuestas **cifrados** (AES-256-GCM) entre los celulares de los estudiantes y el equipo del maestro. Nunca sale a internet. La página web del estudiante se sirve sin cifrar (no hay HTTPS en una IP local); ver `docs/protocolo-modo-aula.md` §6. |
| **Tienda** (Google Play / App Store) | Al abrir Planes, comprar o restaurar | Lo que la tienda necesita para la compra. La app no ve datos de pago. |
| Ninguna otra | — | Hoy **no hay** analíticas, ni reporte de errores, ni backend, ni anuncios activos. |

## Estudiantes

- No tienen cuenta. De ellos solo hay nombre (o número de lista).
- En el Modo Aula, el navegador del estudiante guarda en `localStorage`: un id del estudiante, su clave de sesión, el contador de mensajes y sus respuestas. Se borran con los datos del navegador.
- **Sin anuncios, sin analíticas y sin identificadores publicitarios** del lado del estudiante (regla 2 de CLAUDE.md). La versión web del estudiante no incluye código de anuncios ni de compras.
- No se usa la cámara web ni el micrófono para vigilar (regla 3).

## Lo que cambiará y hay que revisar entonces

- **Anuncios (1.13):** AdMob solo del lado del maestro, con consentimiento (UMP) antes de cargar anuncios. Hay que declararlo en las tiendas y revisar la política de Familias de Google Play.
- **Backend y cuenta (1.11/1.12):** la copia en la nube y la sincronización enviarán los datos de la tabla de arriba al servidor. Requiere cifrado en tránsito (HTTPS), política de retención y borrado de cuenta.
- **Reporte de errores (1.15):** si Erick elige Sentry o Crashlytics, configurarlo sin datos personales y nunca en el modo estudiante.

## Permisos de Android

| Permiso | Para qué |
|---|---|
| `CAMERA` (del plugin de cámara) | Escanear hojas. |
| `INTERNET`, `ACCESS_NETWORK_STATE`, `ACCESS_WIFI_STATE` | Servir el Modo Aula en la red local y conectar con la tienda. |
| `com.android.vending.BILLING` (del plugin de compras) | Premium. |
