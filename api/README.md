# ZakFitAPI

API REST de l'application ZakFit (suivi nutrition et activité), construite avec Vapor, Fluent et MySQL.

## Architecture

```
Sources/ZakFitAPI/
├── Controllers/   routes REST
├── DTOs/          objets d'entrée / sortie, un dossier par entité
├── Errors/        erreurs métier
├── JWT/           payload du jeton
├── Middleware/    authentification JWT
├── Migrations/    une migration par table du MPD
├── Models/        modèles Fluent (+ Enums/)
├── configure.swift, routes.swift, Secrets.swift, entrypoint.swift
Seeds/             scripts SQL de données fictives
Public/            fichiers statiques
Tests/
```

## Démarrage

1. Créer la base MySQL `zakfit`.
2. Copier `.env.example` en `.env` et renseigner les valeurs (dont `JWT_SECRET`).
3. Ouvrir `Package.swift` dans Xcode, ou lancer :

```bash
swift run
```

Les migrations (tables et données de référence) s'appliquent au démarrage.
