import 'package:flutter/material.dart';
import 'package:quizz/models/phase.dart';
import 'package:quizz/services/api_service.dart';

class PhasesAdminScreen extends StatefulWidget {
  const PhasesAdminScreen({Key? key}) : super(key: key);

  @override
  State<PhasesAdminScreen> createState() => _PhasesAdminScreenState();
}

class _PhasesAdminScreenState extends State<PhasesAdminScreen> {
  final _apiService = ApiService();
  List<Phase> _phases = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPhases();
  }

  Future<void> _loadPhases() async {
    setState(() => _isLoading = true);
    try {
      final phases = await _apiService.getPhases();
      setState(() {
        _phases = phases;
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

  Future<void> _showAddPhaseDialog() async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    final pointsController = TextEditingController();
    final orderController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajouter une Phase'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nom de la phase',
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
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Veuillez saisir une description';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: pointsController,
                  decoration: const InputDecoration(
                    labelText: 'Points par question',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Veuillez saisir le nombre de points';
                    }
                    final points = int.tryParse(value);
                    if (points == null || points <= 0) {
                      return 'Veuillez saisir un nombre valide';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: orderController,
                  decoration: const InputDecoration(
                    labelText: 'Ordre (optionnel)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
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
                final result = await _apiService.createPhase({
                  'name': nameController.text.trim(),
                  'description': descriptionController.text.trim(),
                  'points_per_question': int.parse(pointsController.text),
                  'order': orderController.text.isEmpty
                      ? 0
                      : int.parse(orderController.text),
                });

                Navigator.pop(context);

                if (result['success']) {
                  _showSuccessSnackBar('Phase créée avec succès');
                  _loadPhases();
                } else {
                  _showErrorSnackBar(result['error']);
                }
              }
            },
            child: const Text('Créer'),
          ),
        ],
      ),
    );
  }

  Future<void> _deletePhase(Phase phase) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer la phase'),
        content: Text('Êtes-vous sûr de vouloir supprimer "${phase.name}" ?'),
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
      final success = await _apiService.deletePhase(phase.id);
      if (success) {
        _showSuccessSnackBar('Phase supprimée');
        _loadPhases();
      } else {
        _showErrorSnackBar('Erreur lors de la suppression');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des Phases'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddPhaseDialog,
        backgroundColor: Colors.blue[600],
        child: const Icon(Icons.add),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _phases.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.layers, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('Aucune phase créée'),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _phases.length,
              itemBuilder: (context, index) {
                final phase = _phases[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.blue[100],
                      child: Text('${phase.order}'),
                    ),
                    title: Text(phase.name),
                    subtitle: Text(
                      '${phase.description}\n${phase.pointsPerQuestion} points par question',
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
                          _deletePhase(phase);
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
