# Flutter Simple Reminder App

Aplikasi pengingat sederhana dengan notifikasi yang dibangun menggunakan Flutter. Aplikasi ini memungkinkan pengguna untuk membuat, mengedit, dan menghapus pengingat dengan notifikasi terjadwal.

## 🎯 Fitur

- ✅ Tambah, Edit, dan Hapus Pengingat
- 🔔 Notifikasi Lokal Terjadwal
- 💾 Penyimpanan Data Lokal (Persistent)
- 📅 Pemilihan Tanggal dan Waktu
- ✨ UI Modern dengan Material Design 3
- 🏷️ Kategorisasi Otomatis (Hari Ini, Akan Datang, Terlewat, Selesai)
- ✓ Tandai Selesai/Belum Selesai
- 🔄 State Management dengan Provider

## 📱 Screenshot

```
┌─────────────────────┐
│   Pengingat Saya    │
├─────────────────────┤
│                     │
│  📋 Hari Ini        │
│  ┌───────────────┐  │
│  │ ☐ Rapat Tim   │  │
│  │ 14:00 WIB     │  │
│  └───────────────┘  │
│                     │
│  📅 Akan Datang     │
│  ┌───────────────┐  │
│  │ ☐ Bayar Listrik│ │
│  │ 20 Nov 2025   │  │
│  └───────────────┘  │
│                     │
│         [+]         │
└─────────────────────┘
```

## 🏗️ Arsitektur Aplikasi

Aplikasi ini menggunakan arsitektur **Clean Architecture** yang dimodifikasi untuk Flutter dengan pola **Provider** untuk state management.

### Struktur Folder

```
lib/
├── main.dart                 # Entry point aplikasi
├── models/                   # Data models
│   └── reminder.dart         # Model Reminder dengan serialization
├── services/                 # Business logic & external services
│   ├── storage_service.dart  # Service untuk local storage
│   └── notification_service.dart # Service untuk notifikasi
├── providers/                # State management
│   └── reminder_provider.dart # Provider untuk manajemen state reminder
├── screens/                  # UI Screens
│   ├── home_screen.dart      # Halaman utama
│   └── add_reminder_screen.dart # Halaman tambah/edit reminder
└── widgets/                  # Reusable widgets
    └── reminder_card.dart    # Card widget untuk menampilkan reminder
```

### Layer Arsitektur

```
┌─────────────────────────────────────────────────────┐
│                   PRESENTATION LAYER                 │
│  ┌─────────────┐  ┌──────────────┐  ┌────────────┐ │
│  │   Screens   │  │   Widgets    │  │  UI Logic  │ │
│  └─────────────┘  └──────────────┘  └────────────┘ │
└───────────────────────┬─────────────────────────────┘
                        │
┌───────────────────────▼─────────────────────────────┐
│               STATE MANAGEMENT LAYER                 │
│  ┌──────────────────────────────────────────────┐  │
│  │          ReminderProvider (Provider)          │  │
│  │  - Manages app state                         │  │
│  │  - Handles business logic                    │  │
│  │  - Coordinates services                      │  │
│  └──────────────────────────────────────────────┘  │
└───────────────────┬──────────────┬──────────────────┘
                    │              │
        ┌───────────▼─────┐  ┌─────▼──────────┐
        │  SERVICES LAYER  │  │  MODELS LAYER  │
        │                  │  │                 │
┌───────▼─────────────┐    │  │  ┌──────────┐ │
│ NotificationService │    │  │  │ Reminder │ │
│ - Schedule notifs   │    │  │  │  Model   │ │
│ - Cancel notifs     │    │  │  └──────────┘ │
│ - Handle permissions│    │  └─────────────────┘
└─────────────────────┘    │
                           │
┌──────────────────────────▼┐
│    StorageService         │
│ - Save reminders          │
│ - Load reminders          │
│ - Local persistence       │
└───────────────────────────┘
```

### Penjelasan Tiap Layer

#### 1. **Presentation Layer** (UI)

**Lokasi:** `lib/screens/` dan `lib/widgets/`

Layer ini bertanggung jawab untuk menampilkan UI ke pengguna:

- **HomeScreen** (`home_screen.dart:1`): Halaman utama yang menampilkan daftar reminder
  - Menampilkan reminder berdasarkan kategori (Hari Ini, Akan Datang, Terlewat, Selesai)
  - Menggunakan `Consumer<ReminderProvider>` untuk listen perubahan state
  - Pull-to-refresh untuk reload data

- **AddReminderScreen** (`add_reminder_screen.dart:1`): Halaman untuk tambah/edit reminder
  - Form input dengan validasi
  - Date & Time picker
  - Mode edit dan tambah baru

- **ReminderCard** (`reminder_card.dart:1`): Widget reusable untuk menampilkan item reminder
  - Checkbox untuk toggle complete
  - Visual indicator untuk status (past, completed)
  - Actions: tap to edit, delete button

#### 2. **State Management Layer**

**Lokasi:** `lib/providers/reminder_provider.dart`

**ReminderProvider** menggunakan `ChangeNotifier` dari package `provider` untuk:

- Mengelola state aplikasi (daftar reminder)
- Koordinasi antara services dan UI
- Business logic seperti:
  - Load reminders dari storage
  - Add/Update/Delete reminder
  - Toggle completion status
  - Filter reminder berdasarkan kategori (today, upcoming, past, completed)

**Flow Data:**
```
User Action → Provider Method → Service Call → State Update → UI Rebuild
```

Contoh:
```dart
// User tap "Tambah Reminder"
await provider.addReminder(newReminder);
  ↓
// Provider memanggil services
await _storageService.saveReminders(_reminders);
await _notificationService.scheduleNotification(reminder);
  ↓
// Provider update state
notifyListeners();
  ↓
// UI otomatis rebuild via Consumer
```

#### 3. **Services Layer**

**Lokasi:** `lib/services/`

Layer ini berisi business logic dan komunikasi dengan external dependencies:

**a) NotificationService** (`notification_service.dart:1`)
- **Singleton Pattern** untuk ensure hanya ada 1 instance
- Menggunakan `flutter_local_notifications` package
- Fitur:
  - Initialize notification dengan permissions
  - Schedule notification dengan timezone
  - Cancel notification
  - Handle notification tap

**b) StorageService** (`storage_service.dart:1`)
- Menggunakan `shared_preferences` untuk persistent storage
- Fitur:
  - Save reminders (convert to JSON)
  - Load reminders (parse from JSON)
  - Clear all reminders

#### 4. **Models Layer**

**Lokasi:** `lib/models/reminder.dart`

**Reminder Model** mendefinisikan struktur data:

```dart
class Reminder {
  final String id;
  final String title;
  final String description;
  final DateTime dateTime;
  final bool isCompleted;
  final bool isNotified;
}
```

Fitur:
- Serialization: `toJson()` dan `fromJson()` untuk storage
- Immutability: menggunakan `copyWith()` untuk update
- Computed properties: `isPast`, `isToday`, `formattedDate`

### Data Flow

#### 1. Menambah Reminder

```
User Input (Form)
    ↓
AddReminderScreen validates input
    ↓
provider.addReminder(newReminder)
    ↓
ReminderProvider:
  - Add to list
  - Sort by date
  - storageService.saveReminders()
  - notificationService.scheduleNotification()
  - notifyListeners()
    ↓
HomeScreen rebuilds (via Consumer)
    ↓
New reminder appears in list
    ↓
Notification scheduled in system
```

#### 2. Notifikasi Muncul

```
Scheduled Time Reached
    ↓
Android/iOS System triggers notification
    ↓
flutter_local_notifications shows notification
    ↓
User taps notification (optional)
    ↓
_onNotificationTapped callback
    ↓
App opens/navigates to reminder
```

## 🔧 Dependencies

### Core Dependencies

1. **provider** (`^6.1.1`) - State Management
   - Efficient state management solution
   - Rebuilds only necessary widgets
   - Easy dependency injection

2. **flutter_local_notifications** (`^16.3.0`) - Local Notifications
   - Cross-platform notification support
   - Scheduled notifications
   - Custom notification channels

3. **timezone** (`^0.9.2`) - Timezone Support
   - Required for scheduled notifications
   - Accurate time calculations

4. **shared_preferences** (`^2.2.2`) - Local Storage
   - Simple key-value storage
   - Persistent data across app restarts

5. **intl** (`^0.19.0`) - Internationalization
   - Date/time formatting
   - Localization support

## 📦 Instalasi

### Prerequisites

- Flutter SDK (>=3.0.0)
- Android Studio / VS Code
- Android SDK / Xcode (untuk iOS)

### Steps

1. Clone repository:
```bash
git clone https://github.com/yourusername/flutter-simple-reminder.git
cd flutter-simple-reminder
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

## 🔐 Permissions

### Android

App memerlukan permissions berikut (sudah dikonfigurasi di `AndroidManifest.xml`):

- `POST_NOTIFICATIONS` - Untuk menampilkan notifikasi (Android 13+)
- `SCHEDULE_EXACT_ALARM` - Untuk schedule notifikasi tepat waktu
- `USE_EXACT_ALARM` - Alternative untuk exact alarm
- `RECEIVE_BOOT_COMPLETED` - Restore scheduled notifications setelah reboot
- `VIBRATE` - Untuk vibration pada notifikasi
- `WAKE_LOCK` - Untuk memastikan notifikasi muncul saat device sleep

### iOS

Permissions akan diminta otomatis saat pertama kali initialize:
- Alert
- Badge
- Sound

## 🎨 Design Patterns

### 1. **Singleton Pattern**
Digunakan di `NotificationService` untuk memastikan hanya ada satu instance:
```dart
static final NotificationService _instance = NotificationService._internal();
factory NotificationService() => _instance;
```

### 2. **Provider Pattern**
State management dengan `ChangeNotifier`:
```dart
class ReminderProvider with ChangeNotifier {
  List<Reminder> _reminders = [];

  void addReminder(Reminder reminder) {
    _reminders.add(reminder);
    notifyListeners(); // Notify UI to rebuild
  }
}
```

### 3. **Repository Pattern**
Services (`StorageService`, `NotificationService`) bertindak sebagai repository yang abstract data sources.

## 🚀 Cara Penggunaan

### Menambah Reminder

1. Tap tombol **+** (Floating Action Button)
2. Isi judul (wajib) dan deskripsi (opsional)
3. Pilih tanggal dengan tap card "Tanggal"
4. Pilih waktu dengan tap card "Waktu"
5. Tap "Buat Pengingat"

### Edit Reminder

1. Tap pada reminder card yang ingin diedit
2. Ubah informasi yang diinginkan
3. Tap "Simpan Perubahan"

### Hapus Reminder

1. Tap icon **🗑️** pada reminder card
2. Konfirmasi penghapusan

### Tandai Selesai

- Tap checkbox di sebelah kiri reminder card

### Hapus Semua yang Selesai

1. Tap icon **⋮** (menu) di app bar
2. Pilih "Hapus Selesai"

## 🧪 Testing

### Manual Testing Checklist

- [ ] Tambah reminder baru
- [ ] Edit reminder yang ada
- [ ] Hapus reminder
- [ ] Toggle complete/incomplete
- [ ] Notifikasi muncul tepat waktu
- [ ] Data persist setelah app restart
- [ ] UI responsive di berbagai ukuran layar
- [ ] Validasi form bekerja
- [ ] Tidak bisa schedule di waktu yang sudah lewat

## 🔄 Future Improvements

- [ ] Recurring reminders (harian, mingguan, bulanan)
- [ ] Categories/tags untuk reminders
- [ ] Search functionality
- [ ] Dark mode
- [ ] Cloud sync dengan Firebase
- [ ] Reminder priority levels
- [ ] Attach images/files
- [ ] Location-based reminders
- [ ] Unit & Widget tests
- [ ] CI/CD pipeline

## 📝 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 👨‍💻 Developer

Created with ❤️ using Flutter

---

**Note:** Aplikasi ini dibuat untuk tujuan pembelajaran dan demonstrasi. Feel free to fork, modify, and use for your own projects!
