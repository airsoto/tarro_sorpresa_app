# Prototipo local — fase 1
Requiere Mac, Xcode 15+ y XcodeGen. Desde la raíz:
```sh
brew install xcodegen
xcodegen generate
open TarroSorpresa.xcodeproj
```
Seleccionar equipo y dispositivo en Xcode. iOS 17 mínimo (propuesta inicial).
No requiere Firebase todavía. No copiar la clave APNs .p8 al repositorio. El plist actualizado se incorporará en fase 2.
Incluye 20 notas de ejemplo, física aproximada, selección táctil, fuerzas por arrastre e inclinación, extracción aleatoria, lectura en dos etapas, archivo, favoritos y composición local. Persistencia UserDefaults de prototipo.
Pendiente: compilación en Xcode y pruebas físicas, geometría de tarro curvada y materiales definitivos, animación de tapa y caída individual, malla de pliegues irregular, sonido, destello, autenticación, permisos, mensajería real, programación, notificaciones, personalización, widget, seguridad y accesibilidad. No es una versión de producción.
