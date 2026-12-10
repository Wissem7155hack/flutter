import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// ---------------------------------------------------------------------------
// 1. CONFIG SUPABASE
// Ces deux valeurs viennent de : Dashboard Supabase > Project Settings > API
// ---------------------------------------------------------------------------
const String supabaseUrl = 'https://ebjjqyqzlgehlogwmwkh.supabase.co';
const String supabaseKey = 'sb_publishable_04iP40eSFE06DrFpmBiVAA_xfD9oYn5';
const String table = 'shopping_items';

// Client global : utilisable partout après Supabase.initialize()
final supabase = Supabase.instance.client;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseKey);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomePage(),
    );
  }
}

// ---------------------------------------------------------------------------
// 2. MODELE : miroir exact d'une ligne de la table shopping_items
// ---------------------------------------------------------------------------
class ShoppingItem {
  final int? id; // null tant que la ligne n'existe pas encore en base
  String name;
  String category;
  int quantity;
  bool isBought;

  ShoppingItem({
    this.id,
    required this.name,
    required this.category,
    required this.quantity,
    this.isBought = false,
  });

  // Ligne Supabase (Map) -> objet Dart
  factory ShoppingItem.fromMap(Map<String, dynamic> map) {
    return ShoppingItem(
      id: map['id'] as int,
      name: map['name'] as String,
      category: map['category'] as String,
      quantity: map['quantity'] as int,
      isBought: map['is_bought'] as bool,
    );
  }

  // Objet Dart -> ligne à insérer (sans id : PostgreSQL le génère)
  Map<String, dynamic> toInsert() {
    return {
      'name': name,
      'category': category,
      'quantity': quantity,
      'is_bought': isBought,
    };
  }
}

// ---------------------------------------------------------------------------
// 3. ECRAN 1 : liste des courses
// ---------------------------------------------------------------------------
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<String> categories = ["Tous", "Alimentaire", "Hygiène", "Autre"];
  String selectedCategory = "Tous";

  List<ShoppingItem> items = [];
  bool isLoading = true;
  String? erreur;

  @override
  void initState() {
    super.initState();
    chargerItems();
  }

  // LECTURE : select * from shopping_items order by id
  Future<void> chargerItems() async {
    setState(() {
      isLoading = true;
      erreur = null;
    });
    try {
      final data = await supabase.from(table).select().order('id');
      if (!mounted) return;
      setState(() {
        items = data.map(ShoppingItem.fromMap).toList();
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
        erreur = e.toString();
      });
    }
  }

  int boughtCount() => items.where((item) => item.isBought).length;

  List<ShoppingItem> filteredItems() {
    if (selectedCategory == "Tous") return items;
    return items.where((item) => item.category == selectedCategory).toList();
  }

  void message(String texte) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texte)));
  }

  // AJOUT : insert puis rechargement (pour récupérer l'id généré)
  Future<void> ajouterItem() async {
    final newItem = await Navigator.push<ShoppingItem>(
      context,
      MaterialPageRoute(builder: (context) => const AddItemPage()),
    );
    if (newItem == null || !mounted) return;

    try {
      await supabase.from(table).insert(newItem.toInsert());
      await chargerItems();
      if (!mounted) return;
      message("${newItem.name} ajouté à la liste");
    } catch (e) {
      if (!mounted) return;
      message("Erreur : ajout impossible");
    }
  }

  // COCHER / DECOCHER : update is_bought where id = ...
  Future<void> toggleBought(ShoppingItem item) async {
    final nouveau = !item.isBought;
    setState(() => item.isBought = nouveau); // l'UI réagit tout de suite

    try {
      await supabase
          .from(table)
          .update({'is_bought': nouveau})
          .eq('id', item.id!);
    } catch (e) {
      if (!mounted) return;
      setState(() => item.isBought = !nouveau); // on annule si erreur
      message("Erreur : mise à jour impossible");
    }
  }

  // SUPPRESSION : delete where id = ...
  Future<void> supprimerItem(ShoppingItem item) async {
    try {
      await supabase.from(table).delete().eq('id', item.id!);
      if (!mounted) return;
      setState(() => items.remove(item));
      message("${item.name} supprimé");
    } catch (e) {
      if (!mounted) return;
      message("Erreur : suppression impossible");
    }
  }

  // SUPPRESSION DES ARTICLES ACHETES : delete where is_bought = true
  Future<void> supprimerAchetes() async {
    try {
      await supabase.from(table).delete().eq('is_bought', true);
      await chargerItems();
      if (!mounted) return;
      message("Articles achetés supprimés");
    } catch (e) {
      if (!mounted) return;
      message("Erreur : suppression impossible");
    }
  }

  Future<void> ouvrirResume() async {
    final demanderSuppression = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => SummaryPage(
          totalItems: items.length,
          boughtItems: boughtCount(),
        ),
      ),
    );
    if (!mounted) return;
    if (demanderSuppression == true) {
      await supprimerAchetes();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Ma Liste de Courses"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: "Recharger",
            onPressed: chargerItems,
          ),
          IconButton(
            icon: const Icon(Icons.pie_chart),
            onPressed: ouvrirResume,
          ),
        ],
      ),
      body: buildBody(),
      floatingActionButton: FloatingActionButton(
        onPressed: ajouterItem,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget buildBody() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (erreur != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.cloud_off, size: 48, color: Colors.grey),
              const SizedBox(height: 12),
              const Text("Impossible de charger la liste depuis Supabase."),
              const SizedBox(height: 8),
              Text(
                erreur!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: chargerItems,
                child: const Text("Réessayer"),
              ),
            ],
          ),
        ),
      );
    }

    final shown = filteredItems();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Carte résumé
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Total : ${items.length} article(s)",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    "Achetés : ${boughtCount()}",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Filtres par catégorie
          Row(
            children: [
              for (var cat in categories)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: (cat == selectedCategory)
                        ? ElevatedButton(
                            onPressed: () =>
                                setState(() => selectedCategory = cat),
                            child: Text(
                              cat,
                              style: const TextStyle(fontSize: 11),
                            ),
                          )
                        : OutlinedButton(
                            onPressed: () =>
                                setState(() => selectedCategory = cat),
                            child: Text(
                              cat,
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text("${shown.length} article(s) — touchez pour cocher"),
          const SizedBox(height: 8),

          // Liste (tirer vers le bas pour recharger)
          Expanded(
            child: RefreshIndicator(
              onRefresh: chargerItems,
              child: shown.isEmpty
                  ? ListView(
                      children: const [
                        Padding(
                          padding: EdgeInsets.all(32),
                          child: Center(
                            child: Text("Aucun article dans cette catégorie."),
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      itemCount: shown.length,
                      itemBuilder: (context, index) {
                        final item = shown[index];
                        return Card(
                          child: ListTile(
                            leading: Icon(
                              item.isBought
                                  ? Icons.check_circle
                                  : Icons.radio_button_unchecked,
                              color: item.isBought ? Colors.green : Colors.grey,
                            ),
                            title: Text(
                              item.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              "${item.category} • Quantité : ${item.quantity}",
                            ),
                            onTap: () => toggleBought(item),
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.delete,
                                color: Colors.red,
                              ),
                              onPressed: () => supprimerItem(item),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 4. ECRAN 2 : formulaire d'ajout
// Renvoie un ShoppingItem sans id, l'insertion se fait dans HomePage.
// ---------------------------------------------------------------------------
class AddItemPage extends StatefulWidget {
  const AddItemPage({super.key});

  @override
  State<AddItemPage> createState() => _AddItemPageState();
}

class _AddItemPageState extends State<AddItemPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController qtyController = TextEditingController(text: "1");

  final List<String> categories = ["Alimentaire", "Hygiène", "Autre"];
  String selectedCategory = "Alimentaire";

  @override
  void dispose() {
    nameController.dispose();
    qtyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Ajouter un article")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: "Nom de l'article",
                  hintText: "Ex: Pain, Jus...",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Veuillez saisir le nom de l'article";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: qtyController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Quantité",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Veuillez saisir la quantité";
                  }
                  final qty = int.tryParse(value);
                  if (qty == null || qty <= 0) {
                    return "Quantité invalide (doit être > 0)";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              const Text(
                "Catégorie :",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (var cat in categories)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: (cat == selectedCategory)
                            ? ElevatedButton(
                                onPressed: () =>
                                    setState(() => selectedCategory = cat),
                                child: Text(
                                  cat,
                                  style: const TextStyle(fontSize: 11),
                                ),
                              )
                            : OutlinedButton(
                                onPressed: () =>
                                    setState(() => selectedCategory = cat),
                                child: Text(
                                  cat,
                                  style: const TextStyle(fontSize: 11),
                                ),
                              ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              Center(
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      final item = ShoppingItem(
                        name: nameController.text.trim(),
                        category: selectedCategory,
                        quantity: int.parse(qtyController.text.trim()),
                      );
                      Navigator.pop(context, item);
                    }
                  },
                  child: const Text("Ajouter"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 5. ECRAN 3 : résumé (inchangé)
// ---------------------------------------------------------------------------
class SummaryPage extends StatelessWidget {
  final int totalItems;
  final int boughtItems;

  const SummaryPage({
    super.key,
    required this.totalItems,
    required this.boughtItems,
  });

  @override
  Widget build(BuildContext context) {
    final remainingItems = totalItems - boughtItems;

    return Scaffold(
      appBar: AppBar(title: const Text("Résumé des courses")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      "Total d'articles : $totalItems",
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "Articles achetés : $boughtItems",
                      style: const TextStyle(fontSize: 18, color: Colors.green),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Articles restants : $remainingItems",
                      style: const TextStyle(fontSize: 18, color: Colors.orange),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: boughtItems > 0
                  ? () => Navigator.pop(context, true)
                  : null,
              child: const Text("Supprimer les articles achetés"),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Retour"),
            ),
          ],
        ),
      ),
    );
  }
}
