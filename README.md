# CashControl 💰

Application Flutter de gestion des finances personnelles, connectée à Supabase.

## 🚀 Stack Technique

- **Frontend** : Flutter (Dart)
- **Backend / Base de données** : [Supabase](https://supabase.com) (PostgreSQL)
- **Schéma / Migrations** : [Prisma](https://prisma.io)
- **Design** : Custom Painter, Glassmorphism, Google Fonts (Outfit + Inter)

---

## 📁 Structure du Projet

```
CashControl/
├── frontend/              # Application Flutter
│   ├── lib/
│   │   ├── core/
│   │   │   ├── models/        # Modèles de données (User, Category, Income, etc.)
│   │   │   ├── services/      # Services Supabase (Auth, Budget, Expense, etc.)
│   │   │   └── theme/         # Thèmes (couleurs, typographies)
│   │   ├── features/
│   │   │   ├── auth/          # Connexion, Inscription, Mot de passe oublié
│   │   │   ├── dashboard/     # Tableau de bord avec graphiques
│   │   │   ├── transactions/  # Revenus & Dépenses
│   │   │   ├── budgets/       # Gestion des budgets périodiques
│   │   │   └── profile/       # Profil utilisateur & Notifications
│   │   └── shared/
│   │       └── widgets/       # Barre de navigation CustomPainter animée
│   └── assets/images/         # Logo cashcontrol.png
│
└── backend/               # Configuration Prisma
    ├── prisma/
    │   └── schema.prisma      # Schéma de la base de données
    ├── seed.sql               # Catégories par défaut
    └── seed.js                # Script de seeding Node.js
```

---

## ⚙️ Installation

### Prérequis
- [Flutter SDK](https://flutter.dev/docs/get-started/install) ≥ 3.22
- [Node.js](https://nodejs.org) ≥ 18
- Un projet [Supabase](https://supabase.com)

### 1. Base de données (Prisma + Supabase)

```bash
cd backend
cp .env.example .env
# Remplissez DATABASE_URL et DIRECT_URL dans .env
npm install
npx prisma db push
node seed.js
```

Puis exécutez les politiques RLS dans le SQL Editor Supabase :

```bash
# Copier le contenu de backend/supabase/rls_policies.sql
```

### 2. Application Flutter

```bash
cd frontend
flutter create .
flutter pub get
flutter pub run flutter_launcher_icons
flutter run
```

---

## ✨ Fonctionnalités

- 🔐 Authentification complète (Inscription, Connexion, Mot de passe oublié)
- 📊 Tableau de bord avec graphiques interactifs (fl_chart)
- 💸 Gestion des revenus et dépenses par catégorie
- 🎯 Budgets journaliers, hebdomadaires et mensuels avec jauges de progression
- 🔔 Système de notifications in-app
- 🌗 Mode sombre / clair
- 🎨 Navigation personnalisée avec CustomPainter et animations

---

## 📄 Licence

MIT
