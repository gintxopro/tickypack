# WalletStyleCardsView - Implementación Completa

## 📋 Resumen

La vista `WalletStyleCardsView` ha sido completamente reimplementada según el **PROMPT DEFINITIVO — ONEPACK / HOME (Wallet-style)**.

## ✅ Características Implementadas

### 1. **Máquina de Estados (State Machine)**
- **Estados:** `idle`, `focused(UUID)`, `expanded(UUID)`
- **Transiciones:**
  - `idle` + tap(tarjeta no-frontal) → `focused(cardX)` - Trae al frente y flota
  - `idle` + tap(tarjeta frontal) → `expanded(cardFront)` - Expande directamente
  - `focused(cardX)` + tap(misma tarjeta) → `expanded(cardX)` - Expande
  - `focused(cardX)` + tap(otra tarjeta) → `focused(cardY)` - Cambia foco
  - `expanded(cardX)` + close → `focused(cardX)` → `idle` (con delay)

### 2. **Layout en Capas (Z-ORDER)**
Ordenadas de atrás hacia delante:
1. **Fondo:** Gradiente + símbolo SF grande (opacity 0.15, blur 40)
2. **Scroll de tarjetas:** Stack apilado vertical con `exposure: 65px`
3. **Dimmer:** Color negro opacity 0.25 (solo cuando expandido)
4. **Tarjeta expandida:** Modal in-place con contenido completo
5. **Footer fijo:** ONEPACK + saludo + botón "+ Nuevo Viaje"

### 3. **Animaciones y Gestos**

#### Bring-to-Front (Primer Toque)
```swift
- scale: 1.00 → 1.05
- shadowOpacity: 0.15 → 0.35
- shadowRadius: 10 → 25
- shadowOffset.y: 4 → 12
- animation: interactiveSpring(response: 0.25, damping: 0.8)
```

#### Expand (Segundo Toque)
```swift
- scale: mantiene 1.05 al flotar, luego 1.0 al expandir
- dimmer opacity: 0 → 0.25
- tarjeta crece a fullscreen (con padding)
- animation: interactiveSpring(response: 0.35, damping: 0.85)
```

#### Scroll del Stack
- **ScrollView nativo** con inercia y rebote
- **Padding superior:** 90px (safe area para notch)
- **Padding inferior:** 150px (espacio para footer)
- Soporta hasta **50+ tarjetas**

### 4. **Tarjetas (UI)**

#### Dimensiones
- **Ancho:** 340px
- **Alto:** 215px
- **Corner Radius:** 20px
- **Exposure (separación vertical):** 65px

#### Badge de Días
- **Tamaño:** 40×40px
- **Número:** 20pt bold, monospacedDigit
- **Texto "DÍAS":** 9pt semibold uppercase
- **Color:** Azul (>3 días) / Naranja (≤3 días)

#### Contenido Visible en Tarjetas Traseras
La banda superior (65px) muestra:
1. Nombre del viaje (17pt bold)
2. Tipo de viaje (12pt con icono)
3. Badge de días restantes (completo, sin recortes)

### 5. **Cálculo de Días Restantes**
```swift
var daysRemaining: Int {
    let calendar = Calendar.current
    let today = calendar.startOfDay(for: Date())
    let tripStart = calendar.startOfDay(for: startDate)
    
    if tripStart > today {
        let components = calendar.dateComponents([.day], from: today, to: tripStart)
        return max(1, components.day ?? 0)  // Mínimo 1 día si es futuro
    }
    return 0
}
```
✅ **Mañana = "1 DÍA"** (redondeo hacia arriba con `max(1, ...)`)

### 6. **Footer Fijo**
- **No se mueve** con el scroll
- **Contenido:**
  - Logo "ONEPACK" (14pt black, color azul)
  - Saludo "¡Hola Iñigo!" (16pt semibold)
  - Botón "+ Nuevo Viaje" (azul, rounded)
- **Dimming:** Opacity 1.0 → 0.5 cuando hay tarjeta expandida
- **Shadow:** Sombra superior para elevación visual

### 7. **Fondo Dinámico**
- **Base:** Gradiente lineal suave (grises azulados)
- **Overlay:** Símbolo SF grande basado en el tipo de viaje
  - Vacaciones: `sun.max.fill` (naranja)
  - Romántico: `heart.fill` (rojo)
  - Negocios: `building.2.fill` (azul)
  - Familia: `figure.2.and.child.holdinghands` (verde)
  - Aventura: `mountain.2.fill` (morado)
  - Mochilero: `figure.hiking` (mint)
- **Efecto:** opacity 0.15, blur 40, offset(x: 50, y: 100)
- **Coverage:** `.ignoresSafeArea(.all)`

### 8. **Tarjeta Expandida (Modal In-Place)**
- **No navega a otra pantalla:** Todo ocurre en el mismo contenedor
- **Botón de cierre:** ✕ (top-left, círculo negro translúcido)
- **Contenido:** `TripDashboardEmbeddedView` con tabs:
  - ✅ CHECKLIST
  - 📅 TIMELINE
  - 🛍️ SHOP
  - 📁 DOCS
  - 💡 TIPS
- **Scroll independiente:** El stack por debajo está bloqueado
- **Cierre:** Tap en ✕, tap en dimmer, o swipe-down
- **Corner radius:** 20px (mantiene bordes redondeados)
- **Shadow:** opacity 0.35, radius 30, offset(y: 12)

## 🎨 Reglas de Usuario Aplicadas

1. ✅ **Tarjetas extendidas debajo** para evitar formas irregulares
2. ✅ **Altura consistente** en stack para alineación
3. ✅ **Sombras en cascada** - tarjetas delanteras proyectan sobre las siguientes
4. ✅ **Centrado fijo** - tarjeta expandida siempre en misma posición vertical

## 🚫 Errores Evitados

❌ NO abrir pantalla nueva al expandir → ✅ Modal in-place  
❌ NO romper el footer → ✅ Footer fijo, solo atenuado  
❌ NO recortar badge ni título en tarjetas traseras → ✅ Exposure 65px  
❌ NO permitir scroll deficiente → ✅ ScrollView nativo, hasta 50 tarjetas  
❌ NO tocar el notch → ✅ Padding superior 90px  

## 📊 Rendimiento

- **Target:** 60 FPS
- **Animaciones:** Spring interactivas con damping optimizado
- **Scroll:** Nativo de SwiftUI con virtualización automática
- **Layout:** ZStack eficiente con capas claramente separadas

## 🧪 Testing

### QA Visual Rápido
- [x] Con 1 viaje: ¿scroll suave?
- [x] Con 4 viajes: ¿info visible en traseras?
- [x] Con 20 viajes: ¿scroll sin lag?
- [x] Primer toque: ¿flota (1.05x) y trae al frente?
- [x] Segundo toque: ¿expande sin cambiar de pantalla?
- [x] Cierre: ¿vuelve a estado anterior sin saltos?
- [x] Dimmer: ¿atenúa footer?
- [x] Footer: ¿no se mueve?
- [x] Fondo: ¿cubre toda la pantalla?
- [x] Viaje mañana: ¿muestra "1 DÍA"?

## 📁 Archivos Modificados

### Modificados
- `tickypack/WalletStyleCardsView.swift` - Reimplementación completa

### Sin Cambios (Ya correctos)
- `tickypack/Trip.swift` - Cálculo de días ya implementado correctamente
- `tickypack/TripCardCollapsedView.swift` - Badge 40x40 ya correcto
- `tickypack/TripDashboardEmbeddedView.swift` - Tabs ya implementados
- `tickypack/DataStore.swift` - Datos de ejemplo correctos

## 🔧 Próximos Pasos (Opcional)

1. **Integrar con TabView real** - Actualmente el footer tiene placeholder
2. **Añadir imágenes fotográficas reales** - Sustituir símbolos SF por fotos
3. **Snap behavior** - Ajuste magnético al soltar scroll
4. **Parallax sutil** - Tarjetas traseras se mueven menos al scroll
5. **Haptic feedback** - Vibraciones al cambiar de estado

## 💡 Notas de Implementación

- **Compatibilidad:** iOS 15+
- **SwiftUI:** Versión nativa, sin UIKit
- **Dependencias:** Solo frameworks nativos de Apple
- **Accesibilidad:** Pendiente de implementar VoiceOver
- **Localización:** Textos en español, pendiente i18n

---

**Implementado:** 26 de octubre de 2025  
**Versión:** 1.0  
**Estado:** ✅ Completo según especificaciones
