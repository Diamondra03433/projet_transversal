# MadaBus 2035 - Gestion Dynamique des Gares Routières Malagasy

Système complet de gestion des trajets, réservations, paiements et urgences pour les gares routières de Madagascar.

## 🚀 Stack Technique

- **Backend** : FastAPI (Python 3.11+) + MySQL 8.0
- **Frontend Web** : React 18 + Tailwind CSS + Vite
- **Frontend Mobile** : React Native (Expo)
- **Authentification** : JWT + OAuth2
- **Déploiement** : Docker + Nginx
- **Notifications** : Firebase FCM + SMS Orange Mada

## 📁 Structure du Projet

```
madabus2035/
├── backend/              # API FastAPI REST
├── frontend-web/         # Application web React
├── frontend-mobile/      # Application mobile Expo
├── database/             # Scripts SQL
├── nginx/                # Configuration Nginx
├── docker-compose.yml    # Orchestration des services
└── .env.example          # Variables d'environnement
```

## 🧠 Algorithmes Implémentés

### 1. **Trie** (Recherche destination)
- Auto-complétion des villes
- Recherche optimisée par préfixe

### 2. **Tas Binaire** (Équité chauffeurs)
- File d'attente équitable
- Rang de départ des bus

### 3. **Dijkstra** (Urgences)
- Trajet le plus rapide
- Routage intelligent

### 4. **Bin Packing** (Optimisation sièges)
- Réduction des places vides
- Placement optimal des passagers

### 5. **File Priorité** (Urgences)
- Multi-niveaux : Urgence > VIP > Ancienneté

## 🌟 Fonctionnalités Principales

### Passagers
- Recherche de trajets avec auto-complétion
- Réservation multi-classe (Standard, VIP, Premium)
- Paiement (MVola, Airtel Money, Cash)
- Billet numérique avec QR code
- Pointage H-1
- Signalement d'urgences

### Chauffeurs
- Visualisation du rang Heap
- Validation de la montée des passagers
- Signalement de pannes
- Libération de siège aux arrêts

### Administrateurs
- Dashboard temps réel
- Calcul du quorum de départ
- Optimisation des sièges (Bin Packing)
- Gestion des bus de secours
- Gestion des urgences

## 🎨 Design System

**Couleurs**
- Primary (CTA) : `#FF6B35` (Orange)
- Secondary (Header) : `#1B4332` (Vert foncé)
- Accent (VIP) : `#FFD700` (Or)
- Danger (Urgences) : `#E63946` (Rouge)
- Info (Actions) : `#00B4D8` (Bleu)
- Success (Confirmé) : `#3FB950` (Vert)

**Typography**
- Titres : Plus Jakarta Sans (600-800)
- Corps : DM Sans (400-500)
- Code : JetBrains Mono

## 🚀 Installation & Démarrage

### Prérequis
- Docker et Docker Compose
- Node.js 18+ (pour développement local)
- Python 3.11+ (pour backend)
- Xampp (avec MySQL)

### Installation

1. **Cloner le repository**
```bash
git clone <repo>
cd madabus2035
```

2. **Variables d'environnement**
```bash
cp .env.example .env
# Éditer .env avec vos paramètres
```

3. **Lancer avec Docker Compose**
```bash
docker-compose up -d
```

4. **Initialiser la base de données**
```bash
docker exec madabus-db mysql -u root -proot madabus < database/01_schema.sql
docker exec madabus-db mysql -u root -proot madabus < database/02_contraintes.sql
docker exec madabus-db mysql -u root -proot madabus < database/03_donnees_initiales.sql
```

5. **Accéder à l'application**
- Frontend Web : http://localhost
- API FastAPI : http://localhost:8000/api/v1
- Docs Swagger : http://localhost:8000/docs

### Développement Local

**Backend**
```bash
cd backend
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate
pip install -r requirements.txt
uvicorn app.main:app --reload
```

**Frontend Web**
```bash
cd frontend-web
npm install
npm run dev
```

**Frontend Mobile**
```bash
cd frontend-mobile
npm install
expo start
```

## 📊 Endpoints API

### Authentification
- `POST /auth/register` - Inscription passager
- `POST /auth/login` - Connexion

### Trajets
- `GET /trajets/rechercher?q=&date=` - Recherche avec Trie
- `GET /trajets/{id}` - Détails trajet

### Réservations
- `POST /reservations/creer` - Créer réservation + délai paiement
- `GET /reservations/mes-reservations` - Historique

### Paiements
- `POST /paiements/initier` - Initier paiement
- `GET /paiements/{id}/statut` - Vérifier statut

### Billets
- `GET /billets/{id}` - Billet + QR code
- `POST /billets/{id}/pointer` - Pointage H-1

### Urgences
- `POST /urgences/signaler` - Signaler urgence
- `PUT /urgences/{id}/valider` - Valider (Admin)

### Admin
- `GET /admin/dashboard` - Stats temps réel
- `GET /admin/quorum/{trajet_id}` - Calcul quorum
- `POST /admin/optimiser-sieges` - Bin Packing

## 📋 Phases de Développement

1. **Phase 1** : Base & Auth ✓
2. **Phase 2** : Algorithmes ✓
3. **Phase 3** : Parcours Passager ✓
4. **Phase 4** : Parcours Chauffeur ✓
5. **Phase 5** : Dashboard Admin ✓
6. **Phase 6** : Application Mobile ✓
7. **Phase 7** : Tests & Documentation

## 🤝 Contribution

Les contributions sont bienvenues. Veuillez créer une branche pour vos modifications.

## 📜 License

MIT

---

**Développé pour le projet L2 Transversal - MadaBus 2035**
