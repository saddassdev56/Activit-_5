import 'package:flutter/material.dart';
import 'database/database_manager.dart';
import 'modele/redacteur.dart';

class RedacteurInterface extends StatefulWidget {
  const RedacteurInterface({super.key});

  @override
  State<RedacteurInterface> createState() => _RedacteurInterfaceState();
}

class _RedacteurInterfaceState extends State<RedacteurInterface> {
  final _nomController = TextEditingController();
  final _prenomController = TextEditingController();
  final _emailController = TextEditingController();

  List<Redacteur> redacteurs = [];

  @override
  void initState() {
    super.initState();
    chargerRedacteurs();
  }

  void chargerRedacteurs() async {
    redacteurs = await DatabaseManager.instance.getAllRedacteurs();
    setState(() {});
  }

  void ajouterRedacteur() async {
    final redacteur = Redacteur(
      nom: _nomController.text,
      prenom: _prenomController.text,
      email: _emailController.text,
    );

    await DatabaseManager.instance.insertRedacteur(redacteur);
    _nomController.clear();
    _prenomController.clear();
    _emailController.clear();
    chargerRedacteurs();
  }

  void supprimerRedacteur(int id) async {
    await DatabaseManager.instance.deleteRedacteur(id);
    chargerRedacteurs();
  }

  void modifierRedacteur(Redacteur r) {
    final nomCtrl = TextEditingController(text: r.nom);
    final prenomCtrl = TextEditingController(text: r.prenom);
    final emailCtrl = TextEditingController(text: r.email);

    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: const Text('Modifier Rédacteur'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nomCtrl,
                  decoration: const InputDecoration(labelText: 'Nom'),
                ),
                TextField(
                  controller: prenomCtrl,
                  decoration: const InputDecoration(labelText: 'Prénom'),
                ),
                TextField(
                  controller: emailCtrl,
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () async {
                  await DatabaseManager.instance.updateRedacteur(
                    Redacteur(
                      id: r.id,
                      nom: nomCtrl.text,
                      prenom: prenomCtrl.text,
                      email: emailCtrl.text,
                    ),
                  );
                  Navigator.pop(context);
                  chargerRedacteurs();
                },
                child: const Text('Modifier'),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gestion des Rédacteurs')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              controller: _nomController,
              decoration: const InputDecoration(labelText: 'Nom'),
            ),
            TextField(
              controller: _prenomController,
              decoration: const InputDecoration(labelText: 'Prénom'),
            ),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            ElevatedButton.icon(
              onPressed: ajouterRedacteur,
              icon: const Icon(Icons.add),
              label: const Text('Ajouter un rédacteur'),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: redacteurs.length,
                itemBuilder: (context, index) {
                  final r = redacteurs[index];
                  return ListTile(
                    title: Text('${r.nom} ${r.prenom}'),
                    subtitle: Text(r.email),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () => modifierRedacteur(r),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () => supprimerRedacteur(r.id!),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
