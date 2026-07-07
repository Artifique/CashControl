import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/colors.dart';
import '../../../core/models/user_model.dart';
import '../../../core/services/admin_service.dart';
import '../../../shared/widgets/success_dialog.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final _service = AdminService();
  List<UserModel> _users = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    try {
      final users = await _service.getAllUsers();
      if (mounted) setState(() { _users = users; _isLoading = false; });
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        AppDialog.showSnack(context, e.toString(), type: DialogType.error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dateFmt = DateFormat('dd/MM/yyyy', 'fr_FR');

    return Scaffold(
      appBar: AppBar(title: const Text('Gestion utilisateurs', style: TextStyle(fontWeight: FontWeight.bold))),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _users.length,
                itemBuilder: (_, i) {
                  final u = _users[i];
                  return Card(
                    color: isDark ? AppColors.darkCard : Colors.white,
                    child: ListTile(
                      title: Text('${u.prenom} ${u.nom}'),
                      subtitle: Text('${u.email}\nInscrit le ${dateFmt.format(u.dateCreation)}'),
                      isThreeLine: true,
                      trailing: PopupMenuButton<String>(
                        onSelected: (action) async {
                          try {
                            if (action == 'toggle') {
                              await _service.setUserActive(u.id, !u.actif);
                            } else if (action == 'delete') {
                              final ok = await showDialog<bool>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text('Supprimer ?'),
                                  content: Text('Supprimer définitivement ${u.email} ?'),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
                                    TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Supprimer', style: TextStyle(color: AppColors.expense))),
                                  ],
                                ),
                              );
                              if (ok == true) await _service.deleteUser(u.id);
                            }
                            await _load();
                          } catch (e) {
                            if (mounted) AppDialog.showSnack(context, e.toString(), type: DialogType.error);
                          }
                        },
                        itemBuilder: (_) => [
                          PopupMenuItem(value: 'toggle', child: Text(u.actif ? 'Désactiver' : 'Activer')),
                          const PopupMenuItem(value: 'delete', child: Text('Supprimer', style: TextStyle(color: AppColors.expense))),
                        ],
                      ),
                      leading: CircleAvatar(
                        backgroundColor: u.actif ? AppColors.income.withOpacity(0.2) : AppColors.expense.withOpacity(0.2),
                        child: Icon(u.actif ? Icons.check : Icons.block, color: u.actif ? AppColors.income : AppColors.expense, size: 20),
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
