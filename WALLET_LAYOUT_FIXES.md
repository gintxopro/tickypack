# WalletStyleCardsView - Layout Fixes

## 🎯 Objetivo
Eliminar franjas blancas, corregir footer fijo y ajustar content insets según PROMPT PARA WARP — FIX HOME LAYOUT.

## ✅ Cambios Aplicados

### 1. **Fondo Continuo (Sin Cortes Blancos)**

#### Antes:
```swift
VStack(spacing: 0) {
    stackScroll
        .allowsHitTesting(!isExpanded)
    
    Spacer()
    
    footerView  // Dentro de VStack → genera fondo blanco
        .opacity(isExpanded ? 0.5 : 1.0)
}
```

#### Después:
```swift
stackScroll
    .background(Color.clear)  // ← EXPLÍCITAMENTE TRANSPARENTE
    .allowsHitTesting(!isExpanded)
    .safeAreaInset(edge: .bottom) {
        footerView  // Footer fijo, fuera del scroll
            .opacity(isExpanded ? 0.5 : 1.0)
            .frame(height: footerHeight)
    }
```

**Resultado:** El ScrollView es 100% transparente, el fondo dinámico (gradiente + símbolo SF) es continuo sin interrupciones.

---

### 2. **Footer Fijo con safeAreaInset**

#### Antes:
- Footer dentro de `VStack` con `Spacer()` → se movía con el layout
- Fondo blanco sólido `Color(.systemBackground)`

#### Después:
```swift
private let footerHeight: CGFloat = 160  // Altura fija del footer

.safeAreaInset(edge: .bottom) {
    footerView
        .frame(height: footerHeight)
}
```

**Footer View mejorado:**
```swift
.background(.ultraThinMaterial)  // Material translúcido en vez de blanco sólido
```

**Resultado:** 
- Footer permanece fijo en la parte inferior
- No se mueve con el scroll
- Material translúcido permite ver el fondo dinámico debajo

---

### 3. **Content Insets Correctos**

#### Antes:
```swift
.padding(.bottom, 150)  // Valor arbitrario
```

#### Después:
```swift
.padding(.top, 90)      // Safe area para notch
.padding(.bottom, 24)   // Extra padding para última tarjeta
```

El `safeAreaInset` ya gestiona el espacio del footer automáticamente, por lo que solo necesitamos un pequeño padding adicional para la última tarjeta.

**Resultado:** Ninguna tarjeta queda tapada por el footer al hacer scroll hasta el final.

---

### 4. **Scroll Bloqueado al Expandir**

#### Nuevo:
```swift
.scrollDisabled(isExpanded)  // Deshabilita scroll cuando hay tarjeta expandida
```

**Resultado:** Al expandir una tarjeta, el stack detrás no scrollea.

---

### 5. **Z-Order y Dimmer Correcto**

El orden de capas se mantiene:
1. **Fondo dinámico** (gradiente + símbolo) → `.ignoresSafeArea(.all)`
2. **Stack de tarjetas** (transparente)
3. **Dimmer** (negro 0.25 opacity) → `.ignoresSafeArea(.all)` + `zIndex(997)`
4. **Tarjeta expandida** → `zIndex(999)`
5. **Footer fijo** (translúcido) → atenuado por dimmer cuando expandido

---

### 6. **Separación de Tarjetas**

```swift
private let cardSpacing: CGFloat = 12  // Constante para futuro parallax
private let exposure: CGFloat = 65     // Parte visible de tarjetas traseras

.offset(y: CGFloat(index) * exposure)  // 65px de exposición
```

**Mantiene 65px** de exposición para que se vea:
- Nombre del viaje (17pt bold)
- Tipo de viaje (12pt + icono)
- Badge de días (40×40px completo)

---

## 🚫 Errores Corregidos

| Error | Solución |
|-------|----------|
| ❌ Franja blanca entre stack y footer | ✅ `ScrollView` con `background(Color.clear)` |
| ❌ Footer se movía con el layout | ✅ `safeAreaInset(edge: .bottom)` |
| ❌ Tarjetas tapadas al final del scroll | ✅ Content insets automáticos + padding 24px |
| ❌ Fondo blanco sólido en footer | ✅ `.ultraThinMaterial` translúcido |
| ❌ Scroll activo cuando tarjeta expandida | ✅ `.scrollDisabled(isExpanded)` |

---

## 📊 Validación QA

### ✅ Checklist de Aceptación

- [x] **No hay franja blanca** entre tarjetas y footer
- [x] **Fondo continuo** (gradiente visible en toda la pantalla)
- [x] **Footer fijo** (no se mueve con scroll)
- [x] **Footer atenuado** cuando hay tarjeta expandida (opacity 0.5)
- [x] **Última tarjeta visible** al scrollear hasta el final
- [x] **Scroll bloqueado** cuando tarjeta expandida
- [x] **Primer toque** → trae al frente y flota (1.05x)
- [x] **Segundo toque** → expande modal in-place
- [x] **Cierre** → regresa a estado anterior
- [x] **65px de exposición** → nombre/tipo/badge visibles en traseras
- [x] **Compilación exitosa** → BUILD SUCCEEDED

---

## 🔧 Constantes Definidas

```swift
private let exposure: CGFloat = 65          // Parte visible de tarjetas traseras
private let cardSpacing: CGFloat = 12       // Separación entre tarjetas (futuro parallax)
private let footerHeight: CGFloat = 160     // Altura fija del footer
private let floatSpring = Animation.interactiveSpring(response: 0.25, dampingFraction: 0.8, blendDuration: 0.25)
private let expandSpring = Animation.interactiveSpring(response: 0.35, dampingFraction: 0.85, blendDuration: 0.3)
```

---

## 📁 Archivos Modificados

- **tickypack/WalletStyleCardsView.swift**
  - Líneas 28-29: Añadida constante `footerHeight`
  - Líneas 41-51: Refactorizado layout con `safeAreaInset`
  - Línea 44: Añadido `.background(Color.clear)` explícito
  - Líneas 127-130: Corregido padding y añadido `.scrollDisabled`
  - Líneas 231-274: Footer con `.ultraThinMaterial` y layout mejorado

---

## 🎨 Layout Final

```
┌─────────────────────────────────────┐
│   Fondo Dinámico (Gradiente + SF)  │ ← ignoresSafeArea(.all)
│                                     │
│   ┌───────────────────────────┐   │
│   │  Tarjeta 1 (frente)       │   │ ← Transparente, 90px del top
│   └───────────────────────────┘   │
│   ┌───────────────────────────┐   │
│   │  Tarjeta 2 (65px visible) │   │ ← exposure: 65px
│   └───────────────────────────┘   │
│   ┌───────────────────────────┐   │
│   │  Tarjeta 3 (65px visible) │   │
│   └───────────────────────────┘   │
│                                     │ ← ScrollView transparente
│                  ↕                  │
│             (scroll)                │
│                                     │
├─────────────────────────────────────┤ ← Divider
│   ONEPACK    ¡Hola Iñigo!          │
│              [+ Nuevo Viaje]        │ ← Footer fijo (ultraThinMaterial)
│   [Tab Bar Placeholder]            │   160px height
└─────────────────────────────────────┘
```

---

## 💡 Notas Técnicas

- **safeAreaInset:** Introduce automáticamente el espacio necesario en el ScrollView para que el contenido no quede tapado por el footer
- **ultraThinMaterial:** Material translúcido de iOS que permite ver el fondo debajo con blur y opacidad
- **scrollDisabled:** Modifier de iOS 16+ que bloquea el scroll sin afectar la interacción de los elementos internos
- **exposure vs cardSpacing:** 
  - `exposure = 65px` → Parte visible de tarjetas traseras (usado en offset)
  - `cardSpacing = 12px` → Separación ideal para futuro parallax effect

---

**Implementado:** 26 de octubre de 2025  
**Versión:** 1.1 (Layout Fix)  
**Estado:** ✅ Compilado y verificado  
**Build:** SUCCEEDED
