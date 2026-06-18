# RealFussion Pro Max

App de iOS para escanear objetos reales y convertirlos en modelos 3D con textura usando el sensor LiDAR y la API de Object Capture de Apple. Los escaneos se reconstruyen en el propio dispositivo, se guardan en formato USDZ y se pueden ver en un visor 3D/AR integrado.

## Requisitos

- iPhone Pro con sensor LiDAR
- iOS 26 o superior
- Xcode 26 o superior para compilar

## Estructura

La app es SwiftUI puro con un controlador `@Observable` que maneja el flujo de captura. Sin dependencias externas.

- `App.swift` — punto de entrada.
- `ContentView.swift` — `TabView` raíz con las tres secciones (Scan, Gallery, About).
- `ScanController.swift` — maneja `ObjectCaptureSession` (captura guiada) y `PhotogrammetrySession` (reconstrucción en el dispositivo), y guarda el resultado en disco.
- `ScanView.swift` — interfaz de captura, cambia según la fase del controlador.
- `GalleryView.swift` — lista los modelos guardados y los previsualiza con QuickLook (rotar, zoom, colocar en AR).
- `ModelStore.swift` — lee y escribe los archivos USDZ en `Documents/Models`.
- `AboutView.swift` — información estática.

## Cómo funciona

1. Se inicia un escaneo. Object Capture guía al usuario para colocar la caja delimitadora alrededor del objeto y recorrerlo.
2. Al terminar, las imágenes y los datos de profundidad capturados se pasan a `PhotogrammetrySession`, que reconstruye la malla con textura en el dispositivo (detalle `.reduced`).
3. El modelo se guarda como USDZ en `Documents/Models` y aparece en la galería.

Object Capture no funciona en el simulador. Hay que compilar y ejecutar en un dispositivo físico con LiDAR.

## Problema conocido: fallo del LiDAR en iOS 26.5 (iPhone 17 Pro Max)

En iOS 26.5 sobre un iPhone 17 Pro Max, el flujo de captura falla a mitad del escaneo con:

```
ARKit Code=102 "Required sensor failed."
AVFoundation Code=-11819 (AVErrorMediaServicesWereReset)
FigCaptureSourceRemote err=-17281 (capture source invalidated)
ObjectCaptureSession.Error.sensorFailed
```

El media server del sistema se reinicia a mitad de la sesión y le quita la entrada del LiDAR/cámara a ARKit, por lo que la sesión termina en `sensorFailed`. El origen está en la capa de medios del sistema operativo, no en la app: la app arranca un `ObjectCaptureSession` estándar y maneja el fallo mostrándolo y ofreciendo reintentar.

El fallo es reproducible en esta combinación de sistema y dispositivo incluso después de reiniciar el teléfono, ejecutar sin cable y asegurarse de que ningún otro proceso esté usando la cámara (sin grabación de pantalla, sin mirroring y sin apps de cámara en segundo plano). No parece deberse solo a throttling térmico ni a presión de memoria.

Hasta que Apple lo corrija en una versión posterior de iOS, los escaneos en esta configuración pueden no completarse de forma fiable. Otros dispositivos con LiDAR y versiones anteriores de iOS no se ven afectados según lo probado.

## Depuración

Los fallos se registran con `OSLog` bajo el subsistema `RealFussion`, categoría `Scan`. Se guarda cada cambio de estado de la sesión y el error completo (nombre del caso más el dominio y código del `NSError`). Se pueden ver en la consola de Xcode o en Console.app filtrando por el proceso `RealFussion`, que también funciona ejecutando sin cable conectado.
