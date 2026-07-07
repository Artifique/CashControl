import 'package:flutter/material.dart';
import '../../../core/theme/colors.dart';
import '../../../core/models/category_model.dart';
import '../../../core/services/category_service.dart';
import '../../../shared/widgets/success_dialog.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> with SingleTickerProviderStateMixin {
  final _service = CategoryService();
  late TabController _tabController;
  List<CategoryModel> _categories = [];
  bool _isLoading = true;

  static const _colors = ['#EF4444', '#3B82F6', '#F59E0B', '#8B5CF6', '#EC4899', '#10B981', '#06B6D4', '#F43F5E'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    try {
      final cats = await _service.getAllForUser();
      if (mounted) setState(() { _categories = cats; _isLoading = false; });
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        AppDialog.showSnack(context, e.toString(), type: DialogType.error);
      }
    }
  }

  List<CategoryModel> _filtered(String type) =>
      _categories.where((c) => c.type == type).toList();

  Future<void> _showForm({CategoryModel? category, required String type}) async {
    final nomCtrl = TextEditingController(text: category?.nom ?? '');
    var selectedColor = category?.couleur ?? _colors.first;
    final isEdit = category != null;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: Text(isEdit ? 'Modifier la catégorie' : 'Nouvelle catégorie'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nomCtrl, decoration: const InputDecoration(labelText: 'Nom')),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                children: _colors.map((hex) {
                  final color = Color(int.parse(hex.replaceFirst('#', '0xff')));
                  final selected = selectedColor == hex;
                  return GestureDetector(
                    onTap: () => setDialog(() => selectedColor = hex),
                    child: Container(
                      width: 32, height: 32,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: selected ? Border.all(color: Colors.white, width: 3) : null,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
            ElevatedButton(
              onPressed: () async {
                if (nomCtrl.text.trim().isEmpty) return;
                try {
                  if (isEdit) {
                    await _service.update(id: category.id, nom: nomCtrl.text.trim(), couleur: selectedColor);
                  } else {
                    await _service.create(
                      nom: nomCtrl.text.trim(),
                      type: type,
                      couleur: selectedColor,
                      icone: 'category',
                    );
                  }
                  if (ctx.mounted) Navigator.pop(ctx, true);
                } catch (e) {
                  if (ctx.mounted) AppDialog.showSnack(ctx, e.toString(), type: DialogType.error);
                }
              },
              child: Text(isEdit ? 'Modifier' : 'Créer'),
            ),
          ],
        ),
      ),
    );

    if (saved == true) await _load();
  }

  Future<void> _delete(CategoryModel cat) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer ?'),
        content: Text('Supprimer la catégorie « ${cat.nom} » ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Supprimer', style: TextStyle(color: AppColors.expense))),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await _service.delete(cat.id);
      await _load();
    } catch (e) {
      if (mounted) AppDialog.showSnack(context, e.toString(), type: DialogType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catégories', style: TextStyle(fontWeight: FontWeight.bold)),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [Tab(text: 'Dépenses'), Tab(text: 'Revenus')],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(type: _tabController.index == 0 ? 'expense' : 'income'),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : TabBarView(
              controller: _tabController,
              children: [
                _list('expense', isDark),
                _list('income', isDark),
              ],
            ),
    );
  }

  Widget _list(String type, bool isDark) {
    final items = _filtered(type);
    if (items.isEmpty) {
      return const Center(child: Text('Aucune catégorie'));
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        itemBuilder: (_, i) {
          final cat = items[i];
          return Card(
            color: isDark ? AppColors.darkCard : Colors.white,
            child: ListTile(
              leading: CircleAvatar(backgroundColor: cat.color.withOpacity(0.2), child: Icon(Icons.circle, color: cat.color, size: 16)),
              title: Text(cat.nom),
              subtitle: Text(cat.isSystem ? 'Système' : 'Personnelle', style: const TextStyle(fontSize: 11)),
              trailing: cat.isSystem
                  ? null
                  : PopupMenuButton<String>(
                      onSelected: (v) {
                        if (v == 'edit') _showForm(category: cat, type: cat.type);
                        if (v == 'delete') _delete(cat);
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'edit', child: Text('Modifier')),
                        PopupMenuItem(value: 'delete', child: Text('Supprimer')),
                      ],
                    ),
            ),
          );
        },
      ),
    );
  }
}
