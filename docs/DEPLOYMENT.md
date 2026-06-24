# MOOHAMED Market - Deployment Guide

## Production Checklist

### 1. Supabase Production Setup

#### Create project
- [ ] إنشاء مشروع على [supabase.com](https://supabase.com) (Pro plan recommended)
- [ ] اختيار region قريب (e.g., Frankfurt for Egypt)
- [ ] تفعيل backups (point-in-time recovery)

#### Run migrations
```bash
# Install Supabase CLI
brew install supabase/tap/supabase

# Login
supabase login

# Link project
supabase link --project-ref YOUR_PROJECT_REF

# Push migrations
supabase db push
```

#### Storage bucket
- [ ] Verify `product-images` bucket is public-readable
- [ ] Set file size limit: 5MB
- [ ] Allowed MIME types: `image/*`

#### Auth settings
- [ ] Disable email confirmations (or customize email template)
- [ ] Set JWT expiry: 1 hour
- [ ] Refresh token rotation: enabled

#### Create developer user
```sql
-- 1. Create user in Authentication dashboard
-- 2. Then run:
UPDATE auth.users
SET raw_user_meta_data =
  raw_user_meta_data || '{"role": "developer"}'::jsonb
WHERE email = 'dev@moohamed-market.com';
```

#### Schedule jobs
```sql
-- Run daily: expire subscriptions
SELECT cron.schedule(
  'expire-subscriptions',
  '0 0 * * *',  -- midnight daily
  $$ SELECT expire_subscriptions() $$
);
```

### 2. Environment Configuration

#### Supabase
- Copy `Project URL` and `anon public key`
- Update `lib/config/app_config.dart`:
  ```dart
  static const String supabaseUrl = 'https://xxx.supabase.co';
  static const String supabaseAnonKey = 'eyJhb...';
  static const bool isProduction = true;
  ```

#### Build-time secrets
Use `--dart-define`:
```bash
flutter build apk --release \
  --dart-define=SUPABASE_URL=https://xxx.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=eyJhb...
```

### 3. Flutter App Configuration

#### Change Default PIN
```dart
// lib/core/constants/app_constants.dart
static const String defaultDeveloperPin = 'YOUR_NEW_PIN';
```

#### App Info
```yaml
# pubspec.yaml
name: moohamed_market
description: "MOOHAMED Market - Cashier for Supermarkets"
version: 1.0.0+1
```

#### App Icons
- Replace `android/app/src/main/res/mipmap-*/ic_launcher.png`
- Use [appicon.co](https://appicon.co/) to generate all sizes

### 4. Android Build

#### Signing key
```bash
# Generate keystore
keytool -genkey -v -keystore ~/moohamed-market-key.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias moohamed-market

# Create key.properties
cat > android/key.properties <<EOF
storePassword=YOUR_STORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=moohamed-market
storeFile=/path/to/moohamed-market-key.jks
EOF
```

#### Update build.gradle
```gradle
// android/app/build.gradle
def keystoreProperties = new Properties()
def keystorePropertiesFile = rootProject.file('key.properties')
if (keystorePropertiesFile.exists()) {
  keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
}

android {
  signingConfigs {
    release {
      keyAlias keystoreProperties['keyAlias']
      keyPassword keystoreProperties['keyPassword']
      storeFile keystoreProperties['storeFile']
      storePassword keystoreProperties['storePassword']
    }
  }
  buildTypes {
    release {
      signingConfig signingConfigs.release
      minifyEnabled true
      shrinkResources true
    }
  }
}
```

#### Build
```bash
flutter build apk --release
# or
flutter build appbundle --release  # for Play Store
```

### 5. iOS Build

#### Setup
```bash
cd ios
pod install
```

#### Signing
- Open `ios/Runner.xcworkspace` in Xcode
- Select Runner → Signing & Capabilities
- Choose Team
- Set Bundle ID: `com.moohamed.market`

#### Build
```bash
flutter build ios --release
```

### 6. Play Store Submission

#### Required assets
- App icon (512x512)
- Feature graphic (1024x500)
- Screenshots (phone + tablet)
- Privacy policy URL
- App description (Arabic + English)

#### Internal testing track first
1. Upload AAB to Internal Testing
2. Add testers
3. Wait 24h for review

#### Production
1. Promote to Production
2. Set rollout: 10% → 50% → 100%
3. Monitor crash reports

### 7. App Store Submission

- Bundle ID: `com.moohamed.market`
- Privacy policy
- Screenshots (iPhone 6.5", 5.5", iPad)
- App description (Arabic + English)
- Pricing: Free (with in-app subscription handled outside)

### 8. Post-Deploy Monitoring

#### Firebase Crashlytics (optional)
```dart
// lib/main.dart
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
```

#### Sentry alternative
```dart
import 'package:sentry_flutter/sentry_flutter.dart';
```

#### Supabase logs
- Monitor slow queries
- Set up alerts for:
  - Database CPU > 80%
  - Auth failures spike
  - Storage usage > 70%

### 9. Backup Strategy

- **Database:** Supabase automatic backups (Pro: 7 days)
- **Code:** GitHub repo (private)
- **Assets:** Cloudflare R2 or S3

### 10. Updates

#### Android
```bash
flutter build appbundle --release
# Upload to Play Console → Internal Testing → promote
```

#### iOS
```bash
flutter build ios --release
# Xcode → Organizer → Distribute App
```

#### Hot-fix via Supabase
Many bugs can be fixed without app update:
- Update RLS policies
- Update RPC functions
- Change constants via Edge Functions

---

## Beta Testing

### Internal (5 stores)
- 1 month free
- WhatsApp group for feedback
- Daily check-ins

### Metrics to track
- Crash-free rate (target: > 99.5%)
- Active tenants (target: 80%+ of beta)
- Avg invoices/day per tenant
- Subscription renewal rate

---

## Launch Marketing

### Landing page
- Hero section with demo video
- Pricing ($5/month)
- Sign-up form
- Testimonials

### Channels
- Facebook Ads (target: supermarket owners in Egypt)
- Instagram (demo videos + testimonials)
- YouTube (tutorials)
- WhatsApp broadcasts

### Offer
- **50% off first 3 months** ($2.50/month)
- Free for first 5 stores (beta)

---

## Estimated Costs

| Item | Monthly |
|------|---------|
| Supabase Pro | $25 |
| Play Store | $25 (one-time) |
| Apple Developer | $99/year |
| Domain + hosting | $15 |
| Marketing | $200-500 |
| **Total** | **~$300-600/month** |

Break-even: **60-120 paying tenants** ($5 each)