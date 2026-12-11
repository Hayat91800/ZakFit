# ZakFitAPI

API REST de l'application ZakFit (suivi de la nutrition et de l'activité physique), construite avec Vapor, Fluent et MySQL.

## Fonctionnalités

- Inscription, connexion et authentification par JWT (mots de passe hachés avec Bcrypt)
- Profil utilisateur : informations, préférences alimentaires, changement de mot de passe, suppression du compte
- Objectifs : objectif calorique (automatique ou personnalisé) et objectifs d'activité ; l'objectif courant est le plus récent
- Aliments : catalogue commun et aliments personnalisés
- Repas : plusieurs aliments par repas, totaux nutritionnels calculés par l'API
- Activités physiques : types, durée, calories brûlées
- Notifications créées automatiquement (inscription, objectif, activité) et rappels paramétrables
- Sécurité : CORS, limitation de débit (Gatekeeper), isolation des données par utilisateur

## Architecture

```
Sources/ZakFitAPI/
├── Controllers/   routes REST (un contrôleur par ressource)
├── DTOs/          objets d'entrée / sortie, un dossier par entité
├── Errors/        erreurs métier
├── JWT/           payload du jeton
├── Middleware/    authentification JWT
├── Migrations/    une migration par table du MPD, plus le jeu de données de référence
├── Models/        modèles Fluent (+ Enums/)
├── configure.swift, routes.swift, Secrets.swift, entrypoint.swift
Postman/           collections de test et de données fictives
Public/            fichiers statiques
Tests/             tests unitaires XCTVapor
```

L'accès aux données passe par Fluent, sauf les routes `/statistiques` qui utilisent des requêtes SQL écrites en dur (voir plus bas).

## Démarrage

1. Créer la base MySQL `zakfit`.
2. Copier `.env.example` en `.env` et renseigner les valeurs (dont `JWT_SECRET`, obligatoire).
3. Ouvrir `Package.swift` dans Xcode, ou lancer :

```bash
swift run
```

Au démarrage, les migrations créent les tables et insèrent les données de référence (types d'activité, préférences alimentaires, catalogue d'aliments). L'API écoute sur `http://127.0.0.1:8080`.

## Base de données

Le script SQL du projet est `Database/zakfit.sql`. Il crée une base `zakfit_script` avec les 11 tables du MPD, les clés étrangères et des données fictives (compte de démonstration `camille.durand@email.fr`, catalogue d'aliments, repas, activités, objectifs, notifications et rappels), puis propose des exemples de requêtes.

```bash
mysql -u root < Database/zakfit.sql
```

L'API crée elle-même son schéma au démarrage grâce aux migrations Fluent.

## Variables d'environnement

| Variable | Rôle |
| --- | --- |
| `JWT_SECRET` | Clé de signature des jetons. Obligatoire : sans elle, l'API ne démarre pas |
| `DATABASE_HOST`, `DATABASE_PORT`, `DATABASE_USERNAME`, `DATABASE_PASSWORD`, `DATABASE_NAME` | Connexion MySQL |
| `RATE_LIMIT` | Requêtes par minute et par client (100 par défaut ; mettre 1000 en local pour lancer les collections Postman) |

## Routes

Toutes les routes, sauf l'inscription et la connexion, exigent l'en-tête `Authorization: Bearer <jeton>`. Le jeton est valable 72 heures. Chaque utilisateur ne voit et ne modifie que ses propres données.

| Méthode | Route | Rôle |
| --- | --- | --- |
| POST | `/auth/inscription` | Créer un compte, renvoie le jeton |
| POST | `/auth/connexion` | Se connecter, renvoie le jeton |
| GET | `/preferences` | Préférences alimentaires disponibles |
| GET | `/types-activite` | Types d'activité disponibles |
| GET | `/profil` | Consulter son profil |
| PUT | `/profil` | Modifier son profil |
| PATCH | `/profil/mot-de-passe` | Changer son mot de passe |
| DELETE | `/profil` | Supprimer son compte et ses données |
| GET | `/objectifs` | Historique des objectifs |
| GET | `/objectifs/courant` | Objectif courant (le plus récent) |
| POST | `/objectifs` | Créer un nouvel objectif |
| GET | `/aliments` | Rechercher des aliments (catalogue et aliments personnels) |
| POST | `/aliments` | Créer un aliment personnalisé |
| DELETE | `/aliments/:alimentID` | Supprimer un aliment personnalisé |
| GET | `/repas` | Lister ses repas |
| POST | `/repas` | Enregistrer un repas et ses lignes |
| GET | `/repas/:repasID` | Détail d'un repas |
| DELETE | `/repas/:repasID` | Supprimer un repas |
| DELETE | `/repas/:repasID/lignes/:alimentID` | Retirer un aliment d'un repas |
| GET | `/activites` | Lister ses activités |
| POST | `/activites` | Enregistrer une activité |
| GET | `/activites/:activiteID` | Détail d'une activité |
| PUT | `/activites/:activiteID` | Modifier une activité |
| DELETE | `/activites/:activiteID` | Supprimer une activité |
| GET | `/notifications` | Lister ses notifications |
| PATCH | `/notifications/:notificationID` | Marquer une notification comme lue |
| GET | `/rappels` | Lister ses rappels |
| PUT | `/rappels/:rappelID` | Modifier un rappel |
| GET | `/statistiques/repas?date=` | Bilan nutritionnel d'une journée (totaux et détail par type de repas) |
| GET | `/statistiques/activites?debut=&fin=` | Séances, minutes et calories brûlées par type d'activité |
| GET | `/statistiques/aliments?debut=&fin=` | Les 5 aliments les plus consommés sur une période |

Les erreurs sont renvoyées au format `{ "error": true, "reason": "message" }` avec le code HTTP adapté (400 données invalides, 401 non authentifié, 404 introuvable, 409 e-mail déjà utilisé).

## Requêtes SQL en dur

Le contrôleur `StatistiquesController` exécute trois requêtes SQL écrites à la main avec SQLKit (`req.db as? any SQLDatabase`, puis `sql.raw(...)`), pour calculer des totaux directement dans la base :

1. Bilan d'une journée : `SUM` des calories et des macronutriments des repas, avec `GROUP BY type_repas`.
2. Bilan des activités : `COUNT` et `SUM` par type d'activité, avec une jointure `INNER JOIN` entre `activite` et `type_activite`.
3. Aliments les plus consommés : jointure de `ligne_repas`, `repas` et `aliment`, `GROUP BY`, `ORDER BY` et `LIMIT 5`.

Les valeurs (identifiant de l'utilisateur, dates) sont toujours passées avec `\(bind:)` : elles sont envoyées séparément de la requête, ce qui évite les injections SQL. L'identifiant de l'utilisateur vient du jeton JWT.

## Tests

### Tests unitaires (XCTVapor)

Dans Xcode : `Cmd + U`, ou en terminal :

```bash
swift test
```

Chaque test s'exécute sur une base SQLite en mémoire, créée à neuf puis détruite : aucune base MySQL n'est nécessaire et les tests ne s'influencent pas entre eux.

### Collections Postman

Lancer l'API (avec `RATE_LIMIT=1000`), puis exécuter avec le Runner de Postman :

- `ZakFit_API.postman_collection.json` : tests de toutes les routes (191 tests)
- `ZakFit_Donnees_Fictives.postman_collection.json` : crée le compte de démonstration `camille.durand@email.fr` avec 14 jours de repas et d'activités
- `ZakFit_Utilitaires.postman_collection.json` : requêtes à envoyer une par une (compte vide pour tester l'onboarding, suppression des comptes de test)
