import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/user_management_provider.dart';
import '../../services/auth_service.dart';
import '../../models/user.dart';
import '../../main.dart'; // para kError si lo usas
import 'user_form_screen.dart';

class UserListScreen extends StatefulWidget {
  const UserListScreen({super.key});

  @override
  State<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  bool _isToggling = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<UserManagementProvider>(context, listen: false).fetchUsers();
    });
  }

  void _showSnack(String msg, {bool error = false}) {
    final theme = Theme.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: error ? kError : theme.colorScheme.primary,
      ),
    );
  }

  Future<void> _onToggleActive(
      User user, bool newValue, UserManagementProvider provider) async {
    setState(() => _isToggling = true);
    try {
      await provider.toggleUserActive(user, newValue);
      _showSnack(
        newValue
            ? 'Usuario ${user.username} activado'
            : 'Usuario ${user.username} desactivado',
      );
    } catch (e) {
      _showSnack(e.toString(), error: true);
    } finally {
      if (mounted) {
        setState(() => _isToggling = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context, listen: false);
    final isAdmin = auth.currentUser?.isAdmin ?? false;

    if (!isAdmin) {
      return const Scaffold(
        body: Center(
          child: Text('No tienes permisos para gestionar usuarios.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Usuarios'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.of(context)
                  .push(
                MaterialPageRoute(builder: (_) => const UserFormScreen()),
              )
                  .then((_) {
                Provider.of<UserManagementProvider>(context, listen: false)
                    .fetchUsers();
              });
            },
          ),
        ],
      ),
      body: Consumer<UserManagementProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.error != null) {
            return Center(child: Text('Error: ${provider.error}'));
          }
          if (provider.users.isEmpty) {
            return const Center(child: Text('No se encontraron usuarios.'));
          }
          return Stack(
            children: [
              ListView.builder(
                itemCount: provider.users.length,
                itemBuilder: (context, index) {
                  final user = provider.users[index];
                  return ListTile(
                    leading: CircleAvatar(
                      child: Text(
                        user.username.isNotEmpty
                            ? user.username[0].toUpperCase()
                            : '?',
                      ),
                    ),
                    title: Text(user.username),
                    subtitle: Text('${user.email} · ${user.role.name}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              user.active ? 'ACTIVO' : 'INACTIVO',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color:
                                user.active ? Colors.green : kError,
                              ),
                            ),
                            Switch(
                              value: user.active,
                              onChanged: _isToggling
                                  ? null
                                  : (value) =>
                                  _onToggleActive(user, value, provider),
                            ),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () {
                            Navigator.of(context)
                                .push(
                              MaterialPageRoute(
                                builder: (_) => UserFormScreen(user: user),
                              ),
                            )
                                .then((_) {
                              Provider.of<UserManagementProvider>(context,
                                  listen: false)
                                  .fetchUsers();
                            });
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
              if (_isToggling)
                Container(
                  color: Colors.black.withOpacity(0.06),
                  child: const Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
