import 'package:flutter/material.dart';
import 'package:quizz/models/phase.dart';
import 'package:quizz/models/theme.dart';
import 'package:quizz/services/api_service.dart';

class ThemesAdminScreen extends StatefulWidget {
  const ThemesAdminScreen({Key? key}) : super(key: key);

  @override
  State<ThemesAdminScreen> createState() => _ThemesAdminScreenState();
}

class _ThemesAdminScreenState extends State<ThemesAdminScreen> {
  final _apiService = ApiService();
  List<Phase> _phases = [];
  List<THeme> _themes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final phases = await _apiService.getPhases();
      final themes = await _apiService.getThemesByPhase(
        0,
      ); // Charger tous les thèmes
      setState(() {
        _phases = phases;
        _themes = themes;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackBar('Erreur lors du chargement: $e');
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
  }

  Future<void> _showAddThemeDialog() async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    Phase? selectedPhase;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Ajouter un Thème'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<Phase>(
                    decoration: const InputDecoration(
                      labelText: 'Phase',
                      border: OutlineInputBorder(),
                    ),
                    value: selectedPhase,
                    items: _phases
                        .map(
                          (phase) => DropdownMenuItem(
                            value: phase,
                            child: Text(phase.name),
                          ),
                        )
                        .toList(),
                    onChanged: (phase) => setState(() => selectedPhase = phase),
                    validator: (value) {
                      if (value == null) {
                        return 'Veuillez sélectionner une phase';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nom du thème',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Veuillez saisir un nom';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Description (optionnelle)',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                  final result = await _apiService.createTheme({
                    'phase_id': selectedPhase!.id,
                    'name': nameController.text.trim(),
                    'description': descriptionController.text.trim(),
                  });

                  Navigator.pop(context);

                  if (result['success']) {
                    _showSuccessSnackBar('Thème créé avec succès');
                    _loadData();
                  } else {
                    _showErrorSnackBar(result['error']);
                  }
                }
              },
              child: const Text('Créer'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteTheme(THeme theme) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le thème'),
        content: Text('Êtes-vous sûr de vouloir supprimer "${theme.name}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success = await _apiService.deleteTheme(theme.id);
      if (success) {
        _showSuccessSnackBar('Thème supprimé');
        _loadData();
      } else {
        _showErrorSnackBar('Erreur lors de la suppression');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des Thèmes'),
        backgroundColor: Colors.green[600],
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _phases.isEmpty ? null : _showAddThemeDialog,
        backgroundColor: Colors.green[600],
        child: const Icon(Icons.add),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _themes.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.topic, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text('Aucun thème créé'),
                  if (_phases.isEmpty) ...[
                    const SizedBox(height: 8),
                    const Text(
                      'Créez d\'abord des phases',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _themes.length,
              itemBuilder: (context, index) {
                final theme = _themes[index];
                final phase = _phases.firstWhere(
                  (p) => p.id == theme.phaseId,
                  orElse: () => Phase(
                    id: 0,
                    name: 'Phase inconnue',
                    description: '',
                    pointsPerQuestion: 0,
                    order: 0,
                  ),
                );

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.green[100],
                      child: const Icon(Icons.topic),
                    ),
                    title: Text(theme.name),
                    subtitle: Text(
                      'Phase: ${phase.name}\n${theme.description ?? "Aucune description"}',
                    ),
                    isThreeLine: true,
                    trailing: PopupMenuButton(
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Icons.delete, color: Colors.red),
                              SizedBox(width: 8),
                              Text('Supprimer'),
                            ],
                          ),
                        ),
                      ],
                      onSelected: (value) {
                        if (value == 'delete') {
                          _deleteTheme(theme);
                        }
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }
}
