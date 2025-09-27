import 'package:flutter/material.dart';
import 'package:quizz/models/phase.dart';
import 'package:quizz/models/question.dart';
import 'package:quizz/models/theme.dart';
import 'package:quizz/services/api_service.dart';

class QuestionsAdminScreen extends StatefulWidget {
  const QuestionsAdminScreen({Key? key}) : super(key: key);

  @override
  State<QuestionsAdminScreen> createState() => _QuestionsAdminScreenState();
}

class _QuestionsAdminScreenState extends State<QuestionsAdminScreen> {
  final _apiService = ApiService();
  List<Phase> _phases = [];
  List<THeme> _themes = [];
  List<Question> _questions = [];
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
      final themes = await _apiService.getThemesByPhase(0);
      // Pour simplifier, on ne charge pas toutes les questions au début
      setState(() {
        _phases = phases;
        _themes = themes;
        _questions = [];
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

  Future<void> _showAddQuestionDialog() async {
    final formKey = GlobalKey<FormState>();
    final questionController = TextEditingController();
    final option1Controller = TextEditingController();
    final option2Controller = TextEditingController();
    final option3Controller = TextEditingController();
    final option4Controller = TextEditingController();
    THeme? selectedTheme;
    int correctAnswer = 0;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Ajouter une Question'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<THeme>(
                    decoration: const InputDecoration(
                      labelText: 'Thème',
                      border: OutlineInputBorder(),
                    ),
                    value: selectedTheme,
                    items: _themes
                        .map(
                          (theme) => DropdownMenuItem(
                            value: theme,
                            child: Text(theme.name),
                          ),
                        )
                        .toList(),
                    onChanged: (theme) => setState(() => selectedTheme = theme),
                    validator: (value) {
                      if (value == null) {
                        return 'Veuillez sélectionner un thème';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: questionController,
                    decoration: const InputDecoration(
                      labelText: 'Question',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Veuillez saisir une question';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Options de réponse
                  for (int i = 0; i < 4; i++) ...[
                    Row(
                      children: [
                        Radio<int>(
                          value: i,
                          groupValue: correctAnswer,
                          onChanged: (value) =>
                              setState(() => correctAnswer = value!),
                        ),
                        Expanded(
                          child: TextFormField(
                            controller: [
                              option1Controller,
                              option2Controller,
                              option3Controller,
                              option4Controller,
                            ][i],
                            decoration: InputDecoration(
                              labelText: 'Option ${i + 1}',
                              border: const OutlineInputBorder(),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Veuillez saisir cette option';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],

                  const Text(
                    'Sélectionnez la bonne réponse avec le bouton radio',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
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
                  final result = await _apiService.createQuestion({
                    'theme_id': selectedTheme!.id,
                    'question': questionController.text.trim(),
                    'options': [
                      option1Controller.text.trim(),
                      option2Controller.text.trim(),
                      option3Controller.text.trim(),
                      option4Controller.text.trim(),
                    ],
                    'correct_answer': correctAnswer,
                  });

                  Navigator.pop(context);

                  if (result['success']) {
                    _showSuccessSnackBar('Question créée avec succès');
                    // Optionnellement, recharger les questions du thème sélectionné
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des Questions'),
        backgroundColor: Colors.orange[600],
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _themes.isEmpty ? null : _showAddQuestionDialog,
        backgroundColor: Colors.orange[600],
        child: const Icon(Icons.add),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.quiz, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text(
                    'Gestion des Questions',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _themes.isEmpty
                        ? 'Créez d\'abord des thèmes'
                        : 'Utilisez le bouton + pour ajouter des questions',
                    style: const TextStyle(color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
    );
  }
}
