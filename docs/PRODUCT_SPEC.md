# Tarro Sorpresa — v1.2

## Concepto
App iOS nativa minimalista. Tarro de cristal 3D inspirado en animación cinematográfica. Dos acciones principales: escribir y extraer al azar; selección táctil directa de papeles. Cada mensaje se dobla dos veces y cae físicamente en el tarro. Mostrar remitente (salvo anonimato), favorito y fecha de envío al abrirlo; permitir respuesta.

## Decisiones aprobadas (24)
- Física 3D, acelerómetro, apertura de tapa, desplegado en dos etapas, sonidos suaves desactivables, háptica y luz de llegada.
- Mensajes sin leer, sorteo priorizando no leídos, favoritos por pulsación prolongada, envíos programados, mensajes propios, anonimato, máximo 500 caracteres, confirmación de lectura y notificaciones discretas.
- Modo oscuro, fondos intercambiables, distintos tarros, elección de color por remitente, tipografía permanente, representación compacta sin límite visible y widget iOS.
- Sincronización entre dispositivos.

## Rechazadas (5)
Devolver papel mediante animación, eliminar mensajes como función ordinaria, bloqueo de remitentes, Face ID e invitaciones por enlace.

## Identidad y permisos
Google y Sign in with Apple. Localización por correo verificado, contemplando Apple Private Relay. Primer contacto requiere consentimiento antes de entregar el contenido. Anonimato visual no elimina identidad interna para seguridad. Respuestas sin interfaz de chat.

## Diseño
Paleta propuesta: #F3A0A5, #F6C18D, #F6E39A, #B5D6A7, #A3D5ED, #A9B2E5, #D3B4E5. Color y fuente persistentes por mensaje.

### Reglas visuales aprobadas
- Mantener la caligrafía manuscrita natural del boceto; excluir Comic Sans.
- Papeles doblados dos veces a mano, con pliegues irregulares, asimetrías y pequeñas arrugas.
- Bordes rectos y esquinas cuadradas, sin radios de redondeo.
- Variaciones individuales de plegado e inclinación.

## Arquitectura propuesta
SwiftUI, RealityKit, Core Motion, Core Haptics, AVFoundation, Firebase Auth, Firestore, Cloud Functions, FCM/APNs, WidgetKit y caché SwiftData. Validación de permisos y fechas en servidor. Representación física acotada para rendimiento sin eliminar mensajes almacenados.

## Decisiones adicionales aprobadas (15/12/2026)
- Al cerrar un papel leído, pasa al archivo de mensajes leídos y deja de ocupar espacio físico en el tarro. No se elimina ni vuelve al tarro.
- El archivo conserva contenido, fecha, remitente (salvo anonimato), color, tipografía y estado de favorito. Los favoritos siguen siendo accesibles. El sorteo del tarro selecciona mensajes que permanecen dentro.
- No mostrar estado de conexión ni última conexión a otros usuarios. Se mantiene la confirmación de lectura aprobada previamente.

## Pendientes de decisión
- Revisar requisitos de App Store sobre contenido generado por usuarios, denuncia, bloqueo y eliminación de cuenta. La preferencia de no incluir bloqueo puede entrar en conflicto con revisión de Apple; resolver antes de publicar.
- Definir límites operativos, retención y privacidad; capacidad visual ilimitada no implica almacenamiento gratuito infinito.

## Fases
1. Prototipo local del tarro y papeles con física, selección y apertura.
2. Autenticación y consentimiento, mensajería y sincronización.
3. Programación, notificaciones, favoritos, respuestas y personalización.
4. Widget, accesibilidad, pruebas de rendimiento, seguridad y TestFlight.
