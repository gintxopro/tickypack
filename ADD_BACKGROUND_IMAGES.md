# Añadir Fondos Fotográficos - WalletStyleCardsView

## 📸 Imágenes Necesarias

Para que los fondos fotográficos funcionen correctamente, necesitas añadir las siguientes imágenes a **Assets.xcassets**:

### Imágenes por Destino

1. **barcelona_bg** - Barcelona, España
   - Imagen sugerida: Sagrada Familia, Park Güell, o vista panorámica de la ciudad
   - Resolución: 1170x2532 (iPhone 14 Pro Max) o superior
   
2. **paris_bg** - París, Francia
   - Imagen sugerida: Torre Eiffel, Arco del Triunfo, o vista del Sena
   
3. **tokyo_bg** - Tokio, Japón
   - Imagen sugerida: Shibuya Crossing, Monte Fuji, o Templo Senso-ji
   
4. **nepal_bg** - Nepal, Katmandú
   - Imagen sugerida: Himalaya, templos de Katmandú, o paisaje de montaña
   
5. **newyork_bg** - Nueva York, USA
   - Imagen sugerida: Skyline de Manhattan, Central Park, o Brooklyn Bridge
   
6. **london_bg** - Londres, UK
   - Imagen sugerida: Big Ben, London Eye, o Tower Bridge
   
7. **travel_default_bg** - Fallback genérico
   - Imagen sugerida: Avión, maleta, o mapa del mundo

---

## 🔧 Cómo Añadir las Imágenes a Xcode

### Paso 1: Preparar las imágenes
1. Descarga imágenes de alta calidad (mínimo 1170x2532px)
2. Usa Unsplash, Pexels o tu propia colección
3. Renómbralas según la lista arriba

### Paso 2: Añadir a Assets.xcassets
1. Abre **Xcode**
2. En el navegador de proyectos, localiza: `tickypack/Assets.xcassets`
3. Click derecho en Assets.xcassets → **New Image Set**
4. Renombra el Image Set con el nombre exacto (ej: `barcelona_bg`)
5. Arrastra la imagen a las casillas **1x**, **2x**, o **3x**
   - Para simplificar, arrastra solo a **Universal** (Any)
6. Repite para cada imagen

### Paso 3: Configurar propiedades
Para cada Image Set:
- **Scale:** Single Scale
- **Devices:** Universal
- **Appearance:** Any
- **Memory:** Default

---

## 🎨 Fuentes Recomendadas de Imágenes Gratis

### Unsplash
- https://unsplash.com/s/photos/barcelona
- https://unsplash.com/s/photos/paris
- https://unsplash.com/s/photos/tokyo
- https://unsplash.com/s/photos/nepal
- https://unsplash.com/s/photos/new-york
- https://unsplash.com/s/photos/london

### Pexels
- https://www.pexels.com/search/travel/

### Búsquedas específicas sugeridas:
- "barcelona sagrada familia aerial"
- "paris eiffel tower sunset"
- "tokyo night skyline"
- "nepal himalaya mountains"
- "new york manhattan skyline"
- "london big ben"
- "airplane window clouds"

---

## 🛠️ Solución Temporal (Si no tienes las imágenes)

Si no puedes añadir las imágenes ahora mismo, puedes usar un fallback con SF Symbols mientras tanto:

```swift
// En WalletStyleCardsView.swift, línea ~196
private func backgroundImageForDestination(_ destination: String) -> Image {
    // TEMPORAL: Usar SF Symbols como placeholder
    return Image(systemName: "photo.fill")
}
```

O puedes descargar un pack de imágenes genéricas y usar una sola para todos:

```swift
private func backgroundImageForDestination(_ destination: String) -> Image {
    return Image("travel_default_bg")  // Una sola imagen para todos
}
```

---

## ✅ Verificar que Funciona

Después de añadir las imágenes:

1. Compila el proyecto (⌘ + B)
2. Ejecuta en simulador (⌘ + R)
3. Verifica que:
   - El fondo muestra una fotografía real con blur
   - El overlay oscuro (0.3 opacity) hace que el texto sea legible
   - Al cambiar de viaje (traer tarjeta al frente), el fondo se mantiene

---

## 🎯 Características del Sistema de Fondos

### Efectos Aplicados
```swift
.blur(radius: 15)           // Blur para no distraer
.overlay(
    Color.black.opacity(0.3) // Darkening para legibilidad
)
```

### Comportamiento
- **Dinámica:** El fondo cambia según el destino del viaje frontal
- **Blur:** 15px para que no compita con las tarjetas
- **Darkening:** 30% de negro para asegurar contraste
- **Aspect:** `.fill` para cubrir toda la pantalla
- **Safe Area:** `.ignoresSafeArea(.all)` - cubre notch y bordes

---

## 📱 Recomendaciones de Resolución

| Dispositivo | Resolución Nativa | Resolución Recomendada |
|-------------|-------------------|------------------------|
| iPhone 14 Pro Max | 1290 x 2796 | 1170 x 2532 |
| iPhone 14 Pro | 1179 x 2556 | 1170 x 2532 |
| iPhone SE | 750 x 1334 | 750 x 1334 |

**Tip:** Usa resolución universal de **1170 x 2532** para todos los fondos.

---

**Fecha:** 26 de octubre de 2025  
**Prioridad:** ALTA - Usuario solicitó fotografías reales múltiples veces
