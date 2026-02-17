# 🎨 AKIVEX POS - Design System

## 📋 Descripción

Design System enterprise-grade para AKIVEX POS SaaS, diseñado con Material 3 y enfocado en experiencia táctil profesional para sistemas Point of Sale.

---

## 🎯 Principios de Diseño

### 1. Minimalismo Enterprise
- Interfaz limpia sin elementos decorativos innecesarios
- Jerarquía visual clara y consistente
- Espaciado generoso para facilitar interacción táctil

### 2. Alta Legibilidad
- Tipografía Inter optimizada para pantallas
- Contraste WCAG AAA en elementos críticos
- Tamaños de fuente apropiados para uso a distancia

### 3. Consistencia
- Tokens de diseño reutilizables
- Componentes estandarizados
- Comportamiento predecible

### 4. Performance
- Sin dependencias innecesarias
- Optimizado para renderizado rápido
- Carga eficiente de recursos

---

## 🎨 Paleta de Colores

### Colores Primarios
```dart
AppColors.primary        // #2563EB - Azul principal
AppColors.primaryLight   // #3B82F6 - Azul claro
AppColors.primaryDark    // #1E40AF - Azul oscuro
```

### Colores Secundarios
```dart
AppColors.secondary      // #64748B - Gris neutro
AppColors.secondaryLight // #94A3B8 - Gris claro
AppColors.secondaryDark  // #475569 - Gris oscuro
```

### Colores de Acento
```dart
AppColors.accent         // #8B5CF6 - Púrpura
AppColors.accentLight    // #A78BFA - Púrpura claro
AppColors.accentDark     // #7C3AED - Púrpura oscuro
```

### Colores Semánticos
```dart
AppColors.success        // #10B981 - Verde éxito
AppColors.warning        // #F59E0B - Naranja advertencia
AppColors.error          // #EF4444 - Rojo error
```

### Colores de Superficie
```dart
AppColors.background     // #F8FAFC - Fondo principal
AppColors.surface        // #FFFFFF - Superficie blanca
AppColors.surfaceVariant // #F1F5F9 - Superficie alternativa
```

### Colores de Estado POS
```dart
AppColors.statusOpen       // #F59E0B - Orden abierta
AppColors.statusPaid       // #10B981 - Orden pagada
AppColors.statusCancelled  // #EF4444 - Orden cancelada

AppColors.tableAvailable   // #10B981 - Mesa disponible
AppColors.tableOccupied    // #EF4444 - Mesa ocupada
AppColors.tableReserved    // #F59E0B - Mesa reservada

AppColors.kitchenPending   // #F59E0B - Cocina pendiente
AppColors.kitchenInProgress // #3B82F6 - Cocina en proceso
AppColors.kitchenReady     // #10B981 - Cocina lista
```

---

## 🔤 Tipografía

### Familia Tipográfica
- **Fuente**: Inter (Google Fonts)
- **Pesos**: 400 (Regular), 600 (SemiBold), 700 (Bold)

### Escala Tipográfica

#### Display
```dart
AppTypography.displayLarge   // 57px / Bold
AppTypography.displayMedium  // 45px / Bold
AppTypography.displaySmall   // 36px / SemiBold
```

#### Headlines
```dart
AppTypography.headlineLarge  // 32px / SemiBold
AppTypography.headlineMedium // 28px / SemiBold
AppTypography.headlineSmall  // 24px / SemiBold
```

#### Titles
```dart
AppTypography.titleLarge     // 22px / SemiBold
AppTypography.titleMedium    // 16px / SemiBold
AppTypography.titleSmall     // 14px / SemiBold
```

#### Body
```dart
AppTypography.bodyLarge      // 16px / Regular
AppTypography.bodyMedium     // 14px / Regular
AppTypography.bodySmall      // 12px / Regular
```

#### Labels
```dart
AppTypography.labelLarge     // 14px / SemiBold
AppTypography.labelMedium    // 12px / SemiBold
AppTypography.labelSmall     // 11px / SemiBold
```

---

## 📏 Espaciado

### Escala de Espaciado
```dart
AppSpacing.xs    // 4px  - Espaciado mínimo
AppSpacing.sm    // 8px  - Espaciado pequeño
AppSpacing.md    // 12px - Espaciado medio
AppSpacing.lg    // 16px - Espaciado grande
AppSpacing.xl    // 24px - Espaciado extra grande
AppSpacing.xxl   // 32px - Espaciado doble extra
AppSpacing.xxxl  // 48px - Espaciado triple extra
```

### Espaciado Semántico
```dart
AppSpacing.cardPadding     // 16px
AppSpacing.screenPadding   // 24px
AppSpacing.sectionSpacing  // 32px
AppSpacing.itemSpacing     // 12px
AppSpacing.buttonPadding   // 16px
AppSpacing.inputPadding    // 16px
```

---

## 🔲 Bordes y Radios

### Radios de Borde
```dart
AppRadius.sm   // 8px  - Bordes pequeños
AppRadius.md   // 12px - Bordes medianos
AppRadius.lg   // 16px - Bordes grandes
AppRadius.xl   // 20px - Bordes extra grandes
AppRadius.full // 9999px - Bordes circulares
```

### Shapes Predefinidos
```dart
AppRadius.shapeSm   // RoundedRectangleBorder(8px)
AppRadius.shapeMd   // RoundedRectangleBorder(12px)
AppRadius.shapeLg   // RoundedRectangleBorder(16px)
AppRadius.shapeXl   // RoundedRectangleBorder(20px)
AppRadius.shapeFull // RoundedRectangleBorder(9999px)
```

---

## 🌫 Sombras y Elevaciones

### Sombras
```dart
AppShadows.sm   // Sombra sutil
AppShadows.md   // Sombra media
AppShadows.lg   // Sombra grande
AppShadows.xl   // Sombra extra grande
AppShadows.xxl  // Sombra máxima
```

### Elevaciones Material
```dart
AppShadows.elevation0  // 0dp  - Sin elevación
AppShadows.elevation1  // 1dp  - Elevación mínima
AppShadows.elevation2  // 2dp  - Elevación baja
AppShadows.elevation3  // 4dp  - Elevación media
AppShadows.elevation4  // 6dp  - Elevación alta
AppShadows.elevation5  // 8dp  - Elevación máxima
```

---

## 🎨 Componentes Temáticos

### Buttons

#### Elevated Button
- Fondo: Primary
- Texto: OnPrimary
- Padding: 24px horizontal, 16px vertical
- Altura mínima: 48px
- Radio: 12px

#### Outlined Button
- Borde: Outline (1.5px)
- Texto: Primary
- Padding: 24px horizontal, 16px vertical
- Altura mínima: 48px
- Radio: 12px

#### Text Button
- Texto: Primary
- Padding: 16px horizontal, 12px vertical
- Altura mínima: 40px
- Radio: 12px

### Input Fields
- Fondo: Surface
- Borde: Outline (1.5px)
- Borde Focus: Primary (2px)
- Padding: 16px
- Radio: 12px

### Cards
- Fondo: Surface
- Elevación: 1dp
- Radio: 12px
- Margen: 8px

### Chips
- Fondo: SurfaceVariant
- Padding: 12px horizontal, 8px vertical
- Radio: 8px
- Borde: Outline (1px)

### Dialogs
- Fondo: Surface
- Elevación: 8dp
- Radio: 16px

---

## 📱 Uso del Design System

### Importación
```dart
import 'package:sistema_pos/core/theme/design_system.dart';
```

### Aplicar Tema
```dart
MaterialApp(
  theme: AppTheme.lightTheme,
  home: MyHomePage(),
);
```

### Usar Colores
```dart
Container(
  color: AppColors.primary,
  child: Text(
    'Hello',
    style: TextStyle(color: AppColors.onPrimary),
  ),
);
```

### Usar Tipografía
```dart
Text(
  'Título',
  style: AppTypography.titleLarge,
);
```

### Usar Espaciado
```dart
Padding(
  padding: EdgeInsets.all(AppSpacing.lg),
  child: child,
);
```

### Usar Radios
```dart
Container(
  decoration: BoxDecoration(
    borderRadius: AppRadius.radiusMd,
    color: AppColors.surface,
  ),
);
```

### Usar Sombras
```dart
Container(
  decoration: BoxDecoration(
    boxShadow: AppShadows.md,
    color: AppColors.surface,
  ),
);
```

---

## ✅ Ventajas del Design System

### 1. Consistencia Visual
- Todos los componentes siguen las mismas reglas
- Experiencia de usuario coherente
- Identidad de marca unificada

### 2. Desarrollo Rápido
- Tokens predefinidos aceleran implementación
- Menos decisiones de diseño durante desarrollo
- Reutilización de componentes

### 3. Mantenibilidad
- Cambios centralizados
- Fácil actualización de estilos
- Código limpio y organizado

### 4. Escalabilidad
- Fácil agregar nuevos componentes
- Extensible sin romper existentes
- Preparado para crecimiento

### 5. Accesibilidad
- Contraste adecuado
- Tamaños táctiles apropiados
- Legibilidad optimizada

---

## 🚀 Próximos Pasos

### Implementación
1. Importar design system en main.dart
2. Aplicar AppTheme.lightTheme
3. Usar tokens en componentes existentes
4. Migrar estilos inline a design system

### Extensión
1. Agregar modo oscuro (si requerido)
2. Crear componentes personalizados POS
3. Documentar patrones de uso
4. Crear biblioteca de componentes

---

## 📚 Referencias

- Material Design 3: https://m3.material.io/
- Flutter Theming: https://docs.flutter.dev/cookbook/design/themes
- Google Fonts: https://fonts.google.com/specimen/Inter

---

**Versión**: 1.0  
**Fecha**: Febrero 16, 2026  
**Estado**: ✅ Production Ready
