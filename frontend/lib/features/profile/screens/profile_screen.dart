import 'package:flutter/material.dart';
import '../../../core/theme/colors.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/models/user_model.dart';
import '../../../core/models/notification_model.dart';
import '../../../shared/widgets/success_dialog.dart';
import 'notifications_screen.dart';

class ProfileScreen extends StatefulWidget {
  final bool isDarkTheme;
  final VoidCallback toggleTheme;

  const ProfileScreen({super.key, required this.isDarkTheme, required this.toggleTheme});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _authService = AuthService();
  final _notificationService = NotificationService();

  bool _isLoading = true;
  UserModel? _userProfile;
  List<NotificationModel> _notifications = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final profile = await _authService.getCurrentUserProfile();
      final notifs = await _notificationService.getAll();
      setState(() {
        _userProfile = profile;
        _notifications = notifs;
        _isLoading = false;
      });
    } catch (_) {
      setState(() => _isLoading = false);
    }
  }

  void _logout() async {
    await AppDialog.show(
      context: context,
      type: DialogType.warning,
      title: 'Déconnexion',
      message: 'Êtes-vous sûr de vouloir vous déconnecter de votre compte ?',
      confirmText: 'Se déconnecter',
      cancelText: 'Annuler',
      onConfirm: () async => await _authService.signOut(),
    );
  }


  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final email = _authService.currentUser?.email ?? 'email@cashcontrol.com';
    final fullName = _userProfile != null ? "${_userProfile!.prenom} ${_userProfile!.nom}" : "Utilisateur";
    final isAdmin = _userProfile?.role == 'admin';
    final unreadCount = _notifications.where((n) => !n.isRead).length;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 90),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Mon Profil", style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 30),

              // Carte profil
              _isLoading
                  ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                  : Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkCard : Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder.withOpacity(0.5)),
                      ),
                      child: Row(children: [
                        Container(
                          width: 60, height: 60,
                          decoration: BoxDecoration(gradient: AppColors.primaryGradient, shape: BoxShape.circle, boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))]),
                          child: Center(child: Text(fullName.isNotEmpty ? fullName[0].toUpperCase() : 'U', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold))),
                        ),
                        const SizedBox(width: 20),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(fullName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18), overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 4),
                          Text(email, style: const TextStyle(color: AppColors.textSecondaryDark, fontSize: 13), overflow: TextOverflow.ellipsis),
                          if (isAdmin) ...[
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.2), borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.primary.withOpacity(0.5))),
                              child: const Text("Administrateur", style: TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ])),
                      ]),
                    ),
              const SizedBox(height: 30),
              Text("Paramètres", style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),

              Expanded(
                child: ListView(children: [
                  // Notifications
                  _settingsTile(
                    icon: Icons.notifications_none_rounded,
                    title: "Notifications${unreadCount > 0 ? ' ($unreadCount non lues)' : ''}",
                    trailing: unreadCount > 0
                        ? Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '$unreadCount',
                              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          )
                        : null,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const NotificationsScreen()),
                    ).then((_) => _loadData()),
                  ),

                  // Mode sombre
                  _settingsTile(
                    icon: widget.isDarkTheme ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                    title: "Mode Sombre",
                    trailing: Switch.adaptive(value: widget.isDarkTheme, onChanged: (_) => widget.toggleTheme(), activeColor: AppColors.primary),
                  ),

                  _settingsTile(icon: Icons.lock_outline_rounded, title: "Changer le mot de passe", onTap: () => _showChangePasswordDialog()),

                  if (isAdmin) ...[
                    const SizedBox(height: 20),
                    const Text("Administration", style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 10),
                    _settingsTile(icon: Icons.supervisor_account_rounded, title: "Gestion des utilisateurs"),
                    _settingsTile(icon: Icons.bar_chart_rounded, title: "Statistiques Globales"),
                  ],

                  const SizedBox(height: 20),
                  _settingsTile(icon: Icons.logout_rounded, title: "Se déconnecter", color: AppColors.expense, onTap: _logout),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showChangePasswordDialog() {
    final newPassController = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Nouveau mot de passe', style: TextStyle(fontWeight: FontWeight.bold)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: TextField(
          controller: newPassController,
          obscureText: true,
          decoration: InputDecoration(
            hintText: 'Saisir le nouveau mot de passe',
            prefixIcon: const Icon(Icons.lock_outline_rounded, color: AppColors.primary),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () async {
              if (newPassController.text.length >= 6) {
                await _authService.updatePassword(newPassController.text);
                if (mounted) Navigator.pop(context);
                if (mounted) AppDialog.showSnack(context, 'Mot de passe mis à jour avec succès !', type: DialogType.success);
              } else {
                AppDialog.showSnack(context, 'Le mot de passe doit contenir au moins 6 caractères.', type: DialogType.warning);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Confirmer', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _settingsTile({required IconData icon, required String title, Widget? trailing, Color? color, VoidCallback? onTap}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: isDark ? AppColors.darkCard : Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder.withOpacity(0.5))),
      child: ListTile(
        leading: Icon(icon, color: color ?? AppColors.primary),
        title: Text(title, style: TextStyle(color: color ?? (isDark ? Colors.white : Colors.black), fontWeight: FontWeight.w500)),
        trailing: trailing ?? const Icon(Icons.arrow_forward_ios_rounded, size: 16),
        onTap: onTap,
      ),
    );
  }
}
