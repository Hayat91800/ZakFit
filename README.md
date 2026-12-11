# ZakFit

Application iOS de suivi de la nutrition et de l'activité physique : saisie des repas et des séances, objectifs, tableau de bord, historique et notifications. Les données sont centralisées dans une base MySQL, accessible par une API Vapor et protégée par JWT : un utilisateur retrouve son compte sur n'importe quel appareil.

- `api/` : API Vapor, Fluent, MySQL (voir `api/README.md`)
- `ios/` : application SwiftUI en architecture MVVM

## Application iOS

### Écrans

- Connexion, inscription et onboarding (profil, préférences alimentaires, objectif)
- Tableau de bord : calories du jour, activité, graphique de la semaine
- Repas : ajout par type de repas, recherche d'aliments, aliments personnalisés, détail nutritionnel
- Activités : ajout, filtres et tri
- Historique : vue semaine ou mois, consultation d'un jour précis
- Objectifs nutritionnels et d'activité
- Profil et notifications (liste, réglages des rappels)

### Organisation du code

```
ZakFit/
├── App/            point d'entrée, navigation racine et barre d'onglets
├── Core/           calcul des calories, validation, extensions
├── DesignSystem/   couleurs, typographie, composants réutilisables
├── Features/       un dossier par écran (vues et ViewModels)
├── Models/         modèles et énumérations
├── Networking/     client HTTP, configuration, jeton dans le Keychain
├── Services/       un service par ressource de l'API, derrière un protocole
└── Stores/         états partagés (session, journal, objectifs, notifications)
```

### Lancer l'application

1. Démarrer l'API (voir `api/README.md`).
2. Ouvrir `ios/ZakFit.xcodeproj` dans Xcode et choisir un simulateur iPhone.
3. Lancer avec `Cmd + R`. L'application contacte l'API sur `http://127.0.0.1:8080` (réglage dans `Networking/APIConfig.swift`).
4. Pour une démonstration avec des données, exécuter la collection Postman `ZakFit_Donnees_Fictives`, puis se connecter avec `camille.durand@email.fr`.
