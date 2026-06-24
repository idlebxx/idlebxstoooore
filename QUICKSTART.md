# Quickstart - 5 minutes to running

## 1. Setup Supabase (2 min)

```bash
# Option A: Use Supabase Cloud (recommended)
# Go to https://supabase.com → New Project → wait ~2 min

# Option B: Local
npx supabase start
```

## 2. Run migrations

In Supabase Dashboard → SQL Editor:

```sql
-- Copy/paste contents of:
-- supabase/migrations/0001_init_schema.sql → Run
-- supabase/migrations/0002_storage.sql → Run
```

## 3. Get credentials

Settings → API:
- Copy **Project URL**
- Copy **anon public key**

## 4. Configure Flutter

Edit `lib/config/app_config.dart`:
```dart
static const String supabaseUrl = 'PASTE_URL_HERE';
static const String supabaseAnonKey = 'PASTE_KEY_HERE';
```

## 5. Run

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

## 6. Test

The app boots to Splash → Auth screen.

**Test account:**
1. Register with email + store name
2. Login → see "Subscription Locked" screen
3. Open Dev Dashboard: Settings → 🔧 icon
4. Enter PIN: **123456**
5. Find your test account → click "تفعيل شهر"
6. Logout → login again → you have access!

---

## Troubleshooting

### `flutter pub get` fails
```bash
flutter clean
flutter pub get
```

### `build_runner` errors
```bash
dart run build_runner clean
dart run build_runner build --delete-conflicting-outputs
```

### Camera not working
- Android: Check `AndroidManifest.xml` has CAMERA permission
- iOS: Check `Info.plist` has NSCameraUsageDescription

### Supabase RLS blocking
Verify migrations ran correctly:
```sql
SELECT * FROM pg_policies WHERE schemaname = 'public';
```

---

**Default Developer PIN:** `123456` (change it in `lib/features/developer_dashboard/developer_login_screen.dart` before production!)