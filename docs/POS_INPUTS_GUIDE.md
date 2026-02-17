# 📝 POS Inputs - Guía de Uso

## 📋 Descripción

Componentes de inputs enterprise-grade reutilizables y desacoplados para AKIVEX POS, construidos sobre el Design System implementado.

---

## 🎯 Componentes Disponibles

### 1. PosTextField
Input de texto general para cualquier tipo de dato.

### 2. PosSearchField
Input optimizado para búsquedas con icono y botón clear.

### 3. PosAmountField
Input especializado para montos monetarios con formato.

### 4. PosPasswordField
Input de contraseña con toggle de visibilidad.

---

## 📦 Importación

```dart
import 'package:sistema_pos/presentation/widgets/common/pos_inputs.dart';
```

---

## 🎨 PosTextField

### Características
- Input de texto general
- Soporte para múltiples líneas
- Iconos opcionales (prefix/suffix)
- Estados: normal, focus, error, disabled
- Validación visual
- Formatters personalizables

### Props

| Prop | Tipo | Requerido | Default | Descripción |
|------|------|-----------|---------|-------------|
| label | String? | ❌ | null | Etiqueta del campo |
| hint | String? | ❌ | null | Texto de ayuda |
| errorText | String? | ❌ | null | Mensaje de error |
| controller | TextEditingController? | ❌ | null | Controlador |
| onChanged | ValueChanged<String>? | ❌ | null | Callback al cambiar |
| onTap | VoidCallback? | ❌ | null | Callback al tocar |
| enabled | bool | ❌ | true | Campo habilitado |
| readOnly | bool | ❌ | false | Solo lectura |
| maxLines | int? | ❌ | 1 | Líneas máximas |
| maxLength | int? | ❌ | null | Caracteres máximos |
| keyboardType | TextInputType? | ❌ | null | Tipo de teclado |
| inputFormatters | List? | ❌ | null | Formateadores |
| prefixIcon | IconData? | ❌ | null | Icono izquierdo |
| suffixIcon | IconData? | ❌ | null | Icono derecho |
| onSuffixIconTap | VoidCallback? | ❌ | null | Tap en suffix |
| textCapitalization | TextCapitalization | ❌ | none | Capitalización |
| textInputAction | TextInputAction? | ❌ | null | Acción del teclado |
| focusNode | FocusNode? | ❌ | null | Nodo de foco |

### Ejemplos de Uso

#### Básico
```dart
PosTextField(
  label: 'Nombre',
  hint: 'Ingrese el nombre',
  onChanged: (value) {
    print(value);
  },
)
```

#### Con Validación
```dart
PosTextField(
  label: 'Email',
  hint: 'correo@ejemplo.com',
  errorText: emailError, // null si no hay error
  keyboardType: TextInputType.emailAddress,
  onChanged: _validateEmail,
)
```

#### Con Iconos
```dart
PosTextField(
  label: 'Teléfono',
  prefixIcon: Icons.phone,
  keyboardType: TextInputType.phone,
  onChanged: (value) {},
)
```

#### Multilinea
```dart
PosTextField(
  label: 'Notas',
  hint: 'Ingrese observaciones',
  maxLines: 4,
  maxLength: 200,
  onChanged: (value) {},
)
```

#### Solo Lectura
```dart
PosTextField(
  label: 'ID Orden',
  controller: TextEditingController(text: '#12345'),
  readOnly: true,
  enabled: false,
)
```

---

## 🎨 PosSearchField

### Características
- Optimizado para búsquedas
- Icono de búsqueda integrado
- Botón clear automático
- Diseño minimalista
- Sin label (solo hint)

### Props

| Prop | Tipo | Requerido | Default | Descripción |
|------|------|-----------|---------|-------------|
| hint | String? | ❌ | 'Buscar...' | Texto de ayuda |
| controller | TextEditingController? | ❌ | null | Controlador |
| onChanged | ValueChanged<String>? | ❌ | null | Callback al cambiar |
| onClear | VoidCallback? | ❌ | null | Callback al limpiar |
| enabled | bool | ❌ | true | Campo habilitado |
| autofocus | bool | ❌ | false | Foco automático |
| focusNode | FocusNode? | ❌ | null | Nodo de foco |

### Ejemplos de Uso

#### Básico
```dart
PosSearchField(
  hint: 'Buscar productos...',
  onChanged: (query) {
    _filterProducts(query);
  },
)
```

#### Con Controller
```dart
final searchController = TextEditingController();

PosSearchField(
  controller: searchController,
  hint: 'Buscar por nombre o código',
  onChanged: _handleSearch,
  onClear: () {
    setState(() {
      filteredItems = allItems;
    });
  },
)
```

#### Con Autofocus
```dart
PosSearchField(
  hint: 'Buscar...',
  autofocus: true,
  onChanged: _search,
)
```

---

## 🎨 PosAmountField

### Características
- Especializado para montos
- Formato numérico automático
- Símbolo de moneda
- Alineación derecha
- Teclado numérico
- Decimales configurables

### Props

| Prop | Tipo | Requerido | Default | Descripción |
|------|------|-----------|---------|-------------|
| label | String? | ❌ | null | Etiqueta del campo |
| hint | String? | ❌ | '0.00' | Texto de ayuda |
| errorText | String? | ❌ | null | Mensaje de error |
| controller | TextEditingController? | ❌ | null | Controlador |
| onChanged | ValueChanged<String>? | ❌ | null | Callback al cambiar |
| enabled | bool | ❌ | true | Campo habilitado |
| currencySymbol | String | ❌ | '\$' | Símbolo de moneda |
| decimalDigits | int | ❌ | 2 | Decimales permitidos |
| focusNode | FocusNode? | ❌ | null | Nodo de foco |

### Ejemplos de Uso

#### Básico
```dart
PosAmountField(
  label: 'Total',
  onChanged: (value) {
    final amount = double.tryParse(value) ?? 0;
    print('Monto: \$amount');
  },
)
```

#### Con Validación
```dart
PosAmountField(
  label: 'Monto a Pagar',
  hint: '0.00',
  errorText: amountError,
  controller: amountController,
  onChanged: _validateAmount,
)
```

#### Moneda Personalizada
```dart
PosAmountField(
  label: 'Precio',
  currencySymbol: 'COP',
  decimalDigits: 0,
  onChanged: (value) {},
)
```

---

## 🎨 PosPasswordField

### Características
- Input de contraseña
- Toggle de visibilidad
- Icono de candado
- Texto oculto por defecto
- Accesibilidad completa

### Props

| Prop | Tipo | Requerido | Default | Descripción |
|------|------|-----------|---------|-------------|
| label | String? | ❌ | 'Contraseña' | Etiqueta del campo |
| hint | String? | ❌ | null | Texto de ayuda |
| errorText | String? | ❌ | null | Mensaje de error |
| controller | TextEditingController? | ❌ | null | Controlador |
| onChanged | ValueChanged<String>? | ❌ | null | Callback al cambiar |
| onSubmitted | VoidCallback? | ❌ | null | Callback al enviar |
| enabled | bool | ❌ | true | Campo habilitado |
| autofocus | bool | ❌ | false | Foco automático |
| focusNode | FocusNode? | ❌ | null | Nodo de foco |

### Ejemplos de Uso

#### Básico
```dart
PosPasswordField(
  label: 'Contraseña',
  onChanged: (value) {
    password = value;
  },
)
```

#### Con Validación
```dart
PosPasswordField(
  label: 'Contraseña',
  hint: 'Mínimo 6 caracteres',
  errorText: passwordError,
  controller: passwordController,
  onChanged: _validatePassword,
)
```

#### Login Form
```dart
PosPasswordField(
  label: 'Contraseña',
  autofocus: false,
  onSubmitted: _handleLogin,
  onChanged: (value) {
    setState(() => password = value);
  },
)
```

---

## 🎯 Patrones de Uso Comunes

### Formulario de Login
```dart
Column(
  children: [
    PosTextField(
      label: 'Usuario',
      prefixIcon: Icons.person,
      textInputAction: TextInputAction.next,
      onChanged: (value) => username = value,
    ),
    SizedBox(height: AppSpacing.lg),
    PosPasswordField(
      label: 'Contraseña',
      onSubmitted: _handleLogin,
      onChanged: (value) => password = value,
    ),
    SizedBox(height: AppSpacing.xl),
    PosPrimaryButton(
      label: 'INICIAR SESIÓN',
      width: double.infinity,
      onPressed: _handleLogin,
    ),
  ],
)
```

### Búsqueda con Filtros
```dart
Column(
  children: [
    PosSearchField(
      hint: 'Buscar productos...',
      controller: searchController,
      onChanged: _filterProducts,
      onClear: _clearFilters,
    ),
    SizedBox(height: AppSpacing.md),
    Expanded(
      child: ListView.builder(
        itemCount: filteredProducts.length,
        itemBuilder: (context, index) {
          return ProductTile(filteredProducts[index]);
        },
      ),
    ),
  ],
)
```

### Formulario de Producto
```dart
Column(
  children: [
    PosTextField(
      label: 'Nombre del Producto',
      errorText: nameError,
      controller: nameController,
      textCapitalization: TextCapitalization.words,
      onChanged: _validateName,
    ),
    SizedBox(height: AppSpacing.lg),
    PosAmountField(
      label: 'Precio',
      errorText: priceError,
      controller: priceController,
      onChanged: _validatePrice,
    ),
    SizedBox(height: AppSpacing.lg),
    PosTextField(
      label: 'Código de Barras',
      prefixIcon: Icons.qr_code,
      keyboardType: TextInputType.number,
      onChanged: (value) => barcode = value,
    ),
    SizedBox(height: AppSpacing.lg),
    PosTextField(
      label: 'Descripción',
      maxLines: 3,
      maxLength: 200,
      onChanged: (value) => description = value,
    ),
  ],
)
```

### Pago con Validación
```dart
Column(
  children: [
    PosAmountField(
      label: 'Monto Recibido',
      errorText: receivedError,
      controller: receivedController,
      onChanged: _calculateChange,
    ),
    SizedBox(height: AppSpacing.lg),
    PosAmountField(
      label: 'Cambio',
      enabled: false,
      controller: changeController,
    ),
    SizedBox(height: AppSpacing.xl),
    PosPrimaryButton(
      label: 'CONFIRMAR PAGO',
      width: double.infinity,
      enabled: canConfirm,
      onPressed: _confirmPayment,
    ),
  ],
)
```

---

## ✅ Estados del Input

### Normal
- Borde: Outline color
- Fondo: Surface
- Texto: TextPrimary

### Focus
- Borde: Primary (2px)
- Fondo: Surface
- Texto: TextPrimary

### Error
- Borde: Error color
- Mensaje de error visible
- Texto: TextPrimary

### Disabled
- Borde: Disabled color
- Fondo: Disabled
- Texto: TextDisabled
- No interactivo

---

## 🎨 Validación Visual

### Ejemplo de Validación
```dart
class _MyFormState extends State<MyForm> {
  final _nameController = TextEditingController();
  String? _nameError;

  void _validateName(String value) {
    setState(() {
      if (value.isEmpty) {
        _nameError = 'El nombre es requerido';
      } else if (value.length < 3) {
        _nameError = 'Mínimo 3 caracteres';
      } else {
        _nameError = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return PosTextField(
      label: 'Nombre',
      controller: _nameController,
      errorText: _nameError,
      onChanged: _validateName,
    );
  }
}
```

---

## 🚫 Anti-Patrones (NO HACER)

### ❌ Validación de Negocio en Widget
```dart
// MAL
PosTextField(
  label: 'Email',
  onChanged: (value) async {
    // ❌ Lógica de negocio aquí
    final exists = await repository.checkEmail(value);
    if (exists) showError();
  },
)

// BIEN
PosTextField(
  label: 'Email',
  errorText: emailError, // ✅ Estado manejado en padre
  onChanged: _handleEmailChange,
)

void _handleEmailChange(String value) {
  // Validación en el widget padre
  setState(() {
    emailError = _validateEmail(value);
  });
}
```

### ❌ Hardcodear Colores
```dart
// MAL
TextField(
  decoration: InputDecoration(
    fillColor: Color(0xFFFFFFFF), // ❌
    focusedBorder: OutlineInputBorder(
      borderSide: BorderSide(color: Color(0xFF2563EB)), // ❌
    ),
  ),
)

// BIEN
PosTextField(...) // ✅ Usa AppColors del Design System
```

### ❌ Sin Accesibilidad
```dart
// MAL
TextField(
  decoration: InputDecoration(
    hintText: 'Buscar',
  ),
)

// BIEN
PosSearchField(
  hint: 'Buscar productos',
) // ✅ Semantics incluido
```

---

## 📊 Comparación de Inputs

| Característica | TextField | SearchField | AmountField | PasswordField |
|----------------|-----------|-------------|-------------|---------------|
| Uso | General | Búsquedas | Montos | Contraseñas |
| Icono | Opcional | Fijo (search) | Fijo (currency) | Fijo (lock) |
| Formato | Libre | Texto | Numérico | Texto |
| Clear Button | Manual | Automático | No | No |
| Toggle | No | No | No | Sí (visibility) |
| Teclado | Configurable | Texto | Numérico | Texto |

---

## 🎯 Formatters Útiles

### Solo Números
```dart
PosTextField(
  label: 'Cantidad',
  keyboardType: TextInputType.number,
  inputFormatters: [
    FilteringTextInputFormatter.digitsOnly,
  ],
)
```

### Solo Letras
```dart
PosTextField(
  label: 'Nombre',
  inputFormatters: [
    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
  ],
)
```

### Límite de Caracteres
```dart
PosTextField(
  label: 'Código',
  maxLength: 10,
  inputFormatters: [
    LengthLimitingTextInputFormatter(10),
  ],
)
```

### Mayúsculas
```dart
PosTextField(
  label: 'Código',
  textCapitalization: TextCapitalization.characters,
)
```

---

## ✅ Checklist de Implementación

- [x] UI pura (sin lógica de negocio)
- [x] Validación visual únicamente
- [x] Estados (focus/error/disabled)
- [x] Iconos opcionales
- [x] Compatible con ThemeData
- [x] Sin hardcode de colores
- [x] Semantics (accesibilidad)
- [x] Código limpio
- [x] Production ready

---

**Versión**: 1.0  
**Fecha**: Febrero 16, 2026  
**Estado**: ✅ Production Ready
