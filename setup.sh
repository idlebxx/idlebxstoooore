#!/bin/bash
# MOOHAMED Market - Setup Script
# Setup project dependencies and config files

set -e

echo "🚀 Setting up MOOHAMED Market..."

# Check Flutter is installed
if ! command -v flutter &> /dev/null; then
  echo "❌ Flutter not found. Install it from https://flutter.dev"
  exit 1
fi

# Install Flutter packages
echo "📦 Installing dependencies..."
flutter pub get

# Generate code (freezed, json_serializable)
echo "🔨 Generating code..."
dart run build_runner build --delete-conflicting-outputs

# Download Cairo font if not present
if [ ! -f "assets/fonts/Cairo-Regular.ttf" ]; then
  echo "📝 Downloading Cairo font..."
  mkdir -p assets/fonts
  curl -L "https://github.com/google/fonts/raw/main/ofl/cairo/Cairo%5Bwght%5D.ttf" \
    -o assets/fonts/Cairo-Variable.ttf 2>/dev/null || \
    echo "⚠️  Couldn't download font automatically. Please add Cairo font manually to assets/fonts/"
fi

# Create .env file template
if [ ! -f ".env" ]; then
  echo "📄 Creating .env template..."
  cat > .env <<EOF
# Supabase Configuration (replace with your project values)
SUPABASE_URL=YOUR_SUPABASE_URL
SUPABASE_ANON_KEY=YOUR_SUPABASE_ANON_KEY

# Developer Contact
DEV_WHATSAPP=+201234567890
DEV_EMAIL=dev@moohamed-market.com

# Developer Dashboard PIN
DEV_PIN=123456
EOF
fi

echo ""
echo "✅ Setup complete!"
echo ""
echo "📋 Next steps:"
echo "1. Create Supabase project at https://supabase.com"
echo "2. Run migrations in supabase/migrations/ in order"
echo "3. Update lib/config/app_config.dart with your Supabase credentials"
echo "4. Run: flutter run"
echo ""
echo "🔐 Default Developer PIN: 123456 (change before release!)"