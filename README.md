# MOOHAMED Market 🛒

> تطبيق كاشير SaaS احترافي للسوبرماركت، مع نظام اشتراك شهري، ولوحة تحكم للمطور، وقاعدة بيانات Multi-Tenancy معزولة بالكامل.

**Tech Stack:** Flutter + Riverpod + Supabase (PostgreSQL + RLS) + GoRouter

---

## ✨ المميزات

- 🔐 **مصادقة آمنة** عبر Supabase Auth + عزل بيانات تام عبر RLS
- 📱 **قارئ باركود** متقدم (EAN-13, UPC, Code128)
- 💰 **نظام كاشير** مع إدارة الفواتير والخصومات
- 🧾 **تصدير PDF** وطباعة حرارية + مشاركة واتساب
- 💸 **إدارة ديون** مع تتبع المدفوعات الجزئية وإشعارات واتساب
- 📦 **إدارة منتجات** مع صور، فئات، وروابط مشاركة فريدة
- 🎨 **UI احترافي** بألوان ذهبية/سوداء مع خلفيات 3D متحركة (Lottie)
- 🌐 **وضع عدم الاتصال** (Hive cache)
- 🔔 **إشعارات** للتجديد وانتهاء الاشتراك
- 👨‍💻 **لوحة تحكم المطور** مخفية بـ PIN لإدارة كل الحسابات

---

## 🏗️ البنية

```
moohamed-market/
├── lib/
│   ├── core/
│   │   ├── constants/      # App constants
│   │   ├── services/       # PDF service
│   │   ├── theme/          # Theme (gold + black)
│   │   └── widgets/        # Shared widgets
│   ├── data/
│   │   ├── models/         # Freezed data models
│   │   ├── providers/      # Riverpod providers
│   │   └── repositories/   # Supabase repositories
│   ├── features/
│   │   ├── splash/
│   │   ├── auth/           # Login + Register + Locked
│   │   ├── home/           # Cashier main screen
│   │   ├── products/       # CRUD + checkout
│   │   ├── invoices/       # Invoice list + history
│   │   ├── debts/          # Debt management
│   │   ├── settings/
│   │   └── developer_dashboard/
│   ├── config/
│   │   ├── app_config.dart
│   │   └── router.dart
│   └── main.dart
├── supabase/
│   └── migrations/
│       ├── 0001_init_schema.sql
│       └── 0002_storage.sql
├── assets/
│   ├── fonts/              # Cairo font
│   ├── lottie/             # 3D animations
│   └── images/
├── pubspec.yaml
└── README.md
```

---

## 🚀 Setup & Installation

### 1. المتطلبات
- Flutter 3.19+ (Dart 3.3+)
- Supabase account (مجاني)
- Android Studio / VS Code

### 2. Supabase Setup

1. أنشئ مشروع جديد على [supabase.com](https://supabase.com)
2. في SQL Editor، شغّل الملفات بالترتيب:
   ```sql
   -- شغّل محتوى supabase/migrations/0001_init_schema.sql
   -- بعدين: supabase/migrations/0002_storage.sql
   ```
3. أنشئ developer user:
   ```sql
   -- في Authentication > Users > Add user
   -- بعدين حدّث الـ metadata:
   UPDATE auth.users
   SET raw_user_meta_data = raw_user_meta_data || '{"role": "developer"}'::jsonb
   WHERE email = 'YOUR_DEV_EMAIL@example.com';
   ```
4. من Project Settings > API، انسخ:
   - `Project URL` → `AppConfig.supabaseUrl`
   - `anon public key` → `AppConfig.supabaseAnonKey`

### 3. Flutter Setup

```bash
git clone <repo>
cd moohamed-market

# Install dependencies
flutter pub get

# Generate code (freezed, json_serializable)
dart run build_runner build --delete-conflicting-outputs

# Configure API keys
# Edit lib/config/app_config.dart
#   static const String supabaseUrl = '...';
#   static const String supabaseAnonKey = '...';

# Download Cairo font to assets/fonts/ (from Google Fonts)

# Run
flutter run
```

### 4. Build for Production

```bash
# Android
flutter build apk --release
flutter build appbundle --release

# iOS
flutter build ios --release
```

---

## 🎨 Customization

### الألوان
عدّل في `lib/core/theme/app_colors.dart`:
```dart
static const Color gold = Color(0xFFD4AF37);       // غيّره للون براندك
static const Color black = Color(0xFF0A0A0A);
static const Color electricBlue = Color(0xFF00D4FF);
```

### WhatsApp & Pricing
عدّل في `lib/core/constants/app_constants.dart`:
```dart
static const String developerWhatsApp = '+201234567890';
static const double monthlySubscriptionPrice = 5.0;
static const String defaultDeveloperPin = '123456'; // غيّره!
```

### Developer PIN
الـ PIN الافتراضي: **`123456`**.
غيّره في:
```dart
// lib/features/developer_dashboard/developer_login_screen.dart
if (pin == AppConstants.defaultDeveloperPin) { ... }
```

---

## 🔐 Security

### Multi-Tenancy Isolation
كل مستأجر (محل) يشوف بياناته **بس** عبر:
- **Row Level Security (RLS)** على كل الجداول
- `current_tenant_id()` function (من `auth.uid()`)
- Cascade delete عند حذف tenant

### Developer Access
- صلاحية `is_developer()` عبر `raw_user_meta_data->>'role'`
- PIN إضافي للـ Dashboard (defense in depth)

### Data Validation
- Constraints على الأسعار والكميات (CHECK constraints)
- Unique barcodes لكل tenant
- UUIDs لكل الـ primary keys

---

## 📊 Database Schema

```
tenants (المحلات)
  └── products
  └── invoices
        └── invoice_items
  └── debts
  └── cashier_sessions

developer_logs (للمطور بس)
```

كل `tenant_id` معزول بـ RLS.

---

## 💳 نظام الاشتراك

1. **التسجيل:** المستخدم يسجل مجاناً (suspended).
2. **الدفع:** يتواصل مع المطور على WhatsApp.
3. **التفعيل:** المطور يفتح الـ Dashboard → يضغط "تفعيل شهر".
4. **الانتهاء:** بعد 30 يوم، الحالة تتغير لـ `expired` تلقائياً.
5. **التجديد:** نفس الخطوات.

**Pricing:** 5 USD/شهر لكل محل.

---

## 📱 الشاشات

| # | الشاشة | الوصف |
|---|--------|--------|
| 1 | Splash | لوجو 3D متحرك + اسم التطبيق |
| 2 | Auth | Login / Register مع Tabs |
| 3 | Subscription Locked | لما الاشتراك منتهي |
| 4 | Home (Cashier) | باركود + كارت + إنهاء |
| 5 | Products | قائمة/شبكة + بحث |
| 6 | Add/Edit Product | مع رفع صورة |
| 7 | Checkout | تأكيد + PDF + WhatsApp |
| 8 | Invoices | السجل + مشاركة |
| 9 | Debts | الديون + مدفوعات |
| 10 | Settings | معلومات + تغيير |
| 11 | Developer Login | PIN |
| 12 | Developer Dashboard | كل الـ tenants |

---

## 🛠️ التطوير المستقبلي

- [ ] تقارير مبيعات (يومي/أسبوعي/شهري)
- [ ] تحليلات (BI) للمنتجات الأكثر مبيعاً
- [ ] إدارة مخزون متقدمة (تنبيهات النقص)
- [ ] Multiple users per store (موظفين)
- [ ] نقاط بيع متعدد (Multi-POS)
- [ ] دعم offline كامل مع sync queue
- [ ] تطبيق ويب للمطور (React)
- [ ] إشعارات push للتجديد
- [ ] تكامل مع payment gateways (Stripe, Fawry)
- [ ] فاتورة إلكترونية مصرية (ETA)

---

## 📜 License

Proprietary - © 2026 MOOHAMED Market

---

## 📞 التواصل

- **WhatsApp:** [+201234567890](https://wa.me/201234567890)
- **Email:** dev@moohamed-market.com

---

**Built with ❤️ for supermarkets** 🛒