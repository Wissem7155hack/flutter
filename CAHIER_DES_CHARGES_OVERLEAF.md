# Cahier des charges — source LaTeX pour Overleaf

Copie tout le bloc ci-dessous dans un fichier `main.tex` sur Overleaf, puis compile avec **pdfLaTeX**. Aucun package exotique : rien à installer.

```latex
\documentclass[12pt,a4paper]{article}

% --- Encodage et langue ---
\usepackage[utf8]{inputenc}
\usepackage[T1]{fontenc}
\usepackage[french]{babel}

% --- Mise en page ---
\usepackage[margin=2.2cm]{geometry}
\usepackage{array}
\usepackage{tabularx}
\usepackage{enumitem}
\usepackage{parskip}
\usepackage[hidelinks]{hyperref}

\renewcommand{\arraystretch}{1.3}
\newcolumntype{L}{>{\raggedright\arraybackslash}X}

\title{\textbf{Cahier des charges}\\[0.3em]
\large Mini-projet de développement mobile -- Flutter\\[0.3em]
\Large Ma Liste de Courses}
\author{Wissem Chtiba}
\date{10 décembre 2026}

\begin{document}
\maketitle

% =====================================================================
\section{Informations générales}

\begin{tabularx}{\textwidth}{|>{\bfseries}l|L|}
\hline
Titre du projet        & Ma Liste de Courses (Flutter + Supabase) \\
\hline
Membres du groupe      & Wissem Chtiba \\
\hline
Responsable du groupe  & Wissem Chtiba \\
\hline
\end{tabularx}

% =====================================================================
\section{Présentation du projet}

\subsection{Description générale}
Application mobile de gestion d'une liste de courses : ajouter des articles
(nom, catégorie, quantité), les cocher une fois achetés, les supprimer,
filtrer par catégorie et consulter un résumé. Les données sont stockées dans
une base PostgreSQL hébergée sur Supabase.

\subsection{Problématique}
Les listes papier se perdent et ne sont pas partagées. Une liste numérique
persistante et accessible depuis plusieurs appareils évite les oublis et les
doublons d'achat.

\subsection{Objectifs}
\begin{itemize}[leftmargin=1.4em,itemsep=0.2em]
  \item Permettre la création et la gestion complète d'une liste de courses (CRUD).
  \item Conserver les données après fermeture de l'application (persistance).
  \item Offrir un filtrage par catégorie et un résumé des achats.
  \item Fournir une interface simple, réactive et sans authentification
        (liste unique partagée).
\end{itemize}

% =====================================================================
\section{Utilisateurs cibles}

\begin{tabularx}{\textwidth}{|>{\bfseries}l|L|}
\hline
Utilisateur / type & Rôle ou besoins \\
\hline
Utilisateur (famille, colocataires) & Gérer la liste : ajouter, cocher,
supprimer, consulter le résumé. \\
\hline
\end{tabularx}

% =====================================================================
\section{Fonctionnalités principales}

\begin{tabularx}{\textwidth}{|c|>{\bfseries}l|L|}
\hline
N° & Fonctionnalité & Description \\
\hline
1 & Consultation de la liste & Chargement des articles depuis Supabase au démarrage. \\
\hline
2 & Ajout d'un article & Formulaire nom / quantité / catégorie avec validation. \\
\hline
3 & Cocher / décocher & Marquage « acheté » avec mise à jour optimiste. \\
\hline
4 & Suppression & Suppression d'un article ou de tous les articles achetés. \\
\hline
5 & Filtrage et résumé & Filtre par catégorie, compteurs et écran de résumé. \\
\hline
6 & Actualisation & Bouton recharger et geste « tirer pour rafraîchir ». \\
\hline
\end{tabularx}

% =====================================================================
\section{Interfaces et écrans prévus}

\begin{tabularx}{\textwidth}{|c|>{\bfseries}l|L|}
\hline
N° & Nom de l'écran & Description \\
\hline
1 & Accueil (\texttt{HomePage}) & Liste des articles, carte résumé,
filtres par catégorie, bouton d'ajout. \\
\hline
2 & Ajout (\texttt{AddItemPage}) & Formulaire : nom, quantité, catégorie,
avec validation. \\
\hline
3 & Résumé (\texttt{SummaryPage}) & Total, achetés, restants ;
suppression des articles achetés. \\
\hline
\end{tabularx}

% =====================================================================
\section{Données à gérer}

\begin{tabularx}{\textwidth}{|>{\ttfamily}l|L|}
\hline
\normalfont\bfseries Donnée & Description \\
\hline
id         & Identifiant unique généré par la base. \\
\hline
name       & Nom de l'article (texte obligatoire). \\
\hline
category   & Catégorie : Alimentaire, Hygiène, Autre. \\
\hline
quantity   & Quantité entière strictement positive. \\
\hline
is\_bought & Booléen : article acheté ou non. \\
\hline
created\_at & Date de création (automatique). \\
\hline
\end{tabularx}

% =====================================================================
\section{Technologies et outils envisagés}

\begin{tabularx}{\textwidth}{|>{\bfseries}l|L|}
\hline
Langage / framework & Dart / Flutter (Material). \\
\hline
Stockage des données & Supabase (PostgreSQL hébergé, API auto-générée). \\
\hline
Autres outils & SDK \texttt{supabase\_flutter}, Git / GitHub. \\
\hline
\end{tabularx}

% =====================================================================
\section{Organisation du travail}

\begin{tabularx}{\textwidth}{|>{\bfseries}l|L|}
\hline
Membre & Responsabilités / tâches \\
\hline
Wissem Chtiba & Conception, développement Flutter, intégration Supabase,
tests, documentation. \\
\hline
\end{tabularx}

% =====================================================================
\section{Planning prévisionnel}

\begin{tabularx}{\textwidth}{|c|L|c|}
\hline
\textbf{Étape} & \textbf{Travail à réaliser} & \textbf{Date prévue} \\
\hline
1 & Analyse et conception          & 2026-12-01 \\
\hline
2 & Développement des interfaces   & 2026-12-03 \\
\hline
3 & Développement des fonctionnalités & 2026-12-05 \\
\hline
4 & Tests et corrections           & 2026-12-08 \\
\hline
5 & Finalisation du projet         & 2026-12-10 \\
\hline
\end{tabularx}

% =====================================================================
\section{Résultat attendu}

Application Flutter fonctionnelle avec trois écrans, CRUD complet persisté dans
Supabase, filtrage par catégorie, résumé des achats et actualisation des données.

\end{document}
```
