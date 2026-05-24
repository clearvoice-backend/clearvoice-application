# ClearVoice - Application Flutter

Application mobile de transformation vocale pour personnes atteintes de dysarthrie.

## 🎨 Design

- **Palette de couleurs** :
  - Background profond : `#0B132B`
  - Surface glassmorphism : `#1C2541` avec backdrop blur
  - Accent Cyan IA : `#00F0FF`
  - Accent Vert succès : `#00FFAA`
  - Warning Corail : `#FF6B6B`
  - Texte principal : `#FFFFFF`
  - Texte secondaire : `#A6B1D6`

## 📱 Écrans

1. **Dashboard** - Écran d'accueil avec jauge d'intelligibilité vocale
2. **Conversion Vocale** - Comparaison voix originale vs clarifiée
3. **Entraînement Vocal** - Exercices de rééducation guidés par IA
4. **Synthèse TTS** - Génération de voix personnalisée
5. **Profil** - Statistiques, récompenses et paramètres

## 🚀 Installation

### 1. Créer un nouveau projet Flutter

```bash
flutter create clearvoice
cd clearvoice
```

### 2. Copier les fichiers

Copiez tous les fichiers de `flutter_code/` dans votre projet :

```
clearvoice/
├── lib/
│   ├── main.dart
│   ├── screens/
│   │   ├── dashboard.dart
│   │   ├── voice_conversion.dart
│   │   ├── vocal_training.dart
│   │   ├── tts_synthesis.dart
│   │   └── profile.dart
│   └── widgets/
│       └── glass_card.dart
└── pubspec.yaml
```

### 3. Installer les dépendances

```bash
flutter pub get
```

### 4. Lancer l'application

```bash
# Pour Android
flutter run

# Pour iOS (nécessite un Mac)
flutter run -d ios
```

## 🛠️ Dépendances principales

- **Flutter SDK** : ^3.0.0
- UI native Flutter (Material Design 3)
- Animations intégrées

## 📝 Structure du code

### `main.dart`
Point d'entrée de l'application avec navigation par onglets.

### `widgets/glass_card.dart`
Composant réutilisable pour les cartes avec effet glassmorphism (backdrop blur).

### Écrans (`screens/`)
Chaque écran est un widget Flutter indépendant avec ses animations et logique.

## 🎯 Fonctionnalités UI

✅ Design dark glassmorphism  
✅ Navigation bottom bar avec 5 onglets  
✅ Animations fluides (pulse, barres spectrogramme, graphiques)  
✅ Jauge circulaire de progression  
✅ Cartes glassmorphism avec backdrop filter  
✅ Gradients cyan/vert pour l'IA  
✅ Interface optimisée mobile  

## 🔧 Personnalisation

### Changer les couleurs

Modifiez les couleurs dans chaque fichier (format `Color(0xFFRRGGBB)`) :

```dart
const Color cvBgDeep = Color(0xFF0B132B);
const Color cvCyan = Color(0xFF00F0FF);
const Color cvGreen = Color(0xFF00FFAA);
```

### Ajouter la police Inter

1. Téléchargez la police Inter : https://fonts.google.com/specimen/Inter
2. Créez un dossier `fonts/` à la racine
3. Décommentez la section `fonts:` dans `pubspec.yaml`
4. Ajoutez les fichiers `.ttf`

## 📱 Build pour production

### Android (APK)

```bash
flutter build apk --release
```

Le fichier APK sera dans `build/app/outputs/flutter-apk/app-release.apk`

### Android (App Bundle - Google Play)

```bash
flutter build appbundle --release
```

### iOS (nécessite un Mac + compte développeur Apple)

```bash
flutter build ios --release
```

## 🎨 Améliorations futures

- Intégration API IA pour conversion vocale réelle
- Enregistrement audio avec plugin `record`
- Lecture audio avec `audioplayers`
- Stockage local avec `shared_preferences` ou `hive`
- Animations avancées avec `flutter_animate`
- Graphiques interactifs avec `fl_chart`

## 📄 Licence

Projet éducatif - ClearVoice MVP

---

**Développé avec Flutter 💙**
