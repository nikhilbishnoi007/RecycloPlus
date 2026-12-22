<div align="center">

# ♻️ Recyclo+

**Recycle karo, points kamao.**

A Flutter + Firebase waste-pickup app where users request recycling pickups, admins verify and approve them, and users earn reward points for every approved request.

</div>

---

## 📖 Overview

Recyclo+ connects people who want to recycle with an admin who collects the waste. A user picks a waste category, uploads a photo with the address and weight, and submits a pickup request. The admin reviews the request, approves it, and decides how many reward points the user earns. Points and their history are visible to the user in real time.

## ✨ Features

### For users
- 🔐 **Google Sign-In** with Firebase Authentication
- 🗂️ **Waste categories** (plastic, paper, metal, etc.) to start a request
- 📸 **Pickup request form**: photo (camera or gallery), address and weight, with validation
- ⏳ **Pending requests** shown on the home screen in real time
- 🏆 **Points wallet** with live balance and a **history** of points earned per request
- 🎁 **Redeem** section UI for rewards
- 👤 **Profile** with logout and **delete account** (removes user data and requests)

### For admin
- 🛡️ **Email-based admin access** (a single admin email, enforced in Firestore security rules)
- 🔀 **Role select screen**: continue as Admin or User
- ✅ **Approval screen** listing all pending requests with photo, name, address and quantity
- 🎯 **Custom points**: on approve, the admin enters how many points to give
- 🔁 Admin can switch back to the role screen from Profile

### Under the hood
- Real-time data with Firestore streams
- Atomic batch writes (status update + points credit happen together)
- Image upload through Cloudinary (no Firebase Storage needed)
- App-wide user state with Provider and SharedPreferences
- Reusable widgets, centralized colors and text styles

## 🛠️ Tech Stack

| Layer | Technology |
|-------|------------|
| Framework | Flutter (Dart) |
| Authentication | Firebase Auth, Google Sign-In |
| Database | Cloud Firestore |
| Image hosting | Cloudinary (unsigned upload preset) |
| State management | Provider |
| Local storage | shared_preferences |
| Media | image_picker |
| Config | flutter_dotenv |
| UI | curved_navigation_bar |

## 🔄 How It Works

```
User submits request (status: pending)
        │
        ▼
Admin reviews photo, address and quantity
        │
        ▼
Admin approves and enters points
        │
        ▼
Status becomes "approved", points are added to the user's balance,
and the entry appears in the user's points history
```

## 📁 Project Structure

```
app/lib/
├── admin/          # Admin approval screen
├── data/           # Static data (waste categories)
├── models/         # Data models
├── providers/      # UserProvider (app-wide user state)
├── screens/        # Onboarding, login, home, upload, points, profile, role select
├── services/       # Auth, Firestore, Cloudinary upload, shared preferences, shared UI styles
├── widgets/        # Reusable widgets (cards, tiles, input fields)
├── firebase_options.dart
└── main.dart
```

## 🗃️ Firestore Data Model

```
users/{uid}
  ├─ name, email, image, points, createdAt
  └─ items/{itemId}        # user's own requests (also used for points history)

requests/{itemId}          # copy of every request, used by the admin
```

Each request stores the category, image URL, address, quantity, status (`pending` / `approved`), the user's ID and name, points earned and a created timestamp.

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (stable channel) and Dart
- A Firebase project
- A Cloudinary account
- Android Studio or VS Code with the Flutter extension

### 1. Clone the repository
```bash
git clone https://github.com/nikhilbishnoi007/RecycloPlus.git
cd RecycloPlus/app
flutter pub get
```

### 2. Firebase setup
1. Create a project in the [Firebase Console](https://console.firebase.google.com/)
2. Enable **Authentication → Google** and **Cloud Firestore**
3. Install the FlutterFire CLI and connect the app:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
4. Add your debug **SHA-1** and **SHA-256** in *Project settings → Your apps → Add fingerprint*:
   ```bash
   cd android
   ./gradlew :app:signingReport
   ```
5. Download the updated `google-services.json` into `android/app/`

### 3. Cloudinary setup
1. Copy your **Cloud name** from the Cloudinary dashboard
2. Go to *Settings → Upload → Upload presets* and create a preset with **Signing mode: Unsigned**
3. Restrict allowed formats (jpg, png, webp) and set an asset folder, for example `recyclo/requests`

### 4. Environment variables
Create a `.env` file inside the `app/` folder, next to `pubspec.yaml` (use `.env.example` as a template):

```env
GOOGLE_CLIENT_ID=your_firebase_web_client_id
CLOUDINARY_CLOUD_NAME=your_cloud_name
CLOUDINARY_UPLOAD_PRESET=your_unsigned_preset
ADMIN_EMAIL=admin@example.com
```

- `GOOGLE_CLIENT_ID` is the **Web client ID** found in *Authentication → Sign-in method → Google*
- Make sure `.env` is listed under `assets` in `pubspec.yaml` and in `.gitignore`

### 5. Firestore indexes
Create these composite indexes (Firestore shows a direct link in the debug console the first time a query needs one):

| Collection | Fields |
|------------|--------|
| `requests` | `status` (Ascending), `createdAt` (Descending) |
| `items` | `status` (Ascending), `createdAt` (Descending) |

### 6. Run the app
```bash
flutter run
```

## 🔒 Firestore Security Rules

Admin access is decided by a single verified email. Replace `admin@example.com` with your admin email.

<details>
<summary>View rules</summary>

```
rules_version = '2';

service cloud.firestore {
  match /databases/{database}/documents {

    function isSignedIn() { return request.auth != null; }
    function isOwner(uid) { return isSignedIn() && request.auth.uid == uid; }
    function isAdmin() {
      return isSignedIn()
        && request.auth.token.email == "admin@example.com"
        && request.auth.token.email_verified == true;
    }

    match /users/{uid} {
      allow read: if isOwner(uid) || isAdmin();
      allow create: if isOwner(uid) && request.resource.data.points == 0;
      allow update: if isAdmin() ||
        (isOwner(uid) && request.resource.data.points == resource.data.points);
      allow delete: if isOwner(uid);

      match /items/{itemId} {
        allow read: if isOwner(uid) || isAdmin();
        allow create: if isOwner(uid)
          && request.resource.data.userId == request.auth.uid
          && request.resource.data.status == 'pending';
        allow update: if isAdmin();
        allow delete: if isOwner(uid);
      }
    }

    match /requests/{requestId} {
      allow read: if isSignedIn()
        && (resource.data.userId == request.auth.uid || isAdmin());
      allow create: if isSignedIn()
        && request.resource.data.userId == request.auth.uid
        && request.resource.data.status == 'pending';
      allow update: if isAdmin();
      allow delete: if isSignedIn()
        && (resource.data.userId == request.auth.uid || isAdmin());
    }
  }
}
```

</details>

## ⚠️ Known Limitations

- Points are credited from the client inside a Firestore batch write. For production, this should move to a **Cloud Function** so points can never be modified from the app
- The Cloudinary upload preset is unsigned (public by design), so file formats and size should be restricted in the preset
- The redeem flow is currently UI only

## 🗺️ Roadmap

- [ ] Redeem requests with admin approval and history
- [ ] Push notifications for status updates (FCM)
- [ ] Pickup date and time slot selection
- [ ] Reject requests with a reason
- [ ] Leaderboard and impact stats ("You recycled 12 kg of plastic")
- [ ] Cloud Functions for secure points logic

## 📄 License

This project is licensed under the [MIT License](LICENSE).

## 👤 Author

**Nikhil Sinwar**

- GitHub: [@nikhilbishnoi007](https://github.com/nikhilbishnoi007)
- LinkedIn: [nikhilbishnoi92568](https://linkedin.com/in/nikhilbishnoi92568)
- Portfolio: [personal-portfolio-nine-sigma-61.vercel.app](https://personal-portfolio-nine-sigma-61.vercel.app)

---

<div align="center">
Made using Flutter and Firebase
</div>