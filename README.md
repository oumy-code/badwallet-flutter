# 📱 BadWallet — Application Mobile (Flutter)

Application mobile **Consumer** de portefeuille électronique, à l'image de Wave / Orange Money / PayPal. Elle permet à un utilisateur de BadWallet de gérer son portefeuille depuis son smartphone : consulter son solde, transférer de l'argent, payer des factures et suivre son historique.

L'application consomme la **BadWallet API** (Spring Boot) exposée sur `http://localhost:8080` et génère un exécutable Android (`app-release.apk`).

> Projet d'examen — L3 GLRS/CDSD 2026 · Flutter · Dart · HTTP · Provider

---

## ✨ Fonctionnalités

| Module | Description |
|---|---|
| **Onboarding & Sécurité** | Splash screen, saisie du numéro de téléphone (identifiant API), création et déverrouillage par **code PIN à 4 chiffres** stocké en local sécurisé. |
| **Tableau de bord (Home)** | Solde affiché en grand, **masquable** via une icône œil, code portefeuille, actions rapides et 5 dernières transactions. |
| **Transfert d'argent** | Saisie du destinataire + montant via un **pavé numérique personnalisé**, validation (solde, auto-transfert) et confirmation. |
| **Paiement de factures** | Choix du fournisseur (ISM, WOYAFAL…), récupération des factures impayées du mois, **sélection multiple par checkboxes** et paiement en lot. |
| **Historique** | Liste complète des transactions avec filtres (toutes / reçues / envoyées) et **code couleur** (vert = crédit, rouge = débit). |
| **Profil** | Informations du compte (code, email, devise) et déconnexion. |

---

## 🏗️ Architecture (Feature-First)

```
lib/
├── core/                       # Socle technique transverse
│   ├── constants/              # ApiConstants (URLs, base URL configurable)
│   ├── network/                # ApiClient (http) + ApiException
│   ├── services/               # WalletApi (endpoints typés), AuthStorage
│   ├── state/                  # ViewStatus (Loading / Loaded / Error)
│   ├── theme/                  # Couleurs + thème Material 3 (Poppins)
│   ├── utils/                  # Formatters (monnaie XOF, dates)
│   └── widgets/                # NumericKeypad, vues d'état partagées
├── features/
│   ├── auth/                   # Onboarding, création/saisie du PIN
│   ├── dashboard/              # WalletProvider, Home, HomeShell
│   ├── transfers/              # Transfert d'argent
│   ├── bills/                  # BillsProvider, paiement de factures
│   ├── history/                # Historique + TransactionTile
│   └── profile/                # Profil & déconnexion
├── models/                     # Wallet, TransactionModel, Facture
├── app_gate.dart               # Aiguilleur (splash / onboarding / lock / home)
└── main.dart                   # Point d'entrée (MultiProvider)
```

**Gestion d'état : [Provider](https://pub.dev/packages/provider)**
- `AuthProvider` — onboarding et verrouillage par PIN.
- `WalletProvider` — solde, infos wallet et transactions (états `Loading → Loaded → Error`).
- `BillsProvider` — factures, sélection multiple et paiement.

---

## 🔌 Endpoints consommés

| Méthode | Endpoint | Usage |
|---|---|---|
| `GET` | `/api/wallets/{phone}` | Infos du portefeuille (dont `code`) |
| `GET` | `/api/wallets/{phone}/balance` | Solde |
| `GET` | `/api/wallets/{phone}/transactions` | Historique (page Spring) |
| `POST` | `/api/wallets/transfer` | Transfert `{senderPhone, receiverPhone, amount}` |
| `GET` | `/api/external/factures/{walletCode}/current?unite=` | Factures impayées |
| `POST` | `/api/wallets/pay-factures` | Paiement `{phoneNumber, serviceName, amount, factureReferences[]}` |

---

## ⚙️ Configuration de la base URL

L'adresse du backend se règle dans **un seul fichier** :
[`lib/core/constants/api_constants.dart`](lib/core/constants/api_constants.dart)

```dart
static const String host = '10.0.2.2'; // ⬅️ à adapter
```

| Cible | Valeur de `host` |
|---|---|
| **Émulateur Android** | `10.0.2.2` (alias vers le `localhost` du PC) |
| **Téléphone physique** (même WiFi) | l'IP locale du PC, ex. `192.168.1.10` |
| **Navigateur Web / Desktop** | `localhost` |

> Le trafic HTTP en clair est autorisé sur Android (`usesCleartextTraffic="true"`) car l'API est en `http://`.

---

## 🚀 Démarrage

### 1. Démarrer le backend
Lancer la **BadWallet API** (port 8080) et le **Payment Service** (port 8081), puis seeder des données :

```
POST http://localhost:8080/api/wallets/seed?numWallets=10&eventsPerWallet=15
```
Crée 10 wallets de démo (`770000001` … `770000010`) avec transactions.

### 2. Lancer l'application
```bash
flutter pub get
flutter run                 # sur émulateur ou appareil connecté
```

### 3. Se connecter
- Numéro de démo : **770000003** (ou tout numéro existant côté backend)
- Créer un code PIN à 4 chiffres lors de la première ouverture.

---

## 📦 Génération de l'APK

```bash
flutter build apk --release
```

➡️ APK généré dans :
```
build/app/outputs/flutter-apk/app-release.apk
```

Ce fichier peut être transféré sur un téléphone Android (câble, mail, WhatsApp) pour installation.

---

## 🛠️ Stack technique

- **Flutter** 3.44+ / **Dart** 3.12+
- `provider` — gestion d'état
- `http` — appels réseau
- `intl` — formatage monnaie (XOF) et dates
- `google_fonts` — typographie Poppins
- `flutter_secure_storage` — stockage local du numéro + PIN
- `flutter_launcher_icons` / `flutter_native_splash` — icône & splash

---

## 👤 Auteur

Projet réalisé dans le cadre de l'examen de Flutter — L3 S2 2026.
