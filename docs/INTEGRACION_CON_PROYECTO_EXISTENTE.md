# 🔗 Integración con Proyecto Existente

## 🎯 Objetivo

Integrar AKIVEX con tu sistema POS existente sin romper nada.

## 📋 Pasos de Integración

### 1. Actualizar main.dart (2 minutos)

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:provider/provider.dart' as legacy;

// Tus imports existentes
import 'services/auth_service.dart';
import 'providers/user_management_provider.dart';
import 'providers/config_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    // ✅ NUEVO: Wrapper de Riverpod
    ProviderScope(
      child: MultiProvider(
        // ✅ MANTÉN: Tus providers existentes
        providers: [
          legacy.ChangeNotifierProvider(
            create: (_) {
              final auth = AuthService();
              auth.initialize();
              return auth;
            },
          ),
          legacy.ChangeNotifierProvider(
            create: (_) => UserManagementProvider(),
          ),
          legacy.ChangeNotifierProvider(
            create: (_) => ConfigProvider(),
          ),
        ],
        child: const AppEntry(),
      ),
    ),
  );
}

// Tu código existente continúa igual...
```

### 2. Agregar Navegación a AKIVEX (5 minutos)

#### Opción A: Desde tu Drawer/Menu existente

```dart
// En tu drawer o menú principal
ListTile(
  leading: const Icon(Icons.restaurant),
  title: const Text('Restaurante (AKIVEX)'),
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const TablesDashboardScreen(),
      ),
    );
  },
),
```

#### Opción B: Desde tu Dashboard existente

```dart
// En tu dashboard
Card(
  child: InkWell(
    onTap: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const TablesDashboardScreen(),
        ),
      );
    },
    child: Column(
      children: [
        Icon(Icons.table_restaurant, size: 48),
        Text('Mesas'),
      ],
    ),
  ),
)
```

#### Opción C: Según tipo de negocio

```dart
// En tu código de navegación
final config = Provider.of<ConfigProvider>(context, listen: false);

if (config.isGastro) {
  // Usar AKIVEX
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const TablesDashboardScreen(),
    ),
  );
} else {
  // Usar tu sistema existente
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => YourExistingScreen(),
    ),
  );
}
```

### 3. Configurar Backend URL (1 minuto)

```dart
// lib/core/config/app_config.dart
factory AppConfig.development() {
  return const AppConfig(
    apiBaseUrl: 'http://192.168.2.33:8080/api',  // ← Tu IP actual
    wsBaseUrl: 'ws://192.168.2.33:8080/ws',
    enableLogging: true,
  );
}
```

### 4. Compartir Autenticación (Opcional, 10 minutos)

Si quieres que AKIVEX use el mismo JWT que tu sistema:

```dart
// lib/core/network/interceptors/auth_interceptor.dart
import '../../../services/auth_service.dart';  // Tu servicio existente

class AuthInterceptor extends Interceptor {
  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Rutas públicas
    final publicPaths = ['/auth/login', '/auth/register'];
    
    if (publicPaths.any((path) => options.path.contains(path))) {
      return handler.next(options);
    }

    // ✅ USAR: Tu AuthService existente
    final authService = AuthService();
    final token = authService.currentUser?.token;  // Ajusta según tu implementación
    
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    handler.next(options);
  }
}
```

### 5. Compartir Tenant ID (Opcional, 5 minutos)

Si tu sistema ya maneja multi-tenant:

```dart
// lib/core/config/app_config.dart
import '../services/auth_service.dart';  // Tu servicio

factory AppConfig.current {
  final authService = AuthService();
  final tenantId = authService.currentUser?.companyId;  // Ajusta según tu modelo
  
  return AppConfig.development().copyWith(
    tenantId: tenantId,
  );
}
```

## 🎨 Integración Visual

### Opción 1: Botón Flotante en Dashboard

```dart
// En tu dashboard existente
Scaffold(
  // ... tu código existente
  floatingActionButton: FloatingActionButton.extended(
    onPressed: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const TablesDashboardScreen(),
        ),
      );
    },
    icon: const Icon(Icons.restaurant),
    label: const Text('Restaurante'),
  ),
)
```

### Opción 2: Card en Grid

```dart
// En tu grid de módulos
GridView(
  children: [
    // Tus cards existentes...
    
    // ✅ NUEVO: Card de AKIVEX
    ModuleCard(
      title: 'Restaurante',
      icon: Icons.restaurant,
      color: Colors.orange,
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const TablesDashboardScreen(),
          ),
        );
      },
    ),
  ],
)
```

### Opción 3: Tab en TabBar

```dart
// En tu TabBar existente
TabBar(
  tabs: [
    // Tus tabs existentes...
    Tab(icon: Icon(Icons.point_of_sale), text: 'POS'),
    Tab(icon: Icon(Icons.inventory), text: 'Inventario'),
    
    // ✅ NUEVO: Tab de AKIVEX
    Tab(icon: Icon(Icons.restaurant), text: 'Restaurante'),
  ],
)

TabBarView(
  children: [
    // Tus vistas existentes...
    YourPOSScreen(),
    YourInventoryScreen(),
    
    // ✅ NUEVO: Vista de AKIVEX
    TablesDashboardScreen(),
  ],
)
```

## 🔄 Flujo de Usuario

### Flujo Completo Integrado

```
1. Usuario inicia sesión (tu sistema existente)
   ↓
2. Ve dashboard principal (tu sistema)
   ↓
3. Click en "Restaurante" o "Mesas"
   ↓
4. Navega a TablesDashboardScreen (AKIVEX)
   ↓
5. Usa features de AKIVEX:
   - Gestión de mesas
   - Órdenes con modificadores
   - División de cuenta
   - Comandas de cocina
   ↓
6. Regresa a tu sistema con botón back
```

## 🧪 Testing de Integración

### Test 1: Navegación Básica
```dart
// 1. Ejecutar app
flutter run

// 2. Login con tu sistema
// 3. Navegar a AKIVEX
// 4. Verificar que carga correctamente
// 5. Botón back funciona
```

### Test 2: Autenticación Compartida
```dart
// 1. Login con tu sistema
// 2. Navegar a AKIVEX
// 3. Crear orden (debe usar mismo JWT)
// 4. Verificar en logs que token se envía
```

### Test 3: Multi-tenant
```dart
// 1. Login con empresa A
// 2. Crear orden en AKIVEX
// 3. Logout
// 4. Login con empresa B
// 5. Verificar que no ve órdenes de empresa A
```

## 🎯 Casos de Uso

### Caso 1: Restaurante Nuevo
```dart
// Usuario nuevo que solo usa AKIVEX
// Navegar directo a TablesDashboardScreen
// No necesita tu sistema legacy
```

### Caso 2: Migración Gradual
```dart
// Usuario existente
// Usa tu sistema para inventario/reportes
// Usa AKIVEX para órdenes de restaurante
// Ambos sistemas coexisten
```

### Caso 3: Multi-negocio
```dart
// Usuario con varios negocios
// Retail → Tu sistema
// Restaurante → AKIVEX
// Decide según BusinessType
```

## 🔧 Troubleshooting

### Problema: "Provider not found"
```dart
// Solución: Asegúrate de tener ProviderScope en root
void main() {
  runApp(
    const ProviderScope(  // ← Esto es crítico
      child: MyApp(),
    ),
  );
}
```

### Problema: "No route defined"
```dart
// Solución: Usa Navigator.push, no named routes
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => const TablesDashboardScreen(),
  ),
);
```

### Problema: "Token not sent"
```dart
// Solución: Verifica AuthInterceptor
// Debe obtener token de tu AuthService
```

### Problema: "Wrong tenant data"
```dart
// Solución: Verifica TenantInterceptor
// Debe obtener tenantId correcto
```

## 📊 Ventajas de esta Integración

### ✅ No Rompe Nada
- Tu código existente sigue funcionando
- AKIVEX es un módulo adicional
- Puedes rollback fácilmente

### ✅ Migración Gradual
- Empieza con un negocio
- Expande a más negocios
- Sin big bang deployment

### ✅ Mejor de Ambos Mundos
- Tu sistema para lo que funciona bien
- AKIVEX para features avanzadas de restaurante
- Usuarios felices

### ✅ Mantenible
- Código separado
- Fácil de actualizar
- Fácil de debuggear

## 🚀 Próximos Pasos

1. ✅ Ejecutar `flutter pub get`
2. ✅ Actualizar main.dart
3. ✅ Agregar navegación
4. ✅ Configurar URL
5. ✅ Probar flujo completo
6. ✅ Compartir autenticación (opcional)
7. ✅ Compartir tenant (opcional)
8. ✅ Deploy a producción

## 📞 Soporte

Si tienes problemas:
1. Revisa `INICIO_RAPIDO.md`
2. Revisa `IMPLEMENTACION_FINAL.md`
3. Revisa logs de Dio (LoggingInterceptor)
4. Verifica que backend esté corriendo

---

**Tiempo de integración:** 10-20 minutos  
**Riesgo:** Bajo (no rompe nada)  
**Beneficio:** Alto (features profesionales)  
**Estado:** ✅ Listo para integrar
