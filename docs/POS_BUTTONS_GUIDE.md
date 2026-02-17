# 🔘 POS Buttons - Guía de Uso

## 📋 Descripción

Componentes de botones enterprise-grade reutilizables y desacoplados para AKIVEX POS, construidos sobre el Design System implementado.

---

## 🎯 Componentes Disponibles

### 1. PosPrimaryButton
Botón principal para acciones primarias (guardar, confirmar, pagar).

### 2. PosSecondaryButton
Botón outlined para acciones secundarias (cancelar, editar, ver más).

### 3. PosDangerButton
Botón de peligro para acciones destructivas (eliminar, cancelar orden).

### 4. PosGhostButton
Botón minimalista para acciones terciarias (cerrar, volver).

---

## 📦 Importación

```dart
import 'package:sistema_pos/presentation/widgets/common/pos_buttons.dart';
```

---

## 🎨 PosPrimaryButton

### Características
- Fondo: Primary color
- Texto: OnPrimary color
- Altura mínima: 48px (táctil)
- Soporte loading state
- Soporte icon opcional
- Animaciones suaves
- Accesibilidad completa

### Props

| Prop | Tipo | Requerido | Default | Descripción |
|------|------|-----------|---------|-------------|
| label | String | ✅ | - | Texto del botón |
| onPressed | VoidCallback? | ❌ | null | Callback al presionar |
| isLoading | bool | ❌ | false | Estado de carga |
| icon | IconData? | ❌ | null | Icono opcional |
| width | double? | ❌ | null | Ancho personalizado |
| height | double | ❌ | 48.0 | Altura del botón |

### Ejemplos de Uso

#### Básico
```dart
PosPrimaryButton(
  label: 'PAGAR',
  onPressed: () {
    // Acción de pago
  },
)
```

#### Con Icono
```dart
PosPrimaryButton(
  label: 'GUARDAR',
  icon: Icons.save,
  onPressed: () {
    // Guardar datos
  },
)
```

#### Con Loading
```dart
PosPrimaryButton(
  label: 'PROCESANDO',
  isLoading: true,
  onPressed: () {
    // No se ejecutará mientras isLoading = true
  },
)
```

#### Deshabilitado
```dart
PosPrimaryButton(
  label: 'PAGAR',
  onPressed: null, // null = deshabilitado
)
```

#### Ancho Completo
```dart
PosPrimaryButton(
  label: 'CONFIRMAR ORDEN',
  width: double.infinity,
  onPressed: () {
    // Confirmar
  },
)
```

---

## 🎨 PosSecondaryButton

### Características
- Borde: Outline color
- Texto: Primary color
- Altura mínima: 48px
- Estilo outlined
- Mismo comportamiento que Primary

### Ejemplos de Uso

#### Básico
```dart
PosSecondaryButton(
  label: 'CANCELAR',
  onPressed: () {
    Navigator.pop(context);
  },
)
```

#### Con Icono
```dart
PosSecondaryButton(
  label: 'EDITAR',
  icon: Icons.edit,
  onPressed: () {
    // Editar
  },
)
```

#### Con Loading
```dart
PosSecondaryButton(
  label: 'CARGANDO',
  isLoading: true,
  onPressed: () {},
)
```

---

## 🎨 PosDangerButton

### Características
- Fondo: Error color
- Texto: OnError color
- Altura mínima: 48px
- Para acciones destructivas
- Mismo comportamiento que Primary

### Ejemplos de Uso

#### Básico
```dart
PosDangerButton(
  label: 'ELIMINAR',
  onPressed: () {
    // Mostrar confirmación
    showDialog(...);
  },
)
```

#### Con Icono
```dart
PosDangerButton(
  label: 'CANCELAR ORDEN',
  icon: Icons.cancel,
  onPressed: () {
    // Cancelar orden
  },
)
```

#### Con Loading
```dart
PosDangerButton(
  label: 'ELIMINANDO',
  isLoading: true,
  onPressed: () {},
)
```

---

## 🎨 PosGhostButton

### Características
- Sin fondo
- Texto: Primary color
- Altura mínima: 40px (más compacto)
- Para acciones terciarias
- Minimalista

### Ejemplos de Uso

#### Básico
```dart
PosGhostButton(
  label: 'Cerrar',
  onPressed: () {
    Navigator.pop(context);
  },
)
```

#### Con Icono
```dart
PosGhostButton(
  label: 'Ver más',
  icon: Icons.arrow_forward,
  onPressed: () {
    // Navegar
  },
)
```

#### Con Loading
```dart
PosGhostButton(
  label: 'Cargando',
  isLoading: true,
  onPressed: () {},
)
```

---

## 🎯 Patrones de Uso Comunes

### Diálogo de Confirmación
```dart
AlertDialog(
  title: Text('Confirmar Acción'),
  content: Text('¿Está seguro de continuar?'),
  actions: [
    PosGhostButton(
      label: 'Cancelar',
      onPressed: () => Navigator.pop(context),
    ),
    PosPrimaryButton(
      label: 'CONFIRMAR',
      onPressed: () {
        // Acción
        Navigator.pop(context);
      },
    ),
  ],
)
```

### Formulario con Acciones
```dart
Row(
  mainAxisAlignment: MainAxisAlignment.end,
  children: [
    PosSecondaryButton(
      label: 'CANCELAR',
      onPressed: () => Navigator.pop(context),
    ),
    SizedBox(width: AppSpacing.md),
    PosPrimaryButton(
      label: 'GUARDAR',
      icon: Icons.save,
      isLoading: isSubmitting,
      onPressed: isSubmitting ? null : _handleSubmit,
    ),
  ],
)
```

### Acción Destructiva con Confirmación
```dart
PosDangerButton(
  label: 'ELIMINAR PRODUCTO',
  icon: Icons.delete,
  onPressed: () {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Confirmar Eliminación'),
        content: Text('Esta acción no se puede deshacer'),
        actions: [
          PosSecondaryButton(
            label: 'CANCELAR',
            onPressed: () => Navigator.pop(context),
          ),
          PosDangerButton(
            label: 'ELIMINAR',
            onPressed: () {
              // Eliminar
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  },
)
```

### Botones en Grid
```dart
GridView.count(
  crossAxisCount: 2,
  childAspectRatio: 3,
  children: [
    PosPrimaryButton(
      label: 'OPCIÓN 1',
      onPressed: () {},
    ),
    PosSecondaryButton(
      label: 'OPCIÓN 2',
      onPressed: () {},
    ),
    PosPrimaryButton(
      label: 'OPCIÓN 3',
      icon: Icons.star,
      onPressed: () {},
    ),
    PosDangerButton(
      label: 'CANCELAR',
      onPressed: () {},
    ),
  ],
)
```

### Bottom Sheet con Acciones
```dart
showModalBottomSheet(
  context: context,
  builder: (context) => Padding(
    padding: EdgeInsets.all(AppSpacing.xl),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Seleccione una acción'),
        SizedBox(height: AppSpacing.xl),
        PosPrimaryButton(
          label: 'ACCIÓN PRINCIPAL',
          width: double.infinity,
          onPressed: () {},
        ),
        SizedBox(height: AppSpacing.md),
        PosSecondaryButton(
          label: 'ACCIÓN SECUNDARIA',
          width: double.infinity,
          onPressed: () {},
        ),
        SizedBox(height: AppSpacing.md),
        PosGhostButton(
          label: 'Cancelar',
          width: double.infinity,
          onPressed: () => Navigator.pop(context),
        ),
      ],
    ),
  ),
);
```

---

## ✅ Ventajas

### 1. Consistencia
- Todos los botones siguen el mismo patrón
- Colores desde Design System
- Comportamiento predecible

### 2. Reutilización
- Un componente, múltiples usos
- Props flexibles
- Fácil personalización

### 3. Accesibilidad
- Semantics implementado
- Altura táctil apropiada (48px)
- Estados claros (enabled/disabled/loading)

### 4. Mantenibilidad
- Cambios centralizados
- Sin código duplicado
- Fácil actualización

### 5. Performance
- StatelessWidget (eficiente)
- AnimatedSwitcher suave
- Sin rebuilds innecesarios

---

## 🎨 Personalización Avanzada

### Cambiar Altura
```dart
PosPrimaryButton(
  label: 'BOTÓN ALTO',
  height: 56.0,
  onPressed: () {},
)
```

### Ancho Fijo
```dart
PosPrimaryButton(
  label: 'OK',
  width: 120,
  onPressed: () {},
)
```

### Ancho Completo
```dart
PosPrimaryButton(
  label: 'CONTINUAR',
  width: double.infinity,
  onPressed: () {},
)
```

---

## 🚫 Anti-Patrones (NO HACER)

### ❌ Hardcodear Colores
```dart
// MAL
ElevatedButton(
  style: ElevatedButton.styleFrom(
    backgroundColor: Color(0xFF2563EB), // ❌
  ),
  ...
)

// BIEN
PosPrimaryButton(...) // ✅ Usa AppColors.primary
```

### ❌ Lógica de Negocio en Botón
```dart
// MAL
PosPrimaryButton(
  label: 'PAGAR',
  onPressed: () async {
    // ❌ Lógica async compleja aquí
    await repository.processPayment();
  },
)

// BIEN
PosPrimaryButton(
  label: 'PAGAR',
  isLoading: isProcessing,
  onPressed: isProcessing ? null : _handlePayment, // ✅
)

void _handlePayment() {
  // Lógica en el widget padre
}
```

### ❌ Altura Táctil Insuficiente
```dart
// MAL
PosPrimaryButton(
  label: 'OK',
  height: 32.0, // ❌ Muy pequeño para táctil
  onPressed: () {},
)

// BIEN
PosPrimaryButton(
  label: 'OK',
  height: 48.0, // ✅ Mínimo recomendado
  onPressed: () {},
)
```

---

## 📊 Comparación de Botones

| Característica | Primary | Secondary | Danger | Ghost |
|----------------|---------|-----------|--------|-------|
| Fondo | Primary | Transparent | Error | Transparent |
| Borde | No | Outline | No | No |
| Altura | 48px | 48px | 48px | 40px |
| Uso | Primario | Secundario | Destructivo | Terciario |
| Énfasis | Alto | Medio | Alto | Bajo |

---

## 🔄 Estados del Botón

### Normal
- Colores completos
- Interactivo
- Cursor pointer

### Disabled (onPressed = null)
- Colores desaturados
- No interactivo
- Cursor default

### Loading (isLoading = true)
- Spinner animado
- No interactivo
- onPressed ignorado

---

## 📱 Responsive

Los botones se adaptan automáticamente:
- Ancho flexible por defecto
- Altura fija para consistencia táctil
- Padding proporcional al contenido

---

## ✅ Checklist de Implementación

- [x] StatelessWidget
- [x] Props de UI únicamente
- [x] Sin lógica de negocio
- [x] Loading state
- [x] Icon opcional
- [x] Disabled state
- [x] Animaciones suaves
- [x] Semantics (accesibilidad)
- [x] Altura táctil (48px)
- [x] Colores desde Theme
- [x] Sin hardcode
- [x] Sin dependencias externas

---

**Versión**: 1.0  
**Fecha**: Febrero 16, 2026  
**Estado**: ✅ Production Ready
