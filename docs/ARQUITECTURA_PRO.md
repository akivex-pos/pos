# 🏗️ Arquitectura Profesional - AKIVEX POS

## 📐 Arquitectura Clean + SOLID + DDD

```
┌─────────────────────────────────────────────────────────────┐
│                    PRESENTATION LAYER                        │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │   Screens    │  │   Widgets    │  │   Providers  │      │
│  │  (UI Logic)  │  │ (Reusable)   │  │  (Riverpod)  │      │
│  └──────┬───────┘  └──────────────┘  └──────┬───────┘      │
│         │                                     │              │
├─────────┼─────────────────────────────────────┼──────────────┤
│         │          DATA LAYER                 │              │
│         │  ┌──────────────────────────────────▼────┐        │
│         │  │         Repositories                  │        │
│         │  │  (Business Logic + Data Access)       │        │
│         │  └──────────────┬────────────────────────┘        │
│         │                 │                                  │
├─────────┼─────────────────┼──────────────────────────────────┤
│         │    CORE LAYER   │                                  │
│         │  ┌──────────────▼────────┐  ┌──────────────┐      │
│         └──│     ApiClient          │  │    Config    │      │
│            │  (HTTP + Interceptors) │  │  (Env vars)  │      │
│            └────────────────────────┘  └──────────────┘      │
└─────────────────────────────────────────────────────────────┘
```

## 📁 Estructura de Carpetas

```
lib/
├── core/                           # Núcleo de la aplicación
│   ├── config/
│   │   └── app_config.dart        # Configuración por entorno
│   ├── network/
│   │   ├── api_client.dart        # Cliente HTTP profesional
│   │   └── interceptors/          # Interceptores Dio
│   │       ├── auth_interceptor.dart
│   │       ├── tenant_interceptor.dart
│   │       ├── logging_interceptor.dart
│   │       └── error_interceptor.dart
│   └── di/
│       └── injection.dart          # Dependency Injection
│
├── data/                           # Capa de datos
│   └── repositories/               # Repository Pattern
│       ├── product_repository.dart
│       ├── order_repository.dart
│       ├── kitchen_repository.dart
│       └── table_repository.dart
│
├── models/                         # Modelos de dominio
│   └── akivex/
│       ├── product.dart
│       ├── product_modifier.dart
│       ├── order.dart
│       ├── order_split.dart
│       ├── kitchen_order.dart
│       ├── table.dart
│       └── akivex_models.dart
│
├── presentation/                   # Capa de presentación
│   ├── providers/                  # State Management (Riverpod)
│   │   ├── product_provider.dart
│   │   ├── order_provider.dart
│   │   ├── kitchen_provider.dart
│   │   └── table_provider.dart
│   ├── screens/                    # Pantallas
│   │   └── restaurant/
│   │       └── order_screen.dart
│   └── widgets/                    # Widgets reutilizables
│       └── order/
│           ├── product_grid.dart
│           ├── order_summary.dart
│           ├── modifier_dialog.dart
│           └── split_payment_dialog.dart
│
├── services/                       # Servicios existentes
│   ├── auth_service.dart
│   └── session_manager.dart
│
└── utils/                          # Utilidades
    └── currency_formatter.dart
```

## 🎯 Principios Aplicados

### 1. SOLID

- **S**ingle Responsibility: Cada clase tiene una única responsabilidad
- **O**pen/Closed: Abierto para extensión, cerrado para modificación
- **L**iskov Substitution: Interfaces abstractas para repositorios
- **I**nterface Segregation: Interfaces específicas por dominio
- **D**ependency Inversion: Inyección de dependencias con Riverpod

### 2. Clean Architecture

- **Separation of Concerns**: Capas bien definidas
- **Dependency Rule**: Las dependencias apuntan hacia adentro
- **Testability**: Fácil de testear cada capa independientemente

### 3. Repository Pattern

- Abstrae el acceso a datos
- Facilita cambio de fuente de datos
- Mejora testabilidad

### 4. Dependency Injection

- Riverpod para DI
- Configuración centralizada
- Fácil de mockear en tests

## 🚀 Cómo Usar

### 1. Configuración Inicial

```dart
// main.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  runApp(
    const ProviderScope(  // Riverpod wrapper
      child: MyApp(),
    ),
  );
}
```

### 2. Usar Providers en Pantallas

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'presentation/providers/order_provider.dart';

class MyScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Leer estado
    final orderState = ref.watch(orderProvider);
    
    // Ejecutar acciones
    ref.read(orderProvider.notifier).createOrder(
      tableId: 1,
      type: OrderType.dineIn,
    );
    
    return Scaffold(
      body: orderState.isLoading
          ? CircularProgressIndicator()
          : ListView(...),
    );
  }
}
```

### 3. Crear Nueva Feature

#### Paso 1: Crear Modelo
```dart
// lib/models/akivex/mi_modelo.dart
class MiModelo {
  final int id;
  final String name;
  
  MiModelo({required this.id, required this.name});
  
  factory MiModelo.fromJson(Map<String, dynamic> json) {
    return MiModelo(
      id: json['id'],
      name: json['name'],
    );
  }
  
  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name};
  }
}
```

#### Paso 2: Crear Repositorio
```dart
// lib/data/repositories/mi_repository.dart
abstract class MiRepository {
  Future<List<MiModelo>> getAll();
  Future<MiModelo> getById(int id);
}

class MiRepositoryImpl implements MiRepository {
  final ApiClient _apiClient;
  
  MiRepositoryImpl(this._apiClient);
  
  @override
  Future<List<MiModelo>> getAll() async {
    final response = await _apiClient.get('/mi-endpoint');
    return (response.data as List)
        .map((json) => MiModelo.fromJson(json))
        .toList();
  }
  
  @override
  Future<MiModelo> getById(int id) async {
    final response = await _apiClient.get('/mi-endpoint/$id');
    return MiModelo.fromJson(response.data);
  }
}
```

#### Paso 3: Registrar en DI
```dart
// lib/core/di/injection.dart
final miRepositoryProvider = Provider<MiRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return MiRepositoryImpl(apiClient);
});
```

#### Paso 4: Crear Provider
```dart
// lib/presentation/providers/mi_provider.dart
class MiState {
  final List<MiModelo> items;
  final bool isLoading;
  final String? error;
  
  const MiState({
    this.items = const [],
    this.isLoading = false,
    this.error,
  });
  
  MiState copyWith({
    List<MiModelo>? items,
    bool? isLoading,
    String? error,
  }) {
    return MiState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class MiNotifier extends StateNotifier<MiState> {
  final MiRepository _repository;
  
  MiNotifier(this._repository) : super(const MiState());
  
  Future<void> loadItems() async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      final items = await _repository.getAll();
      state = state.copyWith(items: items, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final miProvider = StateNotifierProvider<MiNotifier, MiState>((ref) {
  final repository = ref.watch(miRepositoryProvider);
  return MiNotifier(repository);
});
```

#### Paso 5: Usar en UI
```dart
class MiScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(miProvider);
    
    return Scaffold(
      body: state.isLoading
          ? CircularProgressIndicator()
          : ListView.builder(
              itemCount: state.items.length,
              itemBuilder: (context, index) {
                final item = state.items[index];
                return ListTile(title: Text(item.name));
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          ref.read(miProvider.notifier).loadItems();
        },
        child: Icon(Icons.refresh),
      ),
    );
  }
}
```

## 🧪 Testing

### Unit Test (Repository)
```dart
void main() {
  late MiRepository repository;
  late MockApiClient mockApiClient;
  
  setUp(() {
    mockApiClient = MockApiClient();
    repository = MiRepositoryImpl(mockApiClient);
  });
  
  test('getAll returns list of items', () async {
    when(mockApiClient.get('/mi-endpoint'))
        .thenAnswer((_) async => Response(data: [...]));
    
    final result = await repository.getAll();
    
    expect(result, isA<List<MiModelo>>());
    expect(result.length, greaterThan(0));
  });
}
```

### Widget Test
```dart
void main() {
  testWidgets('MiScreen shows loading indicator', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: MiScreen()),
      ),
    );
    
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
```

## 📊 Ventajas de esta Arquitectura

### ✅ Escalabilidad
- Fácil agregar nuevas features
- Código organizado y mantenible
- Separación clara de responsabilidades

### ✅ Testabilidad
- Cada capa se puede testear independientemente
- Fácil mockear dependencias
- Tests rápidos y confiables

### ✅ Mantenibilidad
- Código limpio y legible
- Fácil de entender para nuevos desarrolladores
- Cambios localizados

### ✅ Rendimiento
- Riverpod optimiza re-renders
- Caché automático de providers
- Lazy loading de dependencias

### ✅ Profesionalismo
- Patrones de diseño industry-standard
- Código production-ready
- Fácil de escalar a equipos grandes

## 🔧 Configuración de Entornos

```dart
// Desarrollo
flutter run --dart-define=ENV=dev

// Staging
flutter run --dart-define=ENV=staging

// Producción
flutter run --dart-define=ENV=prod --release
```

## 📚 Recursos

- [Riverpod Documentation](https://riverpod.dev/)
- [Clean Architecture](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html)
- [SOLID Principles](https://en.wikipedia.org/wiki/SOLID)
- [Repository Pattern](https://martinfowler.com/eaaCatalog/repository.html)

---

**Arquitectura diseñada por:** Kiro AI Senior Flutter Developer  
**Fecha:** Febrero 16, 2026  
**Versión:** 1.0 Pro  
**Estado:** ✅ Production Ready
