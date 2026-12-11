# Cahier des charges — Mini-projet Flutter

## 1. Informations générales
- **Titre du projet :** Ma Liste de Courses (Flutter + Supabase)
- **Membres du groupe :** Wissem Chtiba
- **Responsable du groupe :** Wissem Chtiba

## 2. Présentation du projet

### 2.1 Description générale
Application mobile de gestion d'une liste de courses : ajouter des articles (nom, catégorie, quantité), les cocher une fois achetés, les supprimer, filtrer par catégorie et consulter un résumé. Les données sont stockées dans une base PostgreSQL hébergée sur Supabase.

### 2.2 Problématique
Les listes papier se perdent et ne sont pas partagées. Une liste numérique persistante et accessible depuis plusieurs appareils évite les oublis et les doublons d'achat.

### 2.3 Objectifs
- Permettre la création et la gestion complète d'une liste de courses (CRUD).
- Conserver les données après fermeture de l'application (persistance).
- Offrir un filtrage par catégorie et un résumé des achats.
- Fournir une interface simple, réactive et sans authentification (liste unique partagée).

## 3. Utilisateurs cibles

| Utilisateur / type | Rôle ou besoins |
|---|---|
| Utilisateur (famille, colocataires) | Gérer la liste : ajouter, cocher, supprimer, consulter le résumé |

## 4. Fonctionnalités principales

| N° | Fonctionnalité | Description |
|---|---|---|
| 1 | Consultation de la liste | Chargement des articles depuis Supabase au démarrage |
| 2 | Ajout d'un article | Formulaire nom / quantité / catégorie avec validation |
| 3 | Cocher / décocher | Marquage « acheté » avec mise à jour optimiste |
| 4 | Suppression | Suppression d'un article ou de tous les articles achetés |
| 5 | Filtrage et résumé | Filtre par catégorie, compteurs et écran de résumé |
| 6 | Actualisation | Bouton recharger et geste « tirer pour rafraîchir » |

## 5. Interfaces et écrans prévus

| N° | Nom de l'écran | Description |
|---|---|---|
| 1 | Accueil (`HomePage`) | Liste des articles, carte résumé, filtres par catégorie, bouton + |
| 2 | Ajout (`AddItemPage`) | Formulaire : nom, quantité, catégorie, avec validation |
| 3 | Résumé (`SummaryPage`) | Total, achetés, restants ; suppression des articles achetés |

## 6. Données à gérer

| Donnée | Description |
|---|---|
| `id` | Identifiant unique généré par la base |
| `name` | Nom de l'article (texte obligatoire) |
| `category` | Catégorie : Alimentaire, Hygiène, Autre |
| `quantity` | Quantité entière strictement positive |
| `is_bought` | Booléen : article acheté ou non |
| `created_at` | Date de création (automatique) |

## 7. Technologies et outils envisagés
- **Langage / framework :** Dart / Flutter (Material)
- **Stockage des données :** Supabase (PostgreSQL hébergé, API auto-générée)
- **Autres outils :** SDK `supabase_flutter`, Git / GitHub

## 8. Organisation du travail

| Membre | Responsabilités / tâches |
|---|---|
| Wissem Chtiba | Conception, développement Flutter, intégration Supabase, tests, documentation |

## 9. Planning prévisionnel

| Étape | Travail à réaliser | Date prévue |
|---|---|---|
| 1 | Analyse et conception | 2026-12-01 |
| 2 | Développement des interfaces | 2026-12-03 |
| 3 | Développement des fonctionnalités | 2026-12-05 |
| 4 | Tests et corrections | 2026-12-08 |
| 5 | Finalisation du projet | 2026-12-10 |

## 10. Résultat attendu
Application Flutter fonctionnelle avec trois écrans, CRUD complet persisté dans Supabase, filtrage par catégorie, résumé des achats et actualisation des données.
