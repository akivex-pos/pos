# 🚀 Inicio Rápido - AKIVEX POS

## ⚡ 3 Pasos para Empezar

### 1️⃣ Instalar Dependencias (30 segundos)
```bash
flutter pub get
```

### 2️⃣ Actualizar main.dart (1 minuto)
```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  runApp(
    const ProviderScope(  // ← Agregar esta línea
      child: MyApp(),     // ← Tu app existente
    ),
  );
}
```

### 3️⃣ Configurar Backend (30 segundos)
```dart
// lib/core/config/app_config.dart - línea 18
factory AppConfig.development() {
  return const AppConfig(
    apiBaseUrl: 'http://192.168.2.33:8080/api',  // ← Tu IP aquí
    wsBaseUrl: 'ws://192.168.2.33:8080/ws',
    enableLogging: true,
  );
}
```

## 🎯 Usar en tu App

### Opción A: Dashboard de Mesas
```dart
import 'package:sistema_pos/presentation/screens/restaurant/tables_dashboard_screen.dart';

// En cualquier parte de tu app:
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => const TablesDashboardScreen(),
  ),
);
```

### Opción B: Orden Directa
```dart
import 'package:sistema_pos/presentation/screens/restaurant/order_screen.dart';

Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => const RestaurantOrderScreen(tableId: 1),
  ),
);
```

### Opción C: Pantalla de Cocina
```dart
import 'package:sistema_pos/presentation/screens/restaurant/kitchen_screen.dart';

Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => const KitchenScreen(),
  ),
);
```

## 📱 Flujo Completo

```
1. Usuario abre app
   ↓
2. Navega a TablesDashboardScreen
   ↓
3. Ve mesas disponibles/ocupadas
   ↓
4. Click en mesa → RestaurantOrderScreen
   ↓
5. Agrega productos
   ↓
6. Agrega modificadores (sin cebolla, extra queso, etc.)
   ↓
7. Envía a cocina → KitchenScreen
   ↓
8. Cocina prepara orden
   ↓
9. Divide cuenta (opcional)
   ↓
10. Paga → Orden completada ✅
```

## 🎨 Lo que Obtienes

### ✅ Pantallas Profesionales
- Dashboard de mesas con estadísticas
- Pantalla de orden con modificadores
- Pantalla de cocina con estados
- Diálogos modernos y animados

### ✅ Arquitectura Enterprise
- Clean Architecture
- Repository Pattern
- Riverpod State Management
- Interceptores HTTP profesionales

### ✅ Features Completas
- Productos con modificadores
- División de cuenta
- Comandas de cocina
- Multi-tenant
- JWT Authentication

## 🧪 Probar Rápido

```bash
# 1. Ejecutar app
flutter run

# 2. En tu app, agregar botón de prueba:
ElevatedButton(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const TablesDashboardScreen(),
      ),
    );
  },
  child: const Text('Abrir AKIVEX'),
)

# 3. ¡Listo! Ya tienes un POS profesional
```

## 📚 Documentación

- **README_AKIVEX.md** - Documentación completa
- **docs/ARQUITECTURA_PRO.md** - Arquitectura y patrones
- **docs/IMPLEMENTACION_FINAL.md** - Guía detallada
- **docs/CHECKLIST_COMPLETO.md** - Checklist de implementación

## 🎯 Ejemplo Completo

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sistema_pos/presentation/screens/restaurant/tables_dashboard_screen.dart';

void main() {
  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AKIVEX POS',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AKIVEX POS')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const TablesDashboardScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.table_restaurant),
              label: const Text('Mesas'),
            ),
          ],
        ),
      ),
    );
  }
}
```

## 🔥 Features Destacadas

### 1. Modificadores Inteligentes
```dart
// Automáticamente muestra diálogo de modificadores
// cuando agregas un producto que los tiene
```

### 2. División de Cuenta
```dart
// Divide en partes iguales, por item, o personalizado
// Procesa pagos individuales
```

### 3. Comandas de Cocina
```dart
// Envía a diferentes estaciones (Cocina, Bar, Parrilla, etc.)
// Estados: Pendiente → Preparando → Listo → Entregado
// Auto-refresh cada 10 segundos
```

### 4. Dashboard en Tiempo Real
```dart
// Estadísticas de mesas
// Estados visuales (Disponible, Ocupada, Reservada)
// Navegación fluida
```

## 💡 Tips Pro

### Tip 1: Hot Reload
```dart
// Todos los providers soportan hot reload
// Cambia código y ve resultados instantáneamente
```

### Tip 2: Error Handling
```dart
// Todos los errores se manejan automáticamente
// Mensajes claros para el usuario
```

### Tip 3: Loading States
```dart
// Todos los providers tienen isLoading
// UI reactiva automáticamente
```

### Tip 4: Type Safety
```dart
// Todo es type-safe
// Errores en compile-time, no en runtime
```

## 🎓 Aprende Más

### Riverpod
```dart
// Leer estado
final state = ref.watch(orderProvider);

// Ejecutar acción
ref.read(orderProvider.notifier).createOrder(...);

// Escuchar cambios
ref.listen(orderProvider, (previous, next) {
  // Reaccionar a cambios
});
```

### Repository Pattern
```dart
// Toda la lógica de negocio en repositorios
// Fácil de testear
// Fácil de cambiar fuente de datos
```

### Clean Architecture
```dart
// Presentation → Data → Core
// Dependencias apuntan hacia adentro
// Testeable e independiente
```

## 🏆 Resultado Final

Después de seguir estos pasos tendrás:

✅ Un POS profesional funcionando  
✅ Arquitectura enterprise-level  
✅ Código mantenible y escalable  
✅ UI moderna y fluida  
✅ Features completas de restaurante  

## 📞 ¿Necesitas Ayuda?

1. Revisa `docs/IMPLEMENTACION_FINAL.md`
2. Revisa `docs/ARQUITECTURA_PRO.md`
3. Revisa `README_AKIVEX.md`
4. Revisa `docs/CHECKLIST_COMPLETO.md`

---

**Tiempo total de setup:** 2 minutos  
**Nivel de código:** Senior/Enterprise  
**Estado:** ✅ Production Ready  
**Fecha:** Febrero 16, 2026

¡Disfruta tu POS profesional! 🚀
