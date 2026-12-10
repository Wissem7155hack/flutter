# Supabase for a Shopping List: Start Here (absolute beginner)

> **STATUS: already set up for this project.** The Supabase project exists, the
> `shopping_items` table and its policies are created, and `lib/main.dart` is
> wired to it (read the credentials at the top of the file). The sections below
> are kept so you can understand *what* was done and reproduce it. To run the
> app, just `flutter run`; to see the rows, open Table Editor.

This file answers three questions:

1. What is a database, and why does a shopping list app need one?
2. What is Supabase, and do I have to create a database myself?
3. What exactly should I (the student) do next, and what do I need to give the developer (me)?

If you want the complete technical walkthrough with the full `main.dart`, see `SUPABASE_FLT11.md`.
This file is the "explain it like I am brand new" version.

---

## 1. What is a database? (the notebook analogy)

Right now your app keeps the list in **RAM**, inside this variable in `lib/main.dart`:

```dart
List<ShoppingItem> items = [
  ShoppingItem("Lait", "Alimentaire", 2),
  ShoppingItem("Pommes", "Alimentaire", 5),
  ShoppingItem("Savon", "Hygiène", 1),
];
```

Think of RAM as a **whiteboard**. It is fast and easy to write on, but the moment the app closes, someone wipes the whiteboard clean. When you reopen the app, `items` is rebuilt from those same three hardcoded lines. Every add, check, and delete is gone.

A **database** is a **notebook on a shelf**. It lives outside the app. When the app starts, it reads the notebook. When you add an item, it writes a line in the notebook. Close the app, reopen it, the notebook is still there.

A database stores data as **tables**. A table is literally like a spreadsheet:

**Table: `shopping_items`**

| id | name   | category    | quantity | is_bought | created_at |
|----|--------|-------------|----------|-----------|------------|
| 1  | Lait   | Alimentaire | 2        | false     | 2026-12-10 |
| 2  | Pommes | Alimentaire | 5        | true      | 2026-12-10 |
| 3  | Savon  | Hygiène     | 1        | false     | 2026-12-10 |

Vocabulary, once and for all:

| Word    | Meaning in this project                                  |
|---------|----------------------------------------------------------|
| Table   | The whole spreadsheet, here `shopping_items`              |
| Row     | One item, e.g. the `Lait` line                            |
| Column  | One field, e.g. `quantity`                                |
| `id`    | A unique number the database gives each row automatically |
| Query   | A question/command sent to the database ("give me all rows") |

---

## 2. Why would a shopping list need a database?

Because without one, your app has a real bug that anyone can see in 5 seconds:

> Add 3 items, check 2, close the app, reopen it. Everything is back to Lait / Pommes / Savon.

Three honest reasons for this project:

1. **Persistence.** Users expect their list to survive a restart. That is the baseline for any real app.
2. **Shared list.** The real use case is a household list: one person adds "milk", another person at the store checks it off on their own phone. Two devices = the data cannot live inside one phone's RAM. It must live on a server both can reach.
3. **Course requirement.** Your brief says the backend is part of the mini-project (Firebase or Supabase, your choice). A perfect UI with no backend loses points.

You do **not** need a database for a 30-second demo. You do need one for any of the three reasons above. That is the honest answer.

---

## 3. What is Supabase, exactly?

Supabase is a **hosted PostgreSQL database** with a friendly dashboard and an automatically generated API.

Translate that sentence:

- **PostgreSQL (Postgres)** = a very popular, professional database program. Normally you would have to install it, configure it, secure it, and keep a server running. That is a lot of work.
- **Hosted** = Supabase runs it for you, in the cloud, for free (free tier, no credit card).
- **Automatically generated API** = the moment you create a table, Supabase gives you an internet address where your Flutter app can read/write rows. You do not write a backend server. You do not write endpoint code. Your Dart code says "insert this row" and Supabase handles the rest.

So the stack for your project is:

```mermaid
flowchart LR
    A["Flutter app<br/>(your main.dart)"] -- "HTTPS + API key" --> B["Supabase<br/>(hosted Postgres)"]
    B -- "rows as JSON" --> A
```

That is the whole architecture. No server of your own. No Docker. No installation.

### What Supabase is NOT

- It is not a package you install on your PC.
- It is not something you code from scratch.
- It does not replace Flutter. Your screens, buttons, and `setState` stay exactly as they are.

---

## 4. "Do I have to create the database?"

**Yes, but it is much smaller than it sounds.** You do not build a database engine. You:

1. Create a **free Supabase project** (a few clicks, ~2 minutes). This *is* your database.
2. Run **one SQL script** that creates the `shopping_items` table (copy-paste, one click).
3. Copy **two strings** (the project URL and the publishable key) into the Flutter code.

Total manual work: about 5 minutes. No table-by-table clicking is needed; the SQL creates everything.

---

## 5. Do this now: the 5-minute checklist

Follow these in order. Do not skip.

### Step 1: create the account and project

1. Open <https://supabase.com> and sign in (GitHub or email).
2. Click **New project**.
3. Fill in:
   - **Name**: `flt11-shopping` (anything).
   - **Database password**: something strong; save it somewhere. (You will not need it for this app, but keep it.)
   - **Region**: the closest to you, e.g. `eu-west-3` (Paris) or `eu-central-1` (Frankfurt).
4. Click **Create new project** and wait ~1 minute for provisioning.

### Step 2: create the table with SQL

1. In the left sidebar, open **SQL Editor**.
2. Click **New query**.
3. Paste **exactly** this, then click **Run**:

```sql
-- The table that mirrors your ShoppingItem class
create table if not exists public.shopping_items (
  id          bigint generated by default as identity primary key,
  name        text    not null,
  category    text    not null default 'Autre',
  quantity    integer not null default 1 check (quantity > 0),
  is_bought   boolean not null default false,
  created_at  timestamptz not null default now()
);

-- Supabase requires Row Level Security on exposed tables
alter table public.shopping_items enable row level security;

-- Allow the public "anon" key to read/write (fine for a class project)
create policy "tp_select" on public.shopping_items
  for select to anon, authenticated using (true);

create policy "tp_insert" on public.shopping_items
  for insert to anon, authenticated with check (true);

create policy "tp_update" on public.shopping_items
  for update to anon, authenticated using (true) with check (true);

create policy "tp_delete" on public.shopping_items
  for delete to anon, authenticated using (true);
```

You should see "Success. No rows returned". That is correct.

> **What is that RLS stuff?** Supabase exposes every table on the internet through an API. Row Level Security is the bouncer at the door: it decides which rows the public key is allowed to touch. The four `create policy` lines say "let the public key do everything". That is fine for a TP demo, **not** for a real product. The number one beginner error is forgetting these policies and then seeing `403` or an empty list even though the table has rows.

### Step 3: check the table exists

1. Sidebar > **Table Editor**.
2. You should see `shopping_items`. Click it.
3. Optionally click **Insert row** and add: name `Lait`, category `Alimentaire`, quantity `2`, is_bought `false`.

If the row appears, your database is ready.

### Step 4: copy the two strings

1. Sidebar > **Project Settings** (gear) > **API**.
2. Copy:
   - **Project URL**: looks like `https://abcdefghijk.supabase.co`
   - **publishable key**: a long string, either `sb_publishable_...` or (older dashboards) the **anon public** key starting with `eyJ...`.
3. Do **not** copy the **secret** key (older name: `service_role`). That one bypasses security and must never be inside a mobile app.

---

## 6. What I need from you

To wire Supabase into `lib/main.dart`, I need these two values from Step 4:

```text
SUPABASE_URL = https://<your-project>.supabase.co
SUPABASE_KEY = <your publishable / anon public key>
```

The publishable key is designed to be public (it ships inside the app), so it is safe to share with me. **Never** send the secret / service_role key.

Two ways to proceed:

- **Option A (recommended, fastest):** you do Steps 1-4 above, then send me the URL and publishable key. I edit `main.dart`, you run the app, done.
- **Option B (you do it yourself):** open `SUPABASE_FLT11.md`, copy the full `main.dart` from section 7, paste your two values at the top, replace `lib/main.dart`, run the app.

Either way, the Flutter UI does not change. Only the data layer.

---

## 7. What changes in the code (small, honest before/after)

Your current code has 4 places that touch the list. Each one gains a Supabase call:

| Action today (RAM only) | With Supabase |
|---|---|
| `items = [...]` hardcoded | `items = []`, filled by `loadItems()` in `initState` |
| FloatingActionButton: `items.add(newItem)` | `await supabase.from('shopping_items').insert(...)` then reload |
| `onTap`: `item.isBought = !item.isBought` | also `await supabase...update({'is_bought': ...}).eq('id', item.id)` |
| delete: `items.remove(item)` | also `await supabase...delete().eq('id', item.id)` |
| "clear bought" | `await supabase...delete().eq('is_bought', true)` |

And `ShoppingItem` gains:

- an `id` field (nullable, `null` before the row exists in the DB);
- `ShoppingItem.fromMap(...)` to turn a DB row into a Dart object;
- `toInsertMap()` to turn a Dart object into a DB row.

And `main()` becomes async:

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabaseKey,
  );
  runApp(const MyApp());
}
```

The package is already in your `pubspec.yaml` (`supabase_flutter: ^2.18.4`), so no new dependency is needed.

---

## 8. Common beginner traps (read before panicking)

| Symptom | Cause | Fix |
|---|---|---|
| Empty list, but rows exist in Table Editor | RLS policies missing | re-run the 4 `create policy` lines |
| `401` / `Invalid API key` | wrong key, or trailing space | recopy from Settings > API |
| `relation "shopping_items" does not exist` | SQL did not run, or wrong schema | use `public.shopping_items`, re-run SQL |
| `SocketException` / `Failed host lookup` | no internet / wrong URL | check network and URL |
| App still shows the old 3 items | you edited the wrong file or hot-reloaded | full restart of the app (hot reload does not re-run `main()`) |
| Android release APK cannot reach the network | INTERNET permission missing | add `<uses-permission android:name="android.permission.INTERNET" />` inside `<manifest>` in `android/app/src/main/AndroidManifest.xml` |
| `anonKey` deprecation warning | package renamed the parameter | use `publishableKey:`, same value |

Full troubleshooting and the complete code live in `SUPABASE_FLT11.md`.

---

## 9. How to prove it works (for your report / demo)

1. Run the app. The row(s) from the Table Editor appear.
2. Add `Pain`, quantity 3. Refresh the Table Editor: a new row with a generated `id`.
3. Tap `Pain` to check it: `is_bought` becomes `true` in the Table Editor.
4. Close the app completely and reopen: the list is still there. **This is the demo.**
5. Delete a row in the app: it disappears from the Table Editor.
6. Screenshot the Table Editor before and after. Cleanest possible proof.

---

## TL;DR

- A database = a notebook that survives app restarts and can be shared across phones. A shopping list needs one for persistence, sharing, and your course requirement.
- Supabase = a free hosted Postgres with an auto-generated API. You do not install or code a server.
- Yes, **you** create it: sign up, new project, run one SQL script, copy the URL + publishable key.
- Then either send me those two strings and I wire `main.dart`, or follow `SUPABASE_FLT11.md` yourself.
