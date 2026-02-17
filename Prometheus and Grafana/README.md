# 📝 Application CRUD Todo

Une application de gestion de tâches complète avec **MongoDB**, **Express**, **Vue.js** et **Node.js**.

## 🏗️ Architecture

```
├── backend/          # API REST avec Express + Mongoose
│   ├── models/       # Modèles MongoDB
│   ├── server.js     # Point d'entrée serveur
│   └── package.json
│
└── frontend/         # Application Vue.js avec Vite
    ├── src/
    │   ├── App.vue   # Composant principal
    │   └── main.js   # Point d'entrée
    └── package.json
```

## ✨ Fonctionnalités

- ✅ **CRUD complet** : Créer, Lire, Mettre à jour, Supprimer des tâches
- 🎯 **Priorités** : Basse, Moyenne, Haute
- 📅 **Dates d'échéance** : Avec affichage formaté
- ☑️ **Statut** : Marquer les tâches comme terminées
- 🎨 **Interface moderne** : Design responsive avec animations
- 💾 **MongoDB** : Base de données NoSQL

## 🚀 Lancement rapide

### Option 1 : Avec Docker Compose (recommandé)

```bash
# Lancer MongoDB et l'application
docker-compose up -d

# Installer les dépendances backend
cd backend
npm install

# Installer les dépendances frontend
cd ../frontend
npm install

# Lancer le backend (terminal 1)
cd backend
npm run dev

# Lancer le frontend (terminal 2)
cd frontend
npm run dev
```

### Option 2 : Installation manuelle

#### 1. Démarrer MongoDB

```bash
# Avec Docker
docker run -d -p 27017:27017 --name mongodb mongo:latest

# Ou MongoDB local
mongod
```

#### 2. Backend

```bash
cd backend
npm install
cp .env.example .env
npm run dev
```

Le backend sera accessible sur `http://localhost:5000`

#### 3. Frontend

```bash
cd frontend
npm install
npm run dev
```

Le frontend sera accessible sur `http://localhost:3000`

## 📡 API Endpoints

| Méthode | Endpoint | Description |
|---------|----------|-------------|
| GET | `/api/todos` | Récupérer toutes les tâches |
| GET | `/api/todos/:id` | Récupérer une tâche |
| POST | `/api/todos` | Créer une tâche |
| PUT | `/api/todos/:id` | Mettre à jour une tâche |
| PATCH | `/api/todos/:id/toggle` | Basculer le statut |
| DELETE | `/api/todos/:id` | Supprimer une tâche |

## 📦 Schéma de données

```javascript
{
  title: String,        // Requis, max 200 caractères
  description: String,  // Optionnel, max 1000 caractères
  completed: Boolean,   // false par défaut
  dueDate: Date,        // Optionnel
  priority: String,     // 'low', 'medium', 'high' (défaut: 'medium')
  timestamps: true      // createdAt, updatedAt
}
```

## 🛠️ Technologies

### Backend
- **Node.js** - Runtime JavaScript
- **Express** - Framework web
- **Mongoose** - ODM MongoDB
- **CORS** - Gestion des origines

### Frontend
- **Vue.js 3** - Framework JavaScript
- **Vite** - Build tool rapide
- **Axios** - Client HTTP

## 📝 Exemple d'utilisation

1. **Créer une tâche**
   - Titre : "Finir le projet"
   - Description : "Implémenter toutes les fonctionnalités CRUD"
   - Priorité : Haute
   - Date : 2024-12-31

2. **Marquer comme terminée**
   - Cocher la case

3. **Modifier**
   - Cliquer sur "Modifier"
   - Changer la priorité ou la description
   - Sauvegarder

4. **Supprimer**
   - Cliquer sur "Supprimer"
   - Confirmer

## 🔧 Développement

```bash
# Backend
cd backend
npm run dev      # Avec nodemon
npm start        # Production

# Frontend
cd frontend
npm run dev      # Développement
npm run build    # Production
npm run preview  # Prévisualiser le build
```

## 📦 Structure du projet

```
.
├── backend/
│   ├── models/
│   │   └── Todo.js          # Schéma Mongoose
│   ├── server.js            # API Express
│   ├── package.json
│   ├── .env.example
│   └── .gitignore
│
├── frontend/
│   ├── src/
│   │   ├── App.vue          # Composant principal
│   │   └── main.js          # Point d'entrée
│   ├── index.html
│   ├── vite.config.js
│   ├── package.json
│   └── .gitignore
│
├── docker-compose.yml
└── README.md
```

## 🎯 Prochaines améliorations possibles

- [ ] Authentification utilisateurs
- [ ] Filtrage et recherche
- [ ] Catégories/Tags
- [ ] Mode sombre
- [ ] Export JSON/CSV
- [ ] Tests unitaires
- [ ] Pagination

## 📄 Licence

MIT
