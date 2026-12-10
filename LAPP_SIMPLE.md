# The app explained like you're 12 (no jargon)

## 0. First, the important part: I did NOT touch your code

I only wrote `EXPLICATION_CODE.md` (a text file to study). `lib/main.dart` is exactly the same as before.
The Supabase database was **already in your code** when I opened it (lines 8-18). I did not add it.

So: no new login, no new feature, nothing changed. Just a document.

---

## 1. Is there a login? NO. There is none.

Your app has **zero login**. No username, no password, no sign-up screen.

You are confusing two different things:

| Thing | Question it answers | In your app? |
|---|---|---|
| **Login / authentication** | *WHO is this user?* | ❌ NO |
| **Database** | *WHERE do we keep the data?* | ✅ YES (Supabase) |

A shopping list does **not** need a login to work. It needs a **place to store the list**.
That place is Supabase. The app proves "I am allowed to use the database" with an **API key**, not with a user account.

Think of it like this:

- A login = a badge with **your name**.
- The API key = the **key of the building**. Everybody using the app holds the same key. No names involved.

---

## 2. What is Supabase, in one picture

Supabase = **a Google Sheet on the internet** + a machine that lets the app read/write it.

```
┌──────────────────────┐        internet        ┌────────────────────────────┐
│   YOUR PHONE         │  ───────────────────▶  │   SUPABASE (the cloud)     │
│                      │                        │                            │
│   Flutter app        │  "give me the rows"    │   Table: shopping_items    │
│   (main.dart)        │  ◀───────────────────  │   ┌────┬──────┬───────┐    │
│                      │       rows (JSON)      │   │ id │ name │ bought│    │
│   shows the list     │                        │   ├────┼──────┼───────┤    │
└──────────────────────┘                        │   │ 1  │ Lait │ false │    │
                                                │   │ 2  │ Pain │ true  │    │
                                                │   └────┴──────┴───────┘    │
                                                └────────────────────────────┘
```

The app **does not keep the list inside the phone**. It asks Supabase every time.
That is why the list survives when you close the app: the data was never in the phone, it was on the server.

---

## 3. What does "shared" mean? (this is the part you didn't get)

"Shared" does **NOT** mean "shared between accounts". There are no accounts.

It means: **there is ONE table, and every phone that runs this app reads the same table.**

- You open the app on **your phone** → you see the table.
- Your friend opens the **same app** on **their phone** → they see the **same table**.
- You add "Milk" → your friend taps refresh → "Milk" appears on their phone.

There is no "my list" and "your list". There is only **the list**. Globally. For everybody.

Analogy: it's like a **whiteboard in the kitchen**, not a private notebook each person carries.
Anyone who walks into the kitchen sees the same whiteboard and can write on it.

⚠️ And since there is no login, this means: **anyone who has the app can read and change the list.**
For a class project, that's fine. For a real app, you would add a login (see section 7).

---

## 4. The whole app, step by step

### When the app starts

1. `main()` connects to Supabase (with the URL + key).
2. `HomePage` appears and immediately calls `chargerItems()`.
3. `chargerItems()` asks Supabase: *"SELECT * FROM shopping_items"*.
4. Supabase sends back all rows → the app turns them into `ShoppingItem` objects → `setState` draws the list.

**Result: the phone now shows what is stored in the cloud.**

### When you add an item (the + button)

1. `AddItemPage` opens (a form: name, quantity, category).
2. You press "Ajouter". The form does **not** save anything. It just returns a `ShoppingItem` object to `HomePage`.
3. `HomePage` sends *"INSERT INTO shopping_items ..."* to Supabase.
4. Supabase saves the row and gives it an `id` (1, 2, 3...).
5. The app reloads the list (`chargerItems()`) so it gets that new `id`.
6. The item appears on screen.

### When you tap an item (check / uncheck)

1. The screen changes **immediately** (the box becomes green) → you don't wait.
2. In the background the app sends *"UPDATE ... SET is_bought = true WHERE id = 5"*.
3. If the internet fails → the app **puts the box back** and shows an error. Nothing is lost.

### When you press the trash icon (delete)

1. The app sends *"DELETE FROM shopping_items WHERE id = 5"*.
2. Supabase deletes the row.
3. The app removes the item from the screen.

### When you open the pie-chart icon (summary)

1. `SummaryPage` shows: total items, bought items, remaining items.
2. If you press "Supprimer les articles achetés":
   - the app sends *"DELETE FROM shopping_items WHERE is_bought = true"* (several rows at once),
   - then reloads the list.

---

## 5. Where is the data, exactly?

In a **table** called `shopping_items`, hosted by Supabase. Each row looks like this:

| id | name | category | quantity | is_bought |
|----|------|----------|----------|-----------|
| 1 | Lait | Alimentaire | 2 | false |
| 2 | Pain | Alimentaire | 1 | true |

You can see this table yourself:
**supabase.com → your project → Table Editor → shopping_items**

Every time you add/check/delete something in the app, this table changes. **That's the proof it works.**

---

## 6. So what happens if two phones use it?

Both phones point to the same table (same URL + same key inside the app).
So:

- One phone adds "Eggs" → the row is saved once, in the cloud.
- The other phone taps refresh (or pulls the list down) → it downloads the same row → "Eggs" appears.

That's the "shared list". Not through accounts. Through **the same global table**.
(If you wanted live updates without tapping refresh, you'd add Supabase "realtime". Not done here.)

---

## 7. "But a real app must have a login, right?"

For a real shopping list used by a family: **yes, usually.**
For your school project: **no, it's not required.**

Here's what a login would add:

| Without login (your app today) | With login |
|---|---|
| Everybody sees the same list | Each user sees their own list |
| Anyone with the app can edit | Only the owner can edit |
| Simpler code | + auth screens, + user table, + stricter SQL rules |

If your teacher asks "where is the login?", the honest answer is:

> "The app doesn't need user accounts because the list is a single global table. I use a public API key protected by row-level security policies. To make it multi-user, I would add Supabase Auth and store a `user_id` in each row, then restrict policies to `auth.uid() = user_id`."

That answer shows you understand *why*, which is what matters.

---

## 8. The 30-second version (memorize this)

> "It's a shopping list app in Flutter. There is **no login**. The list is stored in a **PostgreSQL table on Supabase** (a database in the cloud) and the app connects to it with a **public API key**. When the app opens it downloads the table; when I add, check or delete an item, it sends an `INSERT`, `UPDATE` or `DELETE` to that table. Since every phone uses the same table, the list is **shared**: one list, visible and editable from any device running the app."
