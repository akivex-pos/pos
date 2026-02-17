import 'package:dio/dio.dart';

/// Interceptor para agregar tenant ID en multi-tenant
class TenantInterceptor extends Interceptor {
  final int? tenantId;

  TenantInterceptor({this.tenantId});

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) {
    if (tenantId != null) {
      options.headers['X-Tenant-ID'] = tenantId.toString();
    }

    handler.next(options);
  }
}
