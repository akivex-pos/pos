import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import 'models/profitability_report.dart';
import 'models/reception_history_item.dart';
import 'models/saas_dashboard_metrics.dart';
import 'models/saas_onboarding_request.dart';
import 'models/scanned_item.dart';
import 'models/stock_prediction.dart';
import 'models/supplier.dart';
import 'models/tenant_company.dart';
import 'models/user.dart';
import 'models/menu_category.dart';
import 'sales_summary_model.dart';
import 'table_model.dart';
import 'product_model.dart';
import 'order_item_model.dart';
import 'services/dio_interceptor.dart';
import 'models/shift.dart';
import 'models/shift_total.dart';
import 'models/pos_transaction.dart';
import 'models/business_config.dart';
import 'models/register_request.dart';

/// Excepción semántica para mesa sin orden activa
class NoActiveOrderException implements Exception {
  final String message;
  const NoActiveOrderException([this.message = 'No hay orden activa']);

  @override
  String toString() => 'NoActiveOrderException: $message';
}

/// Mapper simple por si quieres adaptar el JSON de órdenes al modelo POS.
class PosTransactionMapper {
  static PosTransaction fromJson(Map<String, dynamic> json) {
    return PosTransaction.fromJson(json);
  }
}

class ApiService {
  final Dio _dio;

  factory ApiService() {
    final dio = Dio(
      BaseOptions(
        baseUrl: 'http://192.168.2.33:8080/api',
        connectTimeout: const Duration(seconds: 5),
        receiveTimeout: const Duration(seconds: 5),
      ),
    );

    dio.interceptors.add(DioInterceptor());

    return ApiService._internal(dio);
  }

  ApiService._internal(this._dio);

  // ---------------------------------------------------------------------------
  // CONFIGURACIÓN (NUEVO)
  // ---------------------------------------------------------------------------

  Future<BusinessConfig> getBusinessRules() async {
    try {
      final response = await _dio.get('/v1/config/business-rules');
      return BusinessConfig.fromJson(response.data);
    } catch (e) {
      debugPrint('Error cargando business rules, usando GASTRO por defecto: $e');
      return BusinessConfig.defaultGastro();
    }
  }

  // ---------------------------------------------------------------------------
  // AUTENTICACIÓN
  // ---------------------------------------------------------------------------

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _dio.post(
        '/auth/login',
        data: {'email': email, 'password': password},
      );
      return Map<String, dynamic>.from(response.data as Map);
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map && data['message'] is String) {
        throw data['message'];
      }
      throw 'Error de autenticación';
    }
  }

  Future<void> register(RegisterRequest data) async {
    try {
      await _dio.post('/auth/register', data: data.toJson());
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Error en el registro';
    }
  }

  Future<void> registerSaaS(SaaSOnboardingRequest data) async {
    try {
      await _dio.post('/auth/register-saas', data: data.toJson());
    } on DioException catch (e) {
      final msg = e.response?.data;
      throw msg is Map && msg['message'] is String
          ? msg['message']
          : 'Error en el registro de la empresa';
    }
  }

  // ---------------------------------------------------------------------------
  // GESTIÓN DE USUARIOS (ADMIN)
  // ---------------------------------------------------------------------------

  Future<List<User>> getUsers() async {
    try {
      final response = await _dio.get('/admin/users');
      final list = response.data as List<dynamic>;
      return list.map((item) => User.fromJson(item)).toList();
    } catch (_) {
      throw 'Error al cargar usuarios';
    }
  }

  Future<User> createUser(
      String username,
      String email,
      String password,
      Role role,
      ) async {
    try {
      final response = await _dio.post(
        '/admin/users',
        data: {
          'username': username,
          'email': email,
          'password': password,
          'role': role.name,
        },
      );
      return User.fromJson(response.data);
    } on DioException catch (e) {
      final msg = e.response?.data;
      throw msg is Map && msg['message'] is String
          ? msg['message']
          : 'Error al crear usuario';
    }
  }

  Future<User> updateUser(
      int id,
      String username,
      Role role,
      ) async {
    try {
      final response = await _dio.put(
        '/admin/users/$id',
        data: {
          'username': username,
          'role': role.name,
        },
      );
      return User.fromJson(response.data);
    } on DioException catch (e) {
      final msg = e.response?.data;
      throw msg is Map && msg['message'] is String
          ? msg['message']
          : 'Error al actualizar usuario';
    }
  }

  Future<void> updateUserStatus(int id, bool isActive) async {
    try {
      await _dio.patch(
        '/admin/users/$id/status',
        data: {'active': isActive},
      );
    } on DioException catch (e) {
      final msg = e.response?.data;
      throw msg is Map && msg['message'] is String
          ? msg['message']
          : 'Error al cambiar el estado del usuario';
    }
  }

  // ---------------------------------------------------------------------------
  // DASHBOARD Y REPORTES
  // ---------------------------------------------------------------------------

  Future<SalesSummary> getSalesSummary({DateTimeRange? dateRange}) async {
    try {
      final response = await _dio.get(
        '/dashboard/summary',
        queryParameters: {
          if (dateRange != null)
            'startDate': dateRange.start.toIso8601String(),
          if (dateRange != null)
            'endDate': dateRange.end.toIso8601String(),
        },
      );
      final data = response.data as Map<String, dynamic>;
      return SalesSummary.fromJson(data);
    } catch (e) {
      debugPrint('Error al cargar resumen de ventas: $e');
      return SalesSummary.empty();
    }
  }

  Future<List<StockPrediction>> getStockPredictions() async {
    try {
      final response = await _dio.get('/inventory/predictions');
      final list = response.data as List<dynamic>;
      return list.map((item) => StockPrediction.fromJson(item)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<ProfitabilityReport> getProfitabilityReport({
    DateTimeRange? dateRange,
  }) async {
    try {
      final response = await _dio.get(
        '/reports/profitability',
        queryParameters: {
          if (dateRange != null)
            'startDate': dateRange.start.toIso8601String(),
          if (dateRange != null)
            'endDate': dateRange.end.toIso8601String(),
        },
      );

      final data = response.data as Map<String, dynamic>;
      return ProfitabilityReport.fromJson(data);
    } catch (e) {
      debugPrint('Error fetching profitability report: $e');
      return ProfitabilityReport.empty();
    }
  }

  // ---------------------------------------------------------------------------
  // PRODUCTOS E INVENTARIO
  // ---------------------------------------------------------------------------

  Future<List<Product>> getProducts() async {
    try {
      final response = await _dio.get('/products');
      final list = response.data as List<dynamic>;
      return list.map((item) => Product.fromJson(item)).toList();
    } catch (_) {
      throw 'Error al cargar los productos';
    }
  }

  Future<List<Product>> searchProducts(String query) async {
    try {
      final response = await _dio.get(
        '/products/search',
        queryParameters: {'name': query},
      );
      final list = response.data as List<dynamic>;
      return list.map((item) => Product.fromJson(item)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> updateProductStatus(int productId, bool isActive) async {
    try {
      await _dio.patch(
        '/products/$productId/status',
        data: {'active': isActive},
      );
    } on DioException catch (e) {
      final msg = e.response?.data;
      throw msg is Map && msg['message'] is String
          ? msg['message']
          : 'Error al actualizar el producto';
    }
  }

  Future<Product> createProduct(Map<String, dynamic> productData) async {
    try {
      final response = await _dio.post('/products', data: productData);
      return Product.fromJson(response.data);
    } on DioException catch (e) {
      final msg = e.response?.data;
      throw msg is Map && msg['message'] is String
          ? msg['message']
          : 'Error al crear el producto';
    }
  }

  Future<Product> updateProduct(int id, Map<String, dynamic> productData) async {
    try {
      debugPrint('UPDATE PRODUCT [$id] PAYLOAD: $productData');
      final response = await _dio.put('/products/$id', data: productData);
      return Product.fromJson(response.data);
    } on DioException catch (e) {
      final msg = e.response?.data;
      debugPrint('Error al actualizar producto: $msg');
      throw msg is Map && msg['message'] is String
          ? msg['message']
          : 'Error al actualizar el producto';
    }
  }

  Future<void> adjustStock(int productId, int adjustment) async {
    try {
      await _dio.patch(
        '/products/$productId/stock',
        data: {'adjustment': adjustment},
      );
    } on DioException catch (e) {
      final msg = e.response?.data;
      throw msg is Map && msg['message'] is String
          ? msg['message']
          : 'Error al ajustar el stock';
    }
  }

  Future<void> importProductsFromExcel(
      List<int> bytes,
      String fileName,
      ) async {
    try {
      final formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(bytes, filename: fileName),
      });
      await _dio.post('/products/import', data: formData);
    } on DioException catch (e) {
      final msg = e.response?.data;
      throw msg is Map && msg['message'] is String
          ? msg['message']
          : 'Error al importar productos';
    }
  }

  // --- CATEGORÍAS (MENÚ) -----------------------------------------------------

  Future<List<MenuCategory>> getCategories() async {
    try {
      final response = await _dio.get('/categories');
      final list = response.data as List<dynamic>;
      return list.map((item) => MenuCategory.fromJson(item)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<MenuCategory> createCategory(String name) async {
    try {
      final response =
      await _dio.post('/categories', data: {'name': name});
      return MenuCategory.fromJson(response.data);
    } on DioException catch (e) {
      final msg = e.response?.data;
      throw msg is Map && msg['message'] is String
          ? msg['message']
          : 'Error al crear categoría';
    }
  }

  Future<MenuCategory> updateCategory(int id, String name) async {
    try {
      final response =
      await _dio.put('/categories/$id', data: {'name': name});
      return MenuCategory.fromJson(response.data);
    } on DioException catch (e) {
      final msg = e.response?.data;
      throw msg is Map && msg['message'] is String
          ? msg['message']
          : 'Error al actualizar categoría';
    }
  }

  Future<void> deleteCategory(int id) async {
    try {
      await _dio.delete('/categories/$id');
    } on DioException catch (e) {
      final msg = e.response?.data;
      throw msg is Map && msg['message'] is String
          ? msg['message']
          : 'Error al eliminar categoría';
    }
  }

  // ---------------------------------------------------------------------------
  // RECEPCIÓN DE STOCK
  // ---------------------------------------------------------------------------

  Future<ScannedPurchaseOrderItem> getPurchaseOrderDetailsByBarcode(
      String barcode,
      ) async {
    try {
      final response = await _dio.get(
        '/inventory/reception/scan',
        queryParameters: {'barcode': barcode},
      );
      return ScannedPurchaseOrderItem.fromJson(response.data);
    } on DioException catch (e) {
      final msg = e.response?.data;
      throw msg is Map && msg['message'] is String
          ? msg['message']
          : 'Código de barras no encontrado o inválido.';
    }
  }

  Future<void> confirmStockReception(
      int productId,
      int quantity,
      double unitCost,
      ) async {
    try {
      await _dio.post(
        '/inventory/reception/confirm',
        data: {
          'productId': productId,
          'quantity': quantity,
          'unitCost': unitCost,
        },
      );
    } on DioException catch (e) {
      final msg = e.response?.data;
      throw msg is Map && msg['message'] is String
          ? msg['message']
          : 'Error al confirmar la recepción.';
    }
  }

  Future<List<ReceptionHistoryItem>> getRecentReceptions() async {
    return Future.value(<ReceptionHistoryItem>[]);
  }

  // ---------------------------------------------------------------------------
  // ÓRDENES / TRANSACCIONES POS
  // ---------------------------------------------------------------------------

  Future<Map<String, dynamic>> getOrderDetails(int tableId) async {
    try {
      final response = await _dio.get('/orders/table/$tableId/active');
      return Map<String, dynamic>.from(response.data as Map);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NoActiveOrderException();
      }
      final msg = e.response?.data;
      throw msg is Map && msg['message'] is String
          ? msg['message']
          : 'Error al cargar la orden';
    }
  }

  Future<PosTransaction?> getActiveTransactionForTable(int tableId) async {
    try {
      final response = await _dio.get('/orders/table/$tableId/active');
      if (response.statusCode == 200 && response.data != null) {
        return PosTransactionMapper.fromJson(
          response.data as Map<String, dynamic>,
        );
      }
      return null;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return null;
      }
      rethrow;
    }
  }

  Future<PosTransaction> getTransactionByOrderId(int orderId) async {
    final response = await _dio.get('/orders/$orderId');
    return PosTransactionMapper.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  Future<PosTransaction> payTransaction({
    required int orderId,
    required String method,
  }) async {
    try {
      final response = await _dio.patch(
        '/orders/$orderId/pay',
        queryParameters: {'method': method.toUpperCase()},
      );
      return PosTransactionMapper.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      final msg = e.response?.data;
      throw msg is Map && msg['message'] is String
          ? msg['message']
          : 'Error al procesar pago total';
    }
  }

  Future<void> addProductToOrder(int tableId, OrderItemRequest item) async {
    try {
      await _dio.post(
        '/orders/$tableId/items',
        data: item.toJson(),
      );
    } on DioException catch (e) {
      final msg = e.response?.data;
      throw msg is Map && msg['message'] is String
          ? msg['message']
          : 'Error al añadir producto';
    }
  }

  Future<void> removeItemFromOrder(int tableId, int itemId) async {
    try {
      await _dio.delete('/orders/$tableId/items/$itemId');
    } on DioException catch (e) {
      final msg = e.response?.data;
      throw msg is Map && msg['message'] is String
          ? msg['message']
          : 'Error al eliminar ítem';
    }
  }

  Future<void> payAndCloseOrder(int orderId, String method) async {
    try {
      await _dio.patch(
        '/orders/$orderId/pay',
        queryParameters: {'method': method.toUpperCase()},
      );
    } on DioException catch (e) {
      final msg = e.response?.data;
      throw msg is Map && msg['message'] is String
          ? msg['message']
          : 'Error al procesar pago total';
    }
  }

  Future<void> payPartialOrder(int orderId, List<int> itemIds) async {
    try {
      await _dio.patch(
        '/orders/$orderId/partial-pay',
        data: itemIds,
      );
    } on DioException catch (e) {
      final msg = e.response?.data;
      throw msg is Map && msg['message'] is String
          ? msg['message']
          : 'Error al procesar pago parcial';
    }
  }

  Future<String> getPreTicket(int orderId) async {
    try {
      final response = await _dio.get('/orders/$orderId/ticket');
      return response.data.toString();
    } catch (_) {
      throw 'Error al generar el ticket';
    }
  }

  // ---------------------------------------------------------------------------
  // MESAS
  // ---------------------------------------------------------------------------

  Future<List<RestaurantTable>> getTables() async {
    try {
      final response = await _dio.get('/tables');
      final list = response.data as List<dynamic>;
      return list.map((item) => RestaurantTable.fromJson(item)).toList();
    } catch (_) {
      throw 'Error al cargar las mesas';
    }
  }

  Future<void> createTable(
      int number, {
        String? name,
        int? capacity,
        int? displayOrder,
      }) async {
    try {
      final data = <String, dynamic>{
        'number': number,
        'capacity': capacity ?? 4,
        'status': 'LIBRE',
      };

      if (name != null && name.trim().isNotEmpty) {
        data['name'] = name.trim();
      }
      if (displayOrder != null) {
        data['displayOrder'] = displayOrder;
      }

      await _dio.post('/tables', data: data);
    } on DioException catch (e) {
      final msg = e.response?.data;
      throw msg is Map && msg['message'] is String
          ? msg['message']
          : 'Error al crear la mesa';
    }
  }

  Future<void> deleteTable(int id) async {
    try {
      await _dio.delete('/tables/$id');
    } on DioException catch (e) {
      final msg = e.response?.data;
      throw msg is Map && msg['message'] is String
          ? msg['message']
          : 'Error al eliminar la mesa';
    }
  }

  // ---------------------------------------------------------------------------
  // PROVEEDORES
  // ---------------------------------------------------------------------------

  Future<List<Supplier>> getSuppliers() async {
    try {
      final response = await _dio.get('/suppliers');
      final list = response.data as List<dynamic>;
      return list.map((item) => Supplier.fromJson(item)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<Supplier> updateSupplier(int id, Map<String, dynamic> data) async {
    try {
      final response = await _dio.put('/suppliers/$id', data: data);
      return Supplier.fromJson(response.data);
    } on DioException catch (e) {
      final msg = e.response?.data;
      throw msg is Map && msg['message'] is String
          ? msg['message']
          : 'Error al actualizar proveedor';
    }
  }

  Future<void> deleteSupplier(int id) async {
    try {
      await _dio.delete('/suppliers/$id');
    } on DioException catch (e) {
      final msg = e.response?.data;
      throw msg is Map && msg['message'] is String
          ? msg['message']
          : 'Error al eliminar proveedor';
    }
  }

  Future<Supplier> createSupplier(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('/suppliers', data: data);
      return Supplier.fromJson(response.data);
    } on DioException catch (e) {
      final msg = e.response?.data;
      throw msg is Map && msg['message'] is String
          ? msg['message']
          : 'Error al crear proveedor';
    }
  }

  // ---------------------------------------------------------------------------
  // ÓRDENES DE COMPRA
  // ---------------------------------------------------------------------------

  Future<void> reorderProduct(int productId, int quantity) async {
    try {
      await _dio.post(
        '/inventory/reorder/$productId',
        data: {'quantity': quantity},
      );
    } on DioException catch (e) {
      final msg = e.response?.data;
      throw msg is Map && msg['message'] is String
          ? msg['message']
          : 'Error al generar la orden de compra';
    }
  }

  // ---------------------------------------------------------------------------
  // SUPER ADMIN
  // ---------------------------------------------------------------------------

  Future<SaaSDashboardMetrics> getSaaSDashboardMetrics() async {
    try {
      final response = await _dio.get('/super-admin/dashboard/metrics');
      return SaaSDashboardMetrics.fromJson(response.data);
    } catch (_) {
      return SaaSDashboardMetrics(
        totalCompanies: 0,
        monthlyRecurringRevenue: 0,
        companiesWithOverduePayments: 0,
      );
    }
  }

  Future<List<TenantCompany>> getTenantCompanies() async {
    try {
      final response = await _dio.get('/super-admin/tenants');
      final list = response.data as List<dynamic>;
      return list.map((item) => TenantCompany.fromJson(item)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> setTenantStatus(int companyId, bool isActive) async {
    try {
      await _dio.patch(
        '/super-admin/tenants/$companyId/status',
        data: {'active': isActive},
      );
    } on DioException catch (e) {
      final msg = e.response?.data;
      throw msg is Map && msg['message'] is String
          ? msg['message']
          : 'Error al cambiar el estado de la empresa.';
    }
  }

  Future<Map<String, dynamic>> impersonateTenant(int companyId) async {
    try {
      final response =
      await _dio.post('/super-admin/tenants/$companyId/impersonate');
      return Map<String, dynamic>.from(response.data as Map);
    } on DioException catch (e) {
      final msg = e.response?.data;
      throw msg is Map && msg['message'] is String
          ? msg['message']
          : 'Error al iniciar sesión como la empresa.';
    }
  }

  // ---------------------------------------------------------------------------
  // RECEPCIÓN GENERAL DE STOCK
  // ---------------------------------------------------------------------------

  Future<void> registerStockEntry({
    required int productId,
    required int quantity,
    required double unitCost,
    int? supplierId,
    String? observations,
  }) async {
    try {
      final payload = <String, dynamic>{
        'productId': productId,
        'quantity': quantity,
        'unitCost': unitCost,
      };

      if (supplierId != null) {
        payload['supplierId'] = supplierId;
      }
      if (observations != null && observations.trim().isNotEmpty) {
        payload['observations'] = observations.trim();
      }

      final response = await _dio.post(
        '/inventory/stock-entry',
        data: payload,
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception('Error al registrar ingreso de mercancía');
      }
    } on DioException catch (e) {
      final msg = e.response?.data;
      throw msg is Map && msg['message'] is String
          ? msg['message']
          : 'Error al registrar ingreso de mercancía';
    }
  }

  Future<void> deleteProduct(int id) async {
    try {
      await _dio.delete('/products/$id');
    } on DioException catch (e) {
      final msg = e.response?.data;
      throw msg is Map && msg['message'] is String
          ? msg['message']
          : 'Error al eliminar el producto';
    }
  }

  // ---------------------------------------------------------------------------
  // TURNOS (SHIFT MANAGEMENT)
  // ---------------------------------------------------------------------------

  Future<Shift?> getCurrentShift() async {
    try {
      final response = await _dio.get('/v1/shifts/current');
      if (response.statusCode == 204 || response.data == null) {
        return null;
      }
      return Shift.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.response?.statusCode == 204) {
        return null;
      }
      final msg = e.response?.data;
      throw msg is Map && msg['message'] is String
          ? msg['message']
          : 'Error al obtener turno actual';
    }
  }

  Future<Shift> openShift({
    required double initialCash,
  }) async {
    try {
      final response = await _dio.post(
        '/v1/shifts/open',
        data: {'initialCash': initialCash},
      );
      return Shift.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      final msg = e.response?.data;
      throw msg is Map && msg['message'] is String
          ? msg['message']
          : 'Error al abrir turno';
    }
  }

  Future<Map<String, double>> getShiftSummary(int shiftId) async {
    try {
      final response = await _dio.get('/v1/shifts/$shiftId/summary');
      final data = response.data as Map<String, dynamic>;
      final result = <String, double>{};
      data.forEach((k, v) {
        result[k] =
        v is num ? v.toDouble() : double.tryParse(v.toString()) ?? 0.0;
      });
      return result;
    } on DioException catch (e) {
      final msg = e.response?.data;
      throw msg is Map && msg['message'] is String
          ? msg['message']
          : 'Error al cargar resumen de turno';
    }
  }

  Future<List<ShiftTotal>> getShiftTotals(int shiftId) async {
    try {
      final response = await _dio.get('/v1/shifts/$shiftId/totals');
      final list = response.data as List<dynamic>;
      return list
          .map((e) => ShiftTotal.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      final msg = e.response?.data;
      throw msg is Map && msg['message'] is String
          ? msg['message']
          : 'Error al cargar totales del turno';
    }
  }

  Future<Shift> closeShift({
    required int shiftId,
    required Map<String, double> reportedTotals,
    String? notes,
  }) async {
    try {
      final response = await _dio.patch(
        '/v1/shifts/$shiftId/close',
        data: {
          'reportedTotals': reportedTotals,
          if (notes != null && notes.trim().isNotEmpty)
            'notes': notes.trim(),
        },
      );
      return Shift.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      final msg = e.response?.data;
      throw msg is Map && msg['message'] is String
          ? msg['message']
          : 'Error al cerrar turno';
    }
  }
}
