# Séparation frontend préparée pour backend

Cette version garde les écrans Flutter dans `lib/screens`, mais les données statiques principales ne sont plus écrites directement dans les screens.

## Nouvelle organisation

```text
lib/
├── models/
│   ├── profile_models.dart
│   ├── history_models.dart
│   └── training_models.dart
├── data/
│   └── mock/
│       ├── mock_dashboard_data.dart
│       ├── mock_profile_data.dart
│       ├── mock_history_data.dart
│       ├── mock_training_data.dart
│       └── mock_tts_data.dart
├── screens/
└── widgets/
```

## Principe

- `screens/` : affichage UI seulement.
- `models/` : structure des données.
- `data/mock/` : données temporaires pour la démonstration.

## Quand le backend sera ajouté

Il suffira de remplacer les fichiers `mock_*` ou les valeurs mock par des appels API/Firebase.
Les écrans ne seront pas à refaire entièrement.
