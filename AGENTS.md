# Contexte du projet : SamaNatt (Frontend Flutter)

Application mobile de gestion de tontines (« Teranga ») connectée à un backend REST **Spring Boot + MySQL** (`http://localhost:8080/api`).

## 1. Architecture existante (ne pas casser)
- `lib/theme/app_colors.dart` : palette officielle (`tealProfond`, `tealTeranga`, `orSoleil`, `terreCuite`, `darkCard`, etc.).
- `lib/theme/app_sizes.dart` : espacements, tailles de polices et rayons (`paddingL`, `radiusM`, `buttonHeight`, etc.).
- `lib/models/` : `Tontine`, `Participation`, `Cotisation` (et `Utilisateur` si existant).
- `lib/services/api_service.dart` : appels HTTP centralisés vers Spring Boot.
- `lib/providers/tontine_provider.dart` : gestion d'état (`ChangeNotifier`), mode clair/sombre (`isDarkMode`), et formatage FCFA.
- `lib/screens/` : `home_screen.dart`, `tontine_detail_screen.dart`, `create_tontine_screen.dart`.
- `lib/widgets/` : `beneficiaire_banner.dart`, `cotisation_tile.dart`, `membre_item_card.dart`, `roulette_tirage_dialog.dart`, `ordre_passage_tab.dart`.

## 2. Règles strictes de modularité (à respecter à la lettre)
- **1 fichier = 1 widget** : interdiction absolue de mettre plusieurs classes de widgets (publiques ou privées) dans un même fichier `.dart`.
- **Aucune grosse méthode helper** : interdiction d'écrire des méthodes `Widget _build...()` de plus de 25 lignes dans un écran. Extrais chaque bloc visuel dans un fichier dédié.
- **Organisation des composants** :
  - `lib/widgets/common/` : composants réutilisables partout (champs texte, boutons principaux, bannières, états vides).
  - `lib/widgets/<nom_ecran>/` : composants spécifiques à un écran donné (ex: `lib/widgets/auth/`).
- **Rôle des écrans (`lib/screens/`)** : un écran ne doit contenir que l'assemblage des widgets et la liaison avec `TontineProvider` (max ~150 lignes).

## 3. Contraintes techniques et visuelles
- Utilise **exclusivement** `AppColors` et `AppSizes` (aucune couleur hexadécimale ou taille en dur dans les nouveaux widgets).
- Supporte obligatoirement le mode clair et le mode sombre (`provider.isDarkMode`).
- Respecte exactement les noms de champs JSON attendus par le backend Spring Boot (vérifie les DTOs Java avant toute requête).
