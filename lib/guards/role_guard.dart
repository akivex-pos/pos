import 'package:flutter/material.dart';
import '../services/session_manager.dart';
import 'access_denied_screen.dart';

class RoleGuard extends StatefulWidget {
  /// El widget que se mostrará si el usuario tiene el rol permitido.
  final Widget child;
  
  /// La lista de roles que tienen permiso para ver el `child`.
  final List<String> allowedRoles;

  const RoleGuard({
    super.key,
    required this.child,
    required this.allowedRoles,
  });

  @override
  State<RoleGuard> createState() => _RoleGuardState();
}

class _RoleGuardState extends State<RoleGuard> {
  final SessionManager _sessionManager = SessionManager();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      // Obtenemos el rol del usuario de forma asíncrona
      future: _sessionManager.getRole(),
      builder: (context, snapshot) {
        // Mientras esperamos, mostramos un indicador de carga
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Si hay un error o no se encuentra el rol, denegamos el acceso
        if (snapshot.hasError || !snapshot.hasData) {
          return const AccessDeniedScreen();
        }

        final userRole = snapshot.data;

        // Comprobamos si el rol del usuario está en la lista de roles permitidos
        if (widget.allowedRoles.contains(userRole)) {
          // Si tiene permiso, mostramos el widget hijo
          return widget.child;
        } else {
          // Si no tiene permiso, mostramos la pantalla de acceso denegado
          return const AccessDeniedScreen();
        }
      },
    );
  }
}
