# Explication complète du code — Ma Liste de Courses (Flutter + Supabase)

> Ce document explique **tout** le projet, du concept le plus basique jusqu'à chaque ligne de `lib/main.dart`.
> Il est écrit pour quelqu'un qui débute et qui doit **présenter le projet à un professeur**.
> Lis-le dans l'ordre. Chaque partie finit par une phrase "ce qu'il faut dire au prof".

---

## Table des matières

1. [Le projet en une phrase](#1-le-projet-en-une-phrase)
2. [Les concepts Flutter à connaître absolument](#2-les-concepts-flutter-à-connaître-absolument)
3. [L'architecture générale (qui parle à qui)](#3-larchitecture-générale-qui-parle-à-qui)
4. [Le backend : pourquoi une base de données ?](#4-le-backend--pourquoi-une-base-de-données-)
5. [La table `shopping_items` (le SQL)](#5-la-table-shopping_items-le-sql)
6. [Haut du fichier : configuration Supabase](#6-haut-du-fichier--configuration-supabase)
7. [La classe `ShoppingItem` (le modèle)](#7-la-classe-shoppingitem-le-modèle)
8. [Écran 1 : `HomePage` / `_HomePageState`](#8-écran-1--homepage--_homepagestate)
9. [Écran 2 : `AddItemPage` (formulaire)](#9-écran-2--additempage-formulaire)
10. [Écran 3 : `SummaryPage` (résumé)](#10-écran-3--summarypage-résumé)
11. [Le parcours complet d'une action (traces)](#11-le-parcours-complet-dune-action-traces)
12. [Les notions avancées expliquées simplement](#12-les-notions-avancées-expliquées-simplement)
13. [Script de démonstration au prof](#13-script-de-démonstration-au-prof)
14. [Questions probables du prof + réponses](#14-questions-probables-du-prof--réponses)
15. [Limites et améliorations possibles](#15-limites-et-améliorations-possibles)

---

## 1. Le projet en une phrase

Une application Flutter (mobile) qui gère **une liste de courses partagée** : on ajoute des articles (nom, catégorie, quantité), on les coche une fois achetés, on les supprime, et tout est **stocké dans une base de données PostgreSQL hébergée sur Supabase**.

Deux "mondes" dans ce projet :

| Monde | Rôle | Fichier / lieu |
|---|---|---|
| **Frontend** (l'app) | Afficher les écrans, les boutons, réagir aux clics | `lib/main.dart` (Flutter / Dart) |
| **Backend** (la base) | Garder les données pour toujours, les partager entre appareils | Supabase (PostgreSQL) |

> **À dire au prof :** « Mon application est un client Flutter. Les données ne sont pas stockées dans l'application mais dans une base PostgreSQL hébergée sur Supabase. L'application lit et écrit dans cette base via une API HTTPS générée automatiquement. »

---

## 2. Les concepts Flutter à connaître absolument

Si tu ne retiens que cette section, tu peux déjà expliquer 80 % du code.

### 2.1 Tout est un "widget"

En Flutter, **chaque élément visuel est un widget** : un texte (`Text`), un bouton (`ElevatedButton`), une icône (`Icon`), une ligne (`Row`), une colonne (`Column`), un espace (`SizedBox`), une page entière (`Scaffold`)...

Les widgets se **composent** comme des poupées russes :

```dart
Scaffold(                       // la page
  body: Center(                 // centre le contenu
    child: Column(              // empile verticalement
      children: [
        Text("Bonjour"),        // 1er enfant
        Icon(Icons.star),       // 2e enfant
      ],
    ),
  ),
)
```

Le mot-clé `child:` = un seul enfant. `children:` = une liste d'enfants.

### 2.2 `StatelessWidget` vs `StatefulWidget`

C'est LE concept le plus important pour l'oral.

| Type | Se souvient-il de quelque chose ? | Exemple dans le projet |
|---|---|---|
| `StatelessWidget` | **Non**. Il est "figé". On le dessine une fois. | `MyApp`, `SummaryPage` |
| `StatefulWidget` | **Oui**. Il a un **état** (`State`) qui peut changer et redessiner l'écran. | `HomePage`, `AddItemPage` |

Un `StatefulWidget` est en **deux morceaux** :

```dart
class HomePage extends StatefulWidget {          // 1) la "coquille" (immuable)
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {   // 2) l'"état" (modifiable)
  List<ShoppingItem> items = [];                 // les données vivent ICI
  bool isLoading = true;

  @override
  Widget build(BuildContext context) { ... }     // comment dessiner l'écran
}
```

**Analogie :** le `StatefulWidget` est le cadre d'un tableau. Le `State` est la peinture à l'intérieur. Quand la peinture change, le cadre ne change pas mais on repeint l'intérieur.

### 2.3 `build()` et `setState()`

- `build(BuildContext context)` est la **fonction qui dessine l'écran**. Flutter l'appelle, et la rappelle à chaque fois qu'il faut redessiner.
- **On ne modifie JAMAIS une variable d'état directement** en espérant voir l'écran changer. Il faut l'envelopper dans `setState` :

```dart
// ❌ FAUX : l'écran ne se redessine pas
items.add(newItem);

// ✅ CORRECT : Flutter sait qu'il doit redessiner
setState(() {
  items.add(newItem);
});
```

`setState` = « j'ai changé une donnée, **redessine-moi** ».

### 2.4 Le cycle de vie : `initState` et `dispose`

| Méthode | Quand est-elle appelée ? | À quoi ça sert ici ? |
|---|---|---|
| `initState()` | **Une fois**, au moment où l'écran apparaît | Lancer le chargement initial : `chargerItems()` |
| `dispose()` | **Une fois**, quand l'écran est détruit | Libérer les contrôleurs de texte (`nameController.dispose()`) |
| `build()` | À chaque redessin | Construire l'interface |

```dart
@override
void initState() {
  super.initState();     // TOUJOURS appeler super d'abord
  chargerItems();        // on va chercher les données dans Supabase
}
```

### 2.5 `async` / `await` / `Future`

Une opération réseau (appeler Supabase) prend du temps. On ne veut pas **bloquer** l'application pendant ce temps.

- `Future<T>` = « une valeur de type T **qui arrivera plus tard** ». C'est une promesse.
- `async` = « cette fonction va peut-être attendre ».
- `await` = « attends que le résultat arrive avant de continuer ».

```dart
Future<void> chargerItems() async {
  //        ↑ renvoie un Future        ↑ autorise await
  final data = await supabase.from(table).select();
  //           ↑ "attends la réponse du serveur"
  // ... ici, on est SÛR que data est arrivé
}
```

**Analogie :** commander un café. Tu ne restes pas figé devant le comptoir (`bloquer` l'app). Tu prends un ticket (`Future`), tu t'assois, et quand on t'appelle (`await`), tu récupères le café.

### 2.6 `mounted` — la sécurité anti-crash

Si l'utilisateur **quitte l'écran** pendant qu'une requête réseau est en cours, l'écran n'existe plus. Appeler `setState` sur un écran détruit = **crash**.

D'où le motif, répété partout dans le code :

```dart
final data = await supabase.from(table).select();
if (!mounted) return;        // "l'écran existe-t-il encore ?" sinon on abandonne
setState(() { ... });        // sécurité : OK, l'écran est toujours là
```

> **À dire au prof :** « `mounted` vérifie que le widget est toujours affiché avant de mettre à jour l'état. Cela évite un crash si l'utilisateur change d'écran pendant une requête réseau asynchrone. »

### 2.7 `context` — "d'où je suis dans l'arbre des widgets"

`BuildContext` est une référence à la **position** du widget dans l'arbre. On en a besoin pour :
- naviguer (`Navigator.push(context, ...)`),
- afficher un message (`ScaffoldMessenger.of(context)`).

### 2.8 `Navigator` — passer d'un écran à un autre

La navigation fonctionne comme une **pile de pages** (comme un navigateur web) :

| Opération | Code | Effet |
|---|---|---|
| Empiler une page | `Navigator.push(context, MaterialPageRoute(builder: ...))` | Ouvre le nouvel écran |
| Dépiler (retour) | `Navigator.pop(context)` | Revient à l'écran précédent |
| **Retour avec une valeur** | `Navigator.pop(context, valeur)` | Revient ET renvoie une donnée |

C'est le mécanisme clé du projet :

```dart
// HomePage demande à AddItemPage de s'ouvrir et ATTEND un ShoppingItem
final newItem = await Navigator.push<ShoppingItem>(
  context,
  MaterialPageRoute(builder: (context) => const AddItemPage()),
);
// Ici, newItem vaut null si l'utilisateur a fait "retour" sans valider,
// ou l'article créé si AddItemPage a fait Navigator.pop(context, item).
```

> **À dire au prof :** « La navigation utilise le motif *push/pop*. `HomePage` ouvre `AddItemPage` avec `Navigator.push` et attend un résultat de type `ShoppingItem`. Le formulaire renvoie l'objet avec `Navigator.pop(context, item)`. C'est ce qui découple le formulaire de la logique d'insertion. »

---

## 3. L'architecture générale (qui parle à qui)

```mermaid
flowchart TD
    subgraph App["Application Flutter (lib/main.dart)"]
        M["main()<br/>Supabase.initialize"] --> MA["MyApp<br/>MaterialApp"]
        MA --> HP["HomePage<br/>(StatefulWidget)"]
        HP -->|Navigator.push| AP["AddItemPage<br/>formulaire"]
        HP -->|Navigator.push| SP["SummaryPage<br/>résumé"]
        AP -.->|"Navigator.pop(item)"| HP
        SP -.->|"Navigator.pop(true/false)"| HP
        HP <-->|"CRUD (select/insert/update/delete)"| CL["client Supabase<br/>(supabase)"]
    end
    CL <-->|HTTPS + clé publishable| DB[("PostgreSQL<br/>public.shopping_items")]
```

Trois couches :

1. **UI** (les widgets) : `MyApp`, `HomePage`, `AddItemPage`, `SummaryPage`.
2. **Modèle** : `ShoppingItem` (traduit une ligne de base ↔ objet Dart).
3. **Accès aux données** : les méthodes asynchrones de `_HomePageState` qui appellent `supabase`.

**Point important pour l'oral :** l'insertion, la mise à jour et la suppression sont **toutes faites dans `HomePage`**, pas dans les écrans secondaires. `AddItemPage` et `SummaryPage` ne font que **retourner une décision**. C'est un bon design : une seule classe possède les données.

---

## 4. Le backend : pourquoi une base de données ?

### Sans base de données (version naïve)

```dart
List<ShoppingItem> items = [
  ShoppingItem(name: "Lait",  category: "Alimentaire", quantity: 2),
  ShoppingItem(name: "Pain",  category: "Alimentaire", quantity: 1),
];
```

Ces données vivent dans la **RAM** (la mémoire vive). Ferme l'app → tout disparaît. Rouvre → les 3 articles codés en dur reviennent.

### Avec une base de données

Les données vivent dans une **table** sur un serveur. L'app les lit au démarrage, et écrit chaque modification.

| Problème | Sans base | Avec Supabase |
|---|---|---|
| Reboot de l'app | Liste perdue | Liste conservée |
| Plusieurs téléphones | Impossible à partager | Même liste partout |
| Preuve de travail pour le prof | Rien | Lignes visibles dans le dashboard |

### Qu'est-ce que Supabase ?

- Un **PostgreSQL hébergé** dans le cloud (gratuit pour un projet étudiant).
- Il génère **automatiquement une API REST** : chaque table devient accessible en HTTP.
- Tu n'écris **aucun serveur backend**. Ton code Dart dit `insert(...)` et Supabase s'occupe du reste.

**Analogie :** PostgreSQL = le moteur de base de données (comme un classeur géant). Supabase = le classeur + le bibliothécaire qui accepte tes demandes par la porte (l'API), sans que tu doives construire le bâtiment toi-même.

> **À dire au prof :** « Supabase est un Backend-as-a-Service : PostgreSQL hébergé avec une API auto-générée. Je n'ai pas eu à développer de serveur ; je consomme directement les tables depuis Flutter via le SDK `supabase_flutter`. »

---

## 5. La table `shopping_items` (le SQL)

C'est le "miroir" de la classe `ShoppingItem`. Une ligne = un article de courses :

| id | name | category | quantity | is_bought | created_at |
|----|------|----------|----------|-----------|------------|
| 1 | Lait | Alimentaire | 2 | false | 2026-12-10 10:00 |
| 2 | Pommes | Alimentaire | 5 | true | 2026-12-10 10:02 |
| 3 | Savon | Hygiène | 1 | false | 2026-12-10 10:05 |

Le script qui crée la table (à montrer au prof, il est dans `SUPABASE_START_HERE.md`) :

```sql
create table if not exists public.shopping_items (
  id          bigint generated by default as identity primary key,
  name        text    not null,
  category    text    not null default 'Autre',
  quantity    integer not null default 1 check (quantity > 0),
  is_bought   boolean not null default false,
  created_at  timestamptz not null default now()
);
```

Ligne par ligne :

| Élément | Signification |
|---|---|
| `id ... identity primary key` | Numéro unique, **généré automatiquement** (1, 2, 3...) par la base. C'est pour ça que Dart met `null` avant l'insertion. |
| `name text not null` | Texte obligatoire (un article a toujours un nom). |
| `category text default 'Autre'` | Texte, valeur par défaut `'Autre'`. |
| `quantity integer check (quantity > 0)` | Entier, et la base **refuse** les quantités ≤ 0. |
| `is_bought boolean default false` | Vrai/faux : article acheté ou non. `false` par défaut. |
| `created_at timestamptz default now()` | Date de création automatique (non utilisée dans l'app mais utile). |

### Les politiques RLS (Row Level Security)

```sql
alter table public.shopping_items enable row level security;

create policy "tp_select" on public.shopping_items for select to anon, authenticated using (true);
create policy "tp_insert" on public.shopping_items for insert to anon, authenticated with check (true);
create policy "tp_update" on public.shopping_items for update to anon, authenticated using (true) with check (true);
create policy "tp_delete" on public.shopping_items for delete to anon, authenticated using (true);
```

**Pourquoi ?** Toute table Supabase est exposée sur Internet via une API. RLS est le **vigile à l'entrée** : il décide quelles lignes la clé publique (`anon`) peut lire/écrire.
Ces 4 politiques disent : « autorise la clé `anon` à tout faire ».

> ⚠️ **À dire au prof (montre que tu comprends) :** « Ces politiques sont ouvertes (`using (true)`) volontairement pour un TP. En production, on les remplacerait par `auth.uid() = user_id` pour que chaque utilisateur ne voie que ses propres lignes. »

**Piège n°1 des débutants :** table créée mais liste vide dans l'app → c'est presque toujours les politiques RLS manquantes.

---

## 6. Haut du fichier : configuration Supabase

```dart
import 'package:flutter/material.dart';                 // widgets Material (boutons, AppBar...)
import 'package:supabase_flutter/supabase_flutter.dart'; // SDK Supabase

const String supabaseUrl = 'https://ebjjqyqzlgehlogwmwkh.supabase.co';
const String supabaseKey = 'sb_publishable_04iP40eSFE06DrFpmBiVAA_xfD9oYn5';
const String table = 'shopping_items';

final supabase = Supabase.instance.client;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseKey);
  runApp(const MyApp());
}
```

### `import`

Deux bibliothèques :
- `material.dart` : fournit `Scaffold`, `AppBar`, `ElevatedButton`, `Colors`, etc.
- `supabase_flutter.dart` : fournit `Supabase`, `SupabaseClient`.

### Les constantes de configuration

| Constante | Rôle |
|---|---|
| `supabaseUrl` | Adresse du projet Supabase (trouvable dans *Project Settings > API*). |
| `supabaseKey` | Clé **publishable** (aussi appelée *anon*). **Conçue pour être publique** : elle est embarquée dans l'app. Elle ne donne que les droits définis par RLS. |
| `table` | Nom de la table, utilisé partout pour éviter de répéter `'shopping_items'`. |

> ⚠️ La clé **secret** / `service_role` ne doit **jamais** être dans une app mobile : elle contourne RLS.

### `final supabase = Supabase.instance.client;`

Un **client global**. Après `Supabase.initialize(...)`, on peut utiliser `supabase` n'importe où dans le fichier, sans le repasser en paramètre. C'est le "téléphone" qui relie l'app à la base.

### `main()` : le point d'entrée

```dart
Future<void> main() async { ... }
```

`main` est la **première fonction exécutée**. Elle est `async` parce qu'elle attend l'initialisation Supabase.

```dart
WidgetsFlutterBinding.ensureInitialized();
```
Prépare le moteur Flutter (accès aux plugins natifs) **avant** d'appeler du code asynchrone. Obligatoire quand on fait de l'`await` avant `runApp`. Sans ça → crash au démarrage.

```dart
await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseKey);
```
Initialise la connexion. **On attend** (`await`) qu'elle soit prête, sinon le premier appel à `supabase.from(...)` échouerait.

```dart
runApp(const MyApp());
```
Lance l'application. `MyApp` est le widget racine.

### `MyApp`

```dart
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,          // enlève le bandeau "DEBUG"
      theme: ThemeData(primarySwatch: Colors.blue), // thème bleu
      home: const HomePage(),                     // premier écran affiché
    );
  }
}
```

- `StatelessWidget` : l'app elle-même ne change pas, donc pas besoin d'état.
- `MaterialApp` : la "coquille" qui fournit le thème, la navigation, la police Material.
- `home:` : le premier écran de la pile de navigation.

> **À dire au prof :** « `main()` est asynchrone : il initialise Supabase avec la clé publique avant de lancer `runApp`. `MyApp` est un `StatelessWidget` qui configure `MaterialApp` et déclare `HomePage` comme écran d'accueil. »

---

## 7. La classe `ShoppingItem` (le modèle)

```dart
class ShoppingItem {
  final int? id;         // null tant que la ligne n'existe pas en base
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
```

### Pourquoi une classe "modèle" ?

C'est un **objet Dart qui représente une ligne de la table**. Au lieu de manipuler des `Map<String, dynamic>` partout (sujet aux fautes de frappe comme `map['nam']`), on manipule des objets avec des vrais champs typés (`item.name`, `item.quantity`). Le compilateur nous protège.

### Détails du constructeur

| Élément | Explication |
|---|---|
| `final int? id` | `int?` = entier **ou null**. `null` = pas encore enregistré dans la base (l'id sera généré par PostgreSQL). `final` = on ne le change jamais après création. |
| `required this.name` | Obligatoire à la création. |
| `this.isBought = false` | Optionnel, valeur par défaut `false`. |
| `{ ... }` | Le constructeur est **nommé** : on écrit `ShoppingItem(name: ..., category: ...)`. |

Exemple de création :

```dart
final item = ShoppingItem(
  name: "Pain",
  category: "Alimentaire",
  quantity: 3,
); // id == null, isBought == false
```

### `fromMap` — base → Dart

```dart
factory ShoppingItem.fromMap(Map<String, dynamic> map) {
  return ShoppingItem(
    id: map['id'] as int,
    name: map['name'] as String,
    category: map['category'] as String,
    quantity: map['quantity'] as int,
    isBought: map['is_bought'] as bool,
  );
}
```

Supabase renvoie chaque ligne sous forme de `Map<String, dynamic>` (un dictionnaire JSON). Cette méthode la **convertit en objet Dart**.

- `factory` = un constructeur qui ne crée pas forcément "le même objet" simple ; ici il construit à partir d'une Map. On l'appelle `ShoppingItem.fromMap(map)`.
- `as int`, `as String`, `as bool` = **cast** : « je te garantis que c'est de ce type ».
- ⚠️ `is_bought` (snake_case, côté SQL) ↔ `isBought` (camelCase, côté Dart). C'est le pont entre les deux conventions.

**Subtilité importante :** `data.map(ShoppingItem.fromMap)` fonctionne car `fromMap` prend exactement un `Map<String, dynamic>` — c'est le même paramètre que celui que `map()` fournit à chaque élément de la liste.

### `toInsert` — Dart → base

```dart
Map<String, dynamic> toInsert() {
  return {
    'name': name,
    'category': category,
    'quantity': quantity,
    'is_bought': isBought,
  };
}
```

L'inverse : transforme l'objet en Map pour l'insertion. **On ne met PAS `id`** : c'est PostgreSQL qui le génère (`identity`).

> **À dire au prof :** « `ShoppingItem` est mon modèle. `fromMap` désérialise une ligne PostgreSQL en objet Dart ; `toInsert` sérialise un objet Dart en ligne insérable. `id` reste nullable car il n'existe qu'après l'insertion. »

---

## 8. Écran 1 : `HomePage` / `_HomePageState`

C'est le cœur du projet. Décomposons.

### 8.1 L'état

```dart
class _HomePageState extends State<HomePage> {
  final List<String> categories = ["Tous", "Alimentaire", "Hygiène", "Autre"];
  String selectedCategory = "Tous";

  List<ShoppingItem> items = [];   // les articles affichés
  bool isLoading = true;           // vrai pendant le chargement réseau
  String? erreur;                  // message d'erreur éventuel
}
```

Trois "états" qui pilotent l'écran :

| Variable | Sert à |
|---|---|
| `items` | La liste des articles en mémoire (copie des données de la base) |
| `isLoading` | Afficher un spinner (`CircularProgressIndicator`) pendant le chargement |
| `erreur` | Afficher un écran d'erreur si Supabase n'est pas joignable |
| `selectedCategory` | Le filtre actif (onglet sélectionné) |

### 8.2 `initState` → premier chargement

```dart
@override
void initState() {
  super.initState();
  chargerItems();
}
```

Quand `HomePage` apparaît, on charge immédiatement la liste depuis Supabase. `super.initState()` doit **toujours** être appelé en premier.

### 8.3 LECTURE (Read) : `chargerItems()`

```dart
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
```

Décryptage de la ligne clé :

```dart
final data = await supabase.from(table).select().order('id');
```

Cela correspond **exactement** au SQL :

```sql
SELECT * FROM shopping_items ORDER BY id;
```

| Dart | SQL |
|---|---|
| `supabase.from('shopping_items')` | `FROM shopping_items` |
| `.select()` | `SELECT *` |
| `.order('id')` | `ORDER BY id` |

Puis :

```dart
items = data.map(ShoppingItem.fromMap).toList();
```

`data` est une `List<Map<String, dynamic>>`. On applique `fromMap` à chaque élément (`.map`) et on reconvertit en liste (`.toList()`). Résultat : `List<ShoppingItem>`.

**Le `try/catch` :** tout appel réseau peut échouer (pas d'Internet, serveur down). `try` = « essaie » ; `catch (e)` = « si ça casse, attrape l'erreur `e` et réagis ». Ici on affiche l'écran d'erreur.

### 8.4 Le filtre et le compteur

```dart
int boughtCount() => items.where((item) => item.isBought).length;

List<ShoppingItem> filteredItems() {
  if (selectedCategory == "Tous") return items;
  return items.where((item) => item.category == selectedCategory).toList();
}
```

- `items.where((item) => item.isBought)` = **garde** seulement les articles dont `isBought` est vrai. `.length` = leur nombre.
- `filteredItems()` = applique le filtre de catégorie. Si "Tous", on renvoie tout ; sinon on ne garde que la catégorie choisie.

`(item) => item.isBought` est une **fonction anonyme** (lambda) : « pour un item donné, renvoie vrai s'il est acheté ».

> À noter : le filtrage se fait **en mémoire**, pas dans la base. On aurait pu faire `.eq('category', selectedCategory)` côté SQL, mais comme la liste est petite, filtrer localement est plus simple et instantané.

### 8.5 AJOUT (Create) : `ajouterItem()`

```dart
Future<void> ajouterItem() async {
  // 1) Ouvre le formulaire et ATTEND un ShoppingItem (ou null)
  final newItem = await Navigator.push<ShoppingItem>(
    context,
    MaterialPageRoute(builder: (context) => const AddItemPage()),
  );
  if (newItem == null || !mounted) return; // annulé → on ne fait rien

  try {
    // 2) INSERT dans la base
    await supabase.from(table).insert(newItem.toInsert());
    // 3) Rechargement pour récupérer l'id généré par Postgres
    await chargerItems();
    if (!mounted) return;
    message("${newItem.name} ajouté à la liste");
  } catch (e) {
    if (!mounted) return;
    message("Erreur : ajout impossible");
  }
}
```

Traduction SQL de l'insertion :

```sql
INSERT INTO shopping_items (name, category, quantity, is_bought)
VALUES ('Pain', 'Alimentaire', 3, false);
```

Pourquoi recharger après l'insertion ? Parce que le `newItem` local a `id == null`. Seule la base connaît le vrai id. Pour pouvoir ensuite cocher/supprimer cet article, il faut **relire** la liste depuis la base → `chargerItems()`.

### 8.6 MISE À JOUR (Update) : `toggleBought()`

```dart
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
```

SQL équivalent :

```sql
UPDATE shopping_items SET is_bought = true WHERE id = 3;
```

| Dart | SQL |
|---|---|
| `.update({'is_bought': nouveau})` | `SET is_bought = ...` |
| `.eq('id', item.id!)` | `WHERE id = ...` |

**Le motif "optimiste" (à expliquer au prof, c'est un vrai point fort) :**

1. On change l'affichage **immédiatement** (`setState`) → l'utilisateur voit la case se cocher sans délai.
2. On envoie la mise à jour au serveur **en arrière-plan**.
3. Si le serveur échoue → on **annule** le changement visuel (`item.isBought = !nouveau`) pour rester cohérent avec la base.

`item.id!` : le `!` dit « je sais que id n'est pas null ici » (l'article vient forcément de la base, donc il a un id). On l'appelle *null assertion operator*.

> **À dire au prof :** « J'ai implémenté une mise à jour optimiste : l'interface réagit instantanément sans attendre le réseau, et je fais un rollback visuel en cas d'échec pour garder la cohérence entre l'UI et la base. »

### 8.7 SUPPRESSION (Delete) : `supprimerItem()`

```dart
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
```

SQL :

```sql
DELETE FROM shopping_items WHERE id = 3;
```

Note la différence avec `toggleBought` : ici on n'est **pas optimiste**. On attend le succès du serveur, **puis** on retire de la liste locale. Pourquoi ? Parce que si on retirait d'abord et que le serveur échoue, il faudrait "réinsérer" l'élément à sa place exacte — plus compliqué. Attendre puis retirer est plus simple et plus sûr.

### 8.8 SUPPRESSION DES ACHETÉS : `supprimerAchetes()`

```dart
Future<void> supprimerAchetes() async {
  try {
    await supabase.from(table).delete().eq('is_bought', true);
    await chargerItems();
    if (!mounted) return;
    message("Articles achetés supprimés");
  } catch (e) { ... }
}
```

SQL :

```sql
DELETE FROM shopping_items WHERE is_bought = true;   -- supprime PLUSIEURS lignes
```

C'est une **suppression en masse** : la condition `is_bought = true` touche plusieurs lignes d'un coup. On recharge ensuite la liste.

### 8.9 Navigation vers le résumé : `ouvrirResume()`

```dart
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
```

On passe des **paramètres** au `SummaryPage` (`totalItems`, `boughtItems`), et on attend un **booléen** en retour :
- `true` → l'utilisateur a cliqué "Supprimer les articles achetés" → on exécute `supprimerAchetes()`.
- `false` ou `null` → simple retour, on ne fait rien.

### 8.10 `build()` : la structure de l'écran

```dart
Scaffold(
  appBar: AppBar(title: ..., actions: [ refresh, pie_chart ]),
  body: buildBody(),
  floatingActionButton: FloatingActionButton(onPressed: ajouterItem, child: Icon(Icons.add)),
)
```

| Élément | Rôle |
|---|---|
| `Scaffold` | La structure standard : barre du haut, corps, bouton flottant |
| `appBar` | Barre du titre + 2 icônes : **recharger** et **résumé** |
| `body` | Le contenu (délégué à `buildBody()`) |
| `FloatingActionButton` | Le bouton **+** rond en bas à droite → `ajouterItem` |

Pourquoi sortir `buildBody()` dans une méthode séparée ? Pour garder `build()` lisible. C'est une bonne pratique.

### 8.11 `buildBody()` : trois états d'affichage

```dart
Widget buildBody() {
  if (isLoading) {
    return const Center(child: CircularProgressIndicator()); // 1) chargement
  }
  if (erreur != null) {
    return ...; // 2) erreur + bouton "Réessayer"
  }
  final shown = filteredItems();
  return ...; // 3) contenu normal
}
```

C'est le motif **"les trois états d'un écran connecté"** :

1. **Chargement** → spinner.
2. **Erreur** → icône `cloud_off`, message, bouton Réessayer.
3. **Succès** → la liste.

> **À dire au prof :** « J'ai géré explicitement les trois états d'un écran qui dépend du réseau : loading, error, success. C'est ce qui évite les écrans blancs ou les crashs. »

### 8.12 Le contenu : carte résumé, filtres, liste

**Carte résumé** (en haut) :

```dart
Card(
  child: Padding(
    padding: const EdgeInsets.all(16),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text("Total : ${items.length} article(s)"),
        Text("Achetés : ${boughtCount()}"),
      ],
    ),
  ),
)
```

- `Card` = une "carte" avec ombre.
- `Row` = disposition **horizontale** ; `mainAxisAlignment: spaceBetween` = pousse les deux textes aux extrémités.
- `"${items.length}"` = **interpolation** : insère la valeur dans la chaîne.

**Boutons de filtre :**

```dart
Row(
  children: [
    for (var cat in categories)           // boucle DANS la liste de widgets
      Expanded(                            // chaque bouton prend une part égale de la largeur
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: (cat == selectedCategory) // sélectionné ?
              ? ElevatedButton(...)        // bouton plein
              : OutlinedButton(...),       // bouton contour
        ),
      ),
  ],
)
```

- `for (...)` dans `children:` est une **collection-for** : génère un widget par catégorie.
- `Expanded` = « prends toute la place disponible » → 4 boutons de largeur égale.
- **Opérateur ternaire** `condition ? A : B` = « si condition alors A sinon B » → bouton plein si sélectionné, contour sinon.

**La liste elle-même :**

```dart
Expanded(
  child: RefreshIndicator(
    onRefresh: chargerItems,                 // "tirer vers le bas pour recharger"
    child: shown.isEmpty
        ? ListView(children: [ Text("Aucun article...") ])
        : ListView.builder(
            itemCount: shown.length,
            itemBuilder: (context, index) {
              final item = shown[index];
              return Card(
                child: ListTile(
                  leading: Icon(item.isBought ? Icons.check_circle : Icons.radio_button_unchecked),
                  title: Text(item.name),
                  subtitle: Text("${item.category} • Quantité : ${item.quantity}"),
                  onTap: () => toggleBought(item),
                  trailing: IconButton(icon: Icon(Icons.delete), onPressed: () => supprimerItem(item)),
                ),
              );
            },
          ),
  ),
)
```

| Élément | Explication |
|---|---|
| `Expanded` | La liste prend toute la hauteur restante (indispensable dans une `Column` avec `ListView`) |
| `RefreshIndicator` | Geste "pull to refresh" natif ; appelle `chargerItems()` |
| `ListView` (vide) | Version simple : une colonne scrollable avec un texte "Aucun article" |
| `ListView.builder` | Version **performante** : ne construit que les éléments visibles. `itemCount` = combien, `itemBuilder` = comment dessiner l'élément `index` |
| `ListTile` | Le composant "ligne de liste" standard : `leading` (gauche), `title` (titre), `subtitle` (sous-titre), `trailing` (droite), `onTap` (clic) |

**Pourquoi `ListView.builder` et pas `ListView` ?** Avec 1000 articles, `ListView` construirait les 1000 widgets d'un coup. `ListView.builder` ne construit que ceux affichés à l'écran → économie de mémoire et de CPU. C'est un point technique que le prof appréciera.

**Le ternaire visuel :** `item.isBought ? check_circle vert : radio_button gris`. L'icône change selon l'état de l'article.

**Les interactions :**
- `onTap: () => toggleBought(item)` → toucher la ligne coche/décoche.
- `trailing: IconButton(... supprimerItem)` → le bouton poubelle supprime.

### 8.13 `message()`

```dart
void message(String texte) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texte)));
}
```

`SnackBar` = le petit bandeau qui apparaît en bas de l'écran quelques secondes. `ScaffoldMessenger.of(context)` retrouve le `Scaffold` le plus proche pour y afficher le bandeau. Utilisé pour le feedback utilisateur (succès/erreur).

---

## 9. Écran 2 : `AddItemPage` (formulaire)

```dart
class AddItemPage extends StatefulWidget { ... }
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
}
```

### Les briques du formulaire

| Objet | Rôle |
|---|---|
| `TextEditingController` | **Contrôleur** qui lit/écrit le texte d'un champ. `nameController.text` = ce que l'utilisateur a tapé |
| `GlobalKey<FormState>` | Une **clé unique** qui donne accès au `Form` pour le valider (`_formKey.currentState!.validate()`) |
| `text: "1"` | Valeur de départ du champ quantité → déjà rempli avec 1 |

### `dispose()` et les contrôleurs

Un `TextEditingController` est une ressource (il écoute le champ de texte). Il faut le **libérer** quand l'écran est détruit, sinon **fuite mémoire**. D'où :

```dart
@override
void dispose() {
  nameController.dispose();   // libère le contrôleur 1
  qtyController.dispose();    // libère le contrôleur 2
  super.dispose();            // TOUJOURS en dernier
}
```

### `Form` et `TextFormField`

```dart
Form(
  key: _formKey,
  child: Column(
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
          return null;    // null = pas d'erreur
        },
      ),
      ...
    ],
  ),
)
```

| Élément | Explication |
|---|---|
| `Form` | Regroupe plusieurs champs et permet de **tous** les valider en un appel |
| `TextFormField` | Un champ texte avec validation intégrée |
| `decoration` | L'apparence : label (au-dessus), hint (gris dans le champ), bordure |
| `validator` | Fonction appelée par `validate()`. **Retourne une String = message d'erreur**, ou **`null` = valide** |

**La règle d'or du `validator` :** `null` signifie "tout va bien". Toute chaîne non-nulle est affichée en rouge sous le champ.

### Validation de la quantité

```dart
validator: (value) {
  if (value == null || value.trim().isEmpty) {
    return "Veuillez saisir la quantité";
  }
  final qty = int.tryParse(value);
  if (qty == null || qty <= 0) {
    return "Quantité invalide (doit être > 0)";
  }
  return null;
}
```

- `int.tryParse(value)` : essaie de convertir le texte en entier. Renvoie `null` si ce n'est pas un nombre (ex: `"abc"`). Contrairement à `int.parse` qui planterait.
- Double vérification : ce n'est pas vide **et** c'est un entier **et** il est > 0. (La base SQL vérifie aussi `quantity > 0` → défense en profondeur.)

### Le bouton "Ajouter" et le retour

```dart
ElevatedButton(
  onPressed: () {
    if (_formKey.currentState!.validate()) {     // 1) tous les champs valides ?
      final item = ShoppingItem(
        name: nameController.text.trim(),
        category: selectedCategory,
        quantity: int.parse(qtyController.text.trim()),
      );
      Navigator.pop(context, item);               // 2) retourne l'article à HomePage
    }
  },
  child: const Text("Ajouter"),
)
```

1. `validate()` lance **tous** les `validator`. Si un seul renvoie une erreur → `false` et l'erreur s'affiche.
2. Si tout est valide → on construit un `ShoppingItem` (sans id) et on le renvoie avec `Navigator.pop(context, item)`.

**Point clé du design :** `AddItemPage` **n'écrit pas dans la base**. Il renvoie un objet. C'est `HomePage.ajouterItem()` qui fait l'`insert`. Ça évite que le formulaire connaisse Supabase → **séparation des responsabilités**.

`nameController.text.trim()` : `.trim()` enlève les espaces avant/après. `"  Pain  "` → `"Pain"`.

---

## 10. Écran 3 : `SummaryPage` (résumé)

```dart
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
    ...
  }
}
```

- **`StatelessWidget`** : cet écran ne change pas de lui-même, il reçoit ses données en paramètres. Pas besoin d'état.
- Il reçoit `totalItems` et `boughtItems` **au moment de sa création** (passés par `ouvrirResume`).
- Il calcule `remainingItems` = total − achetés.

Les deux boutons :

```dart
ElevatedButton(
  onPressed: boughtItems > 0
      ? () => Navigator.pop(context, true)    // possible seulement s'il y a des achetés
      : null,                                 // null = bouton désactivé (grisé)
  child: const Text("Supprimer les articles achetés"),
),

OutlinedButton(
  onPressed: () => Navigator.pop(context, false),  // simple retour
  child: const Text("Retour"),
),
```

**Détail malin :** `onPressed: null` **désactive** un bouton dans Flutter (il devient grisé et non cliquable). Ici, on ne peut supprimer les achetés que s'il y en a au moins un.

**Le retour de valeurs :** `pop(context, true)` renvoie `true` à `HomePage`, qui déclenche alors la suppression. `pop(context, false)` renvoie `false` → on ne fait rien.

> **À dire au prof :** « `SummaryPage` est un `StatelessWidget` : il reçoit les statistiques en paramètres et renvoie un booléen indiquant si l'utilisateur souhaite supprimer les articles achetés. La décision et l'action restent dans `HomePage`. »

---

## 11. Le parcours complet d'une action (traces)

### 11.1 Ajouter un article

```mermaid
sequenceDiagram
    participant U as Utilisateur
    participant HP as HomePage
    participant AP as AddItemPage
    participant SB as Supabase

    U->>HP: clique le bouton +
    HP->>AP: Navigator.push(...)
    U->>AP: remplit nom/quantité/catégorie
    U->>AP: clique "Ajouter"
    AP->>AP: _formKey.validate()
    AP-->>HP: Navigator.pop(context, item)  (item.id = null)
    HP->>SB: INSERT INTO shopping_items ...
    SB-->>HP: (ligne créée, id généré)
    HP->>SB: SELECT * ORDER BY id
    SB-->>HP: toutes les lignes
    HP->>HP: setState(items = ...)
    HP->>U: SnackBar "Pain ajouté"
```

### 11.2 Cocher un article

```mermaid
sequenceDiagram
    participant U as Utilisateur
    participant HP as HomePage
    participant SB as Supabase

    U->>HP: tape sur la ligne "Pain"
    HP->>HP: setState(item.isBought = true)  (instantané)
    HP->>SB: UPDATE ... SET is_bought = true WHERE id = 5
    alt le serveur répond OK
        SB-->>HP: succès
    else erreur réseau
        SB-->>HP: erreur
        HP->>HP: rollback (isBought = false)
        HP->>U: SnackBar "Erreur : mise à jour impossible"
    end
```

### 11.3 Supprimer un article

```mermaid
sequenceDiagram
    participant U as Utilisateur
    participant HP as HomePage
    participant SB as Supabase

    U->>HP: clique la poubelle
    HP->>SB: DELETE WHERE id = 5
    alt succès
        SB-->>HP: OK
        HP->>HP: setState(items.remove(item))
        HP->>U: SnackBar "Pain supprimé"
    else erreur
        SB-->>HP: erreur
        HP->>U: SnackBar "Erreur : suppression impossible"
    end
```

---

## 12. Les notions avancées expliquées simplement

| Notion | Explication simple | Où dans le code |
|---|---|---|
| `Future<T>` | Une valeur de type T qui arrivera plus tard | chaque méthode `Future<void>` |
| `async/await` | "attends sans bloquer" | `chargerItems`, `ajouterItem`, ... |
| `mounted` | l'écran est-il encore affiché ? | juste avant chaque `setState` après un `await` |
| `try/catch` | gère les erreurs sans crash | toutes les méthodes réseau |
| `final` | ne peut plus être réassigné | `id`, `supabase`, `_formKey` |
| `const` | constante connue à la compilation (optimisation) | `const Text(...)`, `const Icon(...)` |
| `?` (nullable) | peut valoir `null` | `int? id`, `String? erreur` |
| `!` (null assertion) | "je certifie que ce n'est pas null" | `item.id!` |
| Ternaire `a ? b : c` | if/else en une ligne | catégorie sélectionnée, icône cochée |
| `=>` (arrow) | fonction en une expression | `() => items.remove(item)` |
| Collection-for | boucle qui génère des widgets | boutons de catégorie |
| `factory` | constructeur spécial | `ShoppingItem.fromMap` |
| `.map().toList()` | transformer chaque élément d'une liste | chargement des données |
| `.where()` | filtrer une liste | `boughtCount`, `filteredItems` |
| `setState` | "redessine l'écran" | partout dans `_HomePageState` |
| Motif optimiste | UI d'abord, serveur ensuite, rollback si échec | `toggleBought` |
| Séparation des responsabilités | UI / modèle / accès données séparés | les 3 écrans + modèle + méthodes CRUD |

---

## 13. Script de démonstration au prof

Voici un déroulé de 5 minutes qui suit l'ordre logique :

1. **Montrer le résultat d'abord** : lancer l'app, ajouter un article, le cocher, le supprimer. « Voici ce que fait l'application. »
2. **Ouvrir `lib/main.dart`** et dire : « Tout tient dans un fichier, organisé en 5 blocs numérotés : config, modèle, écran liste, formulaire, résumé. »
3. **Montrer le dashboard Supabase** (Table Editor > `shopping_items`). Ajouter un article dans l'app → rafraîchir le dashboard → « la ligne est apparue ». C'est **la preuve** que le backend fonctionne.
4. **Fermer complètement l'app et la relancer** → « les données sont toujours là ». C'est **l'intérêt** de la base.
5. **Expliquer le mapping** : montrer `fromMap` / `toInsert` et dire « le modèle fait le pont entre JSON/SQL et objets Dart ».
6. **Expliquer un CRUD** : `select` (read), `insert` (create), `update` (update), `delete` (delete) et les mapper au SQL.
7. **Expliquer le motif optimiste** dans `toggleBought` : « l'UI réagit sans attendre, et je fais un rollback si le serveur échoue ».
8. **Expliquer la navigation push/pop** : le formulaire renvoie un objet, le résumé renvoie un booléen.
9. **Mentionner la sécurité** : la clé publishable est publique, protégée par RLS ; la clé secret n'est jamais dans l'app.

---

## 14. Questions probables du prof + réponses

**Q : Pourquoi Supabase et pas Firebase ?**
R : Supabase fournit PostgreSQL (SQL classique que je maîtrise) et une API auto-générée. C'est autorisé par l'énoncé, et ça évite d'écrire un serveur.

**Q : Où sont stockées les données ?**
R : Dans une base PostgreSQL hébergée chez Supabase, table `public.shopping_items`. L'app n'en garde qu'une copie en mémoire (`items`).

**Q : Que se passe-t-il si je ferme l'app ?**
R : Les données restent dans la base. Au prochain lancement, `initState` appelle `chargerItems()` qui les relit.

**Q : Et si deux personnes ouvrent l'app en même temps ?**
R : Elles lisent la même table → elles voient la même liste. Elles rafraîchissent (tirer vers le bas ou icône refresh) pour voir les changements des autres. (Pour du temps réel, on ajouterait les *realtime subscriptions* de Supabase — mentionné comme amélioration.)

**Q : La clé API dans le code, c'est pas dangereux ?**
R : C'est la clé *publishable/anon*, conçue pour être publique. Elle ne peut faire que ce que RLS autorise. La clé *secret/service_role* n'est jamais dans l'app.

**Q : Pourquoi `id` est nullable ?**
R : Avant l'insertion, l'objet Dart n'a pas encore d'id : c'est PostgreSQL qui le génère (`identity`). On le récupère en rechargeant la liste après l'insert.

**Q : Pourquoi recharger toute la liste après un ajout ?**
R : Pour récupérer l'id généré côté serveur. Sans lui, impossible de cocher/supprimer le nouvel article.

**Q : Pourquoi `setState` et pas juste modifier la variable ?**
R : `setState` signale à Flutter de reconstruire l'interface. Sans lui, les données changent mais l'écran ne se redessine pas.

**Q : À quoi sert `mounted` ?**
R : À ne pas appeler `setState` sur un écran déjà fermé (sinon crash), puisqu'un `await` peut se terminer après que l'utilisateur ait quitté l'écran.

**Q : Pourquoi `ListView.builder` ?**
R : Performance : il ne construit que les lignes visibles au lieu de toutes d'un coup.

**Q : Où est la logique d'insertion ?**
R : Dans `HomePage`, pas dans `AddItemPage`. Le formulaire ne fait que renvoyer un objet. Ça garde les écrans découplés de la base.

**Q : Comment garantis-tu qu'une quantité est valide ?**
R : Double protection : `validator` côté Dart (`int.tryParse`, `> 0`) et contrainte SQL `check (quantity > 0)`.

---

## 15. Limites et améliorations possibles

Montrer que tu connais les limites d'un projet étudiant est un **plus** pour l'oral.

| Limite actuelle | Amélioration |
|---|---|
| RLS ouverte à tous (`using (true)`) | Auth Supabase + `user_id` par ligne |
| Pas de temps réel | `supabase.channel(...).onPostgresChanges(...)` |
| Rechargement complet après chaque écriture | Utiliser `insert().select()` et mettre à jour la liste locale |
| `delete` non optimiste | Retirer d'abord puis rollback si échec |
| Pas de tests | Tests widget / tests d'intégration |
| Clés en dur dans le code | `--dart-define` + `String.fromEnvironment` |
| Pas de gestion hors-ligne | Cache local (SQLite / `shared_preferences`) |
| Suppression sans confirmation | `showDialog` de confirmation avant `delete` |
| Un seul écran liste | Découper en fichiers séparés (`models/`, `screens/`, `services/`) |

**Une amélioration facile à citer :** déplacer les appels Supabase dans un fichier `services/shopping_service.dart`. Ça sépare encore mieux l'UI de l'accès aux données (architecture en couches).

---

## Récapitulatif ultra-court (si tu n'as que 60 secondes)

> « C'est une app Flutter de liste de courses. Le code est dans `lib/main.dart`, organisé en 5 parties : configuration Supabase, modèle `ShoppingItem`, écran liste `HomePage`, formulaire `AddItemPage`, résumé `SummaryPage`. Les données sont stockées dans une table PostgreSQL `shopping_items` sur Supabase, et l'app fait du CRUD via le SDK : `select` pour lire, `insert` pour ajouter, `update` pour cocher, `delete` pour supprimer. La navigation utilise `Navigator.push/pop` avec retour de valeurs. J'utilise `setState` pour redessiner l'écran, `async/await` pour le réseau, `mounted` pour éviter les crashs, et une mise à jour optimiste avec rollback pour le cochage. »
