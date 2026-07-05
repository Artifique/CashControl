import 'package:flutter/material.dart';
import '../../../core/theme/colors.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/models/user_model.dart';
import '../../../core/models/notification_model.dart';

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
  bool _showNotifications = false;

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
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Déconnexion"),
        content: const Text("Êtes-vous sûr de vouloir vous déconnecter ?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Annuler")),
          TextButton(onPressed: () => Navigator.pop(context, true), style: TextButton.styleFrom(foregroundColor: AppColors.expense), child: const Text("Se déconnecter")),
        ],
      ),
    );
    if (confirmed == true) await _authService.signOut();
  }

  void _markAllRead() async {
    await _notificationService.markAllAsRead();
    _loadData();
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
                        ? TextButton(onPressed: _markAllRead, child: const Text("Tout lire", style: TextStyle(color: AppColors.primary, fontSize: 12)))
                        : null,
                    onTap: () => setState(() => _showNotifications = !_showNotifications),
                  ),

                  // Liste des notifications
                  if (_showNotifications && _notifications.isNotEmpty) ...[
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkCard : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder.withOpacity(0.5)),
                      ),
                      child: Column(children: _notifications.take(5).map((n) => ListTile(
                        leading: Icon(n.isRead ? Icons.notifications_none_rounded : Icons.notifications_active_rounded, color: n.isRead ? AppColors.textSecondaryDark : AppColors.primary),
                        title: Text(n.message, style: TextStyle(fontSize: 13, fontWeight: n.isRead ? FontWeight.normal : FontWeight.bold)),
                        subtitle: Text(_formatDate(n.date), style: const TextStyle(fontSize: 11)),
                        onTap: () async { await _notificationService.markAsRead(n.id); _loadData(); },
                      )).toList()),
                    ),
                  ],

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
        title: const Text("Nouveau mot de passe"),
        content: TextField(
          controller: newPassController,
          obscureText: true,
          decoration: const InputDecoration(hintText: "Saisir le nouveau mot de passe"),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Annuler")),
          TextButton(
            onPressed: () async {
              if (newPassController.text.length >= 6) {
                await _authService.updatePassword(newPassController.text);
                if (mounted) Navigator.pop(context);
                if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Mot de passe mis à jour !"), backgroundColor: AppColors.income));
              }
            },
            child: const Text("Confirmer"),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inDays == 0) return "Aujourd'hui";
    if (diff.inDays == 1) return "Hier";
    return "${diff.inDays} jours";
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
