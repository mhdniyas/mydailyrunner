# 💸 FinTrack — Offline Daily Finance Manager (Flutter App)

## 🧭 Overview
**FinTrack** is an offline-first Flutter application designed to help users manage their **daily finances** effortlessly.  
It supports **three main dynamic categories** — **Personal**, **Family**, and **Shop** — and provides a **futuristic, minimalist UI** for smooth daily usage.

The app requires **no login or internet connection**, ensuring full privacy and instant access.

---

## 🚀 Core Features

### 🏦 1. Expense & Income Tracking
- Add income and expense entries quickly.
- Categorize by **Personal**, **Family**, or **Shop**.
- Optional sub-categories (e.g., Food, Rent, Salary).
- Edit or delete transactions easily.
- Works 100% offline using **Hive local database**.

### 🧾 2. Notes & Reminders
- Add financial notes (e.g., “Pay electricity bill on 15th”).
- Set reminders with local **notifications**.
- Mark reminders as done.
- Notes and reminders are stored locally and can be backed up.

### 📊 3. Reports & Insights
- View total income/expense by category.
- Daily, weekly, and monthly summaries.
- Charts for visualization (Pie chart, Bar chart).
- Filter by category or date range.

### 🎨 4. Futuristic UI/UX
- **Minimalist black-and-white design** with smooth animations.
- Rounded cards, gradient backgrounds, glowing icons.
- Adaptive layout for macOS, Android, iOS, and Windows.
- Custom typography and futuristic icons.

### 🕒 5. Notifications
- Local push notifications for reminders and notes.
- Daily summary notification at user-defined time (e.g., 9 PM).
- Flutter Local Notifications plugin integration.

### 🗃️ 6. Backup & Restore
- Export data to **CSV** or **JSON** file locally.
- Import from local storage to restore data.
- Optional encrypted backup.

### ⚙️ 7. Settings
- Manage categories and subcategories.
- Toggle dark/light/futuristic themes.
- Set default category view (Personal / Family / Shop).
- Enable or disable daily reminders.

---

## 🧩 Data Model

### `Transaction`
| Field | Type | Description |
|--------|------|-------------|
| id | String (UUID) | Unique transaction ID |
| category | String | e.g., "Personal" |
| subCategory | String? | Optional sub-category |
| type | Enum | Income / Expense |
| amount | double | Transaction amount |
| date | DateTime | Date of transaction |
| note | String? | Optional note text |
| reminderId | int? | Linked reminder ID (if any) |

### `Reminder`
| Field | Type | Description |
|--------|------|-------------|
| id | int | Unique ID |
| title | String | Reminder title |
| dateTime | DateTime | Scheduled time |
| isDone | bool | Completion status |
| notificationId | int | Local notification ID |

---

## 🧠 Architecture

**Pattern:** Clean Architecture + MVVM  
**State Management:** Riverpod or Bloc  
**Storage:** Hive (Offline NoSQL DB)  
**Notifications:** flutter_local_notifications  
**Charts:** fl_chart  
**UI Library:** Material 3 + Custom Theme (Neon / Glassmorphism)

---

## 📁 Project Structure

```
lib/
├── main.dart
├── core/
│    ├── theme/
│    ├── constants/
│    └── utils/
├── data/
│    ├── models/
│    ├── db/
│    └── repositories/
├── features/
│    ├── transactions/
│    │    ├── screens/
│    │    ├── widgets/
│    │    └── provider/
│    ├── reminders/
│    ├── reports/
│    └── settings/
├── widgets/
└── services/
├── notification_service.dart
└── backup_service.dart
```

---

## 🎨 Design Notes

### 🎭 Theme
- **Primary Color:** Jet Black `#0F172A`
- **Accent:** Charcoal `#1F2937`
- **Background:** Crisp White `#FFFFFF`
- **Style:** Minimal monochrome panels with soft shadows
- Rounded corners, blur overlays, and gradient buttons.

### 🧭 Navigation
- Bottom Navigation Bar:
  - Transactions
  - Notes/Reminders
  - Reports
  - Settings
- FAB (+) to add new transaction or reminder.

---

## 🔔 Notification Flow

| Action | Behavior |
|--------|-----------|
| Add Reminder | Schedules local notification |
| Mark as Done | Cancels notification |
| Daily Summary | Sends summary notification at user-set time |
| Missed Reminder | Reschedules automatically for next day |

---

## 🧰 Dependencies

Add these in `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  hive: ^2.2.3
  hive_flutter: ^1.1.0
  flutter_riverpod: ^2.4.0
  intl: ^0.18.1
  fl_chart: ^0.68.0
  flutter_local_notifications: ^17.0.0
  path_provider: ^2.1.2
  share_plus: ^7.2.0
  animations: ^2.0.8
```

---

## 📅 Milestones

| Phase          | Features                              | Duration |
| -------------- | ------------------------------------- | -------- |
| **v0.1 (MVP)** | Add/View Transactions, Offline DB     | 1 week   |
| **v0.2**       | Notes + Reminders + Notifications     | 1 week   |
| **v0.3**       | Reports + Charts + Export             | 1 week   |
| **v1.0**       | Futuristic UI polish + Backup/Restore | 2 weeks  |

---

## 🧪 Testing

* Unit tests for DB and models.
* Widget tests for UI components.
* Manual testing on macOS, Android, Windows.

---

## 🧱 Future Enhancements

* AI-based spending insights.
* Cloud backup (Firebase or Drive).
* Shared family finance sync.
* Voice input for quick entries.
* WearOS and watchOS extensions.

---

## ✅ Build Checklist

- [ ] Scaffold core folder structure under `lib/` following Clean Architecture layout.
- [ ] Define Hive adapters and models for `Transaction` and `Reminder`.
- [ ] Implement local data layer (repositories, services) with Hive persistence.
- [ ] Build transaction list/add/edit flows with Riverpod/Bloc state management.
- [ ] Ship reminders + local notifications, including daily summary logic.
- [ ] Create reports module with charts and CSV/JSON export.
- [ ] Polish monochrome UI themes and settings toggles.
- [ ] Add widget/unit tests for critical flows before v0.1 launch.

---

## 🧑‍💻 Author Notes

Designed for local-first usage on **macOS + Android**, with portability to iOS and Windows.  
Built for simplicity, speed, and a visually futuristic experience — perfect for solo users or family management.
