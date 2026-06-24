-- MOOHAMED Market — Database Schema
-- Multi-tenant architecture with Row Level Security (RLS)
-- Run this on a fresh Supabase project

-- =====================================================
-- 1. EXTENSIONS
-- =====================================================
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- =====================================================
-- 2. TYPES (ENUMS)
-- =====================================================
CREATE TYPE subscription_status AS ENUM (
  'suspended',
  'active',
  'expired'
);

CREATE TYPE invoice_status AS ENUM (
  'paid',
  'unpaid',
  'partial'
);

CREATE TYPE debt_status AS ENUM (
  'pending',
  'partial',
  'paid'
);

-- =====================================================
-- 3. TABLES
-- =====================================================

-- Tenants (supermarkets/stores)
CREATE TABLE tenants (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  store_name VARCHAR(100) NOT NULL,
  email VARCHAR(100) UNIQUE NOT NULL,
  phone VARCHAR(20) NOT NULL,
  password_hash VARCHAR(255),
  subscription_status subscription_status DEFAULT 'suspended',
  subscription_start_date TIMESTAMPTZ,
  subscription_end_date TIMESTAMPTZ,
  is_active BOOLEAN DEFAULT TRUE,
  logo_url TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Products (per tenant)
CREATE TABLE products (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
  name VARCHAR(200) NOT NULL,
  barcode VARCHAR(20) NOT NULL,
  price DECIMAL(10,2) NOT NULL CHECK (price >= 0),
  discount_price DECIMAL(10,2) CHECK (discount_price >= 0),
  quantity INT DEFAULT 0 CHECK (quantity >= 0),
  image_url TEXT,
  category VARCHAR(100),
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(tenant_id, barcode)
);

CREATE INDEX idx_products_tenant ON products(tenant_id);
CREATE INDEX idx_products_barcode ON products(tenant_id, barcode);
CREATE INDEX idx_products_name ON products USING gin(to_tsvector('arabic', name));

-- Invoices (per tenant)
CREATE TABLE invoices (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
  invoice_number VARCHAR(40) UNIQUE NOT NULL,
  total DECIMAL(10,2) NOT NULL,
  discount DECIMAL(10,2) DEFAULT 0,
  tax DECIMAL(10,2) DEFAULT 0,
  final_total DECIMAL(10,2) NOT NULL,
  customer_name VARCHAR(100),
  customer_phone VARCHAR(20),
  payment_method VARCHAR(50),
  status invoice_status DEFAULT 'paid',
  notes TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_invoices_tenant ON invoices(tenant_id);
CREATE INDEX idx_invoices_created ON invoices(tenant_id, created_at DESC);

-- Invoice items
CREATE TABLE invoice_items (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  invoice_id UUID NOT NULL REFERENCES invoices(id) ON DELETE CASCADE,
  product_id UUID REFERENCES products(id) ON DELETE SET NULL,
  product_name VARCHAR(200) NOT NULL,
  product_barcode VARCHAR(20),
  quantity INT NOT NULL CHECK (quantity > 0),
  price DECIMAL(10,2) NOT NULL,
  total DECIMAL(10,2) NOT NULL
);

CREATE INDEX idx_invoice_items_invoice ON invoice_items(invoice_id);

-- Debts
CREATE TABLE debts (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
  customer_name VARCHAR(100) NOT NULL,
  customer_phone VARCHAR(20) NOT NULL,
  amount DECIMAL(10,2) NOT NULL CHECK (amount > 0),
  paid_amount DECIMAL(10,2) DEFAULT 0,
  remaining_amount DECIMAL(10,2) NOT NULL,
  invoice_id UUID REFERENCES invoices(id) ON DELETE SET NULL,
  status debt_status DEFAULT 'pending',
  due_date DATE,
  notes TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_debts_tenant ON debts(tenant_id);
CREATE INDEX idx_debts_status ON debts(tenant_id, status);

-- Cashier sessions
CREATE TABLE cashier_sessions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
  opened_at TIMESTAMPTZ DEFAULT NOW(),
  closed_at TIMESTAMPTZ,
  opening_amount DECIMAL(10,2) DEFAULT 0,
  closing_amount DECIMAL(10,2),
  total_sales DECIMAL(10,2) DEFAULT 0,
  status VARCHAR(20) DEFAULT 'open'
);

CREATE INDEX idx_cashier_sessions_tenant ON cashier_sessions(tenant_id);

-- Developer logs (for the dev dashboard)
CREATE TABLE developer_logs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  action VARCHAR(50) NOT NULL,
  tenant_id UUID REFERENCES tenants(id) ON DELETE SET NULL,
  description TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_dev_logs_created ON developer_logs(created_at DESC);

-- =====================================================
-- 4. AUTO-UPDATE updated_at
-- =====================================================
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_tenants_updated_at
  BEFORE UPDATE ON tenants
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_products_updated_at
  BEFORE UPDATE ON products
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_invoices_updated_at
  BEFORE UPDATE ON invoices
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_debts_updated_at
  BEFORE UPDATE ON debts
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- =====================================================
-- 5. ROW LEVEL SECURITY
-- =====================================================
ALTER TABLE tenants ENABLE ROW LEVEL SECURITY;
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE invoices ENABLE ROW LEVEL SECURITY;
ALTER TABLE invoice_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE debts ENABLE ROW LEVEL SECURITY;
ALTER TABLE cashier_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE developer_logs ENABLE ROW LEVEL SECURITY;

-- Helper: get current tenant id (auth.uid)
CREATE OR REPLACE FUNCTION current_tenant_id()
RETURNS UUID AS $$
  SELECT auth.uid();
$$ LANGUAGE sql STABLE;

-- Helper: check if user is developer
CREATE OR REPLACE FUNCTION is_developer()
RETURNS BOOLEAN AS $$
  SELECT EXISTS (
    SELECT 1 FROM auth.users
    WHERE id = auth.uid()
    AND raw_user_meta_data->>'role' = 'developer'
  );
$$ LANGUAGE sql STABLE;

-- Tenants policies
CREATE POLICY "Tenant can view own profile"
  ON tenants FOR SELECT
  USING (id = current_tenant_id() OR is_developer());

CREATE POLICY "Tenant can update own profile"
  ON tenants FOR UPDATE
  USING (id = current_tenant_id())
  WITH CHECK (id = current_tenant_id());

CREATE POLICY "Developer can view all tenants"
  ON tenants FOR ALL
  USING (is_developer())
  WITH CHECK (is_developer());

-- Products policies
CREATE POLICY "Tenants see only own products"
  ON products FOR ALL
  USING (tenant_id = current_tenant_id() OR is_developer())
  WITH CHECK (tenant_id = current_tenant_id());

-- Invoices policies
CREATE POLICY "Tenants see only own invoices"
  ON invoices FOR ALL
  USING (tenant_id = current_tenant_id() OR is_developer())
  WITH CHECK (tenant_id = current_tenant_id());

-- Invoice items policies
CREATE POLICY "Tenants see own invoice items"
  ON invoice_items FOR ALL
  USING (
    invoice_id IN (
      SELECT id FROM invoices WHERE tenant_id = current_tenant_id()
    ) OR is_developer()
  )
  WITH CHECK (
    invoice_id IN (
      SELECT id FROM invoices WHERE tenant_id = current_tenant_id()
    )
  );

-- Debts policies
CREATE POLICY "Tenants see only own debts"
  ON debts FOR ALL
  USING (tenant_id = current_tenant_id() OR is_developer())
  WITH CHECK (tenant_id = current_tenant_id());

-- Cashier sessions policies
CREATE POLICY "Tenants see own sessions"
  ON cashier_sessions FOR ALL
  USING (tenant_id = current_tenant_id() OR is_developer())
  WITH CHECK (tenant_id = current_tenant_id());

-- Developer logs policies (only developer can access)
CREATE POLICY "Only developer can access logs"
  ON developer_logs FOR ALL
  USING (is_developer())
  WITH CHECK (is_developer());

-- =====================================================
-- 6. RPC FUNCTIONS
-- =====================================================

-- Atomic invoice creation
CREATE OR REPLACE FUNCTION create_invoice_with_items(
  p_invoice JSONB,
  p_items JSONB
)
RETURNS UUID AS $$
DECLARE
  v_invoice_id UUID;
BEGIN
  INSERT INTO invoices (
    id, tenant_id, invoice_number, total, discount, tax,
    final_total, customer_name, customer_phone, payment_method,
    status, notes
  ) VALUES (
    (p_invoice->>'id')::UUID,
    (p_invoice->>'tenant_id')::UUID,
    p_invoice->>'invoice_number',
    (p_invoice->>'total')::DECIMAL,
    COALESCE((p_invoice->>'discount')::DECIMAL, 0),
    COALESCE((p_invoice->>'tax')::DECIMAL, 0),
    (p_invoice->>'final_total')::DECIMAL,
    p_invoice->>'customer_name',
    p_invoice->>'customer_phone',
    p_invoice->>'payment_method',
    COALESCE((p_invoice->>'status')::invoice_status, 'paid'),
    p_invoice->>'notes'
  )
  RETURNING id INTO v_invoice_id;

  INSERT INTO invoice_items (
    id, invoice_id, product_id, product_name, product_barcode,
    quantity, price, total
  )
  SELECT
    (item->>'id')::UUID,
    v_invoice_id,
    (item->>'product_id')::UUID,
    item->>'product_name',
    item->>'product_barcode',
    (item->>'quantity')::INT,
    (item->>'price')::DECIMAL,
    (item->>'total')::DECIMAL
  FROM jsonb_array_elements(p_items) AS item;

  RETURN v_invoice_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Developer statistics
CREATE OR REPLACE FUNCTION get_developer_stats()
RETURNS JSON AS $$
  SELECT json_build_object(
    'total_tenants', (SELECT COUNT(*) FROM tenants),
    'active_count', (SELECT COUNT(*) FROM tenants WHERE subscription_status = 'active'),
    'suspended_count', (SELECT COUNT(*) FROM tenants WHERE subscription_status = 'suspended'),
    'expired_count', (SELECT COUNT(*) FROM tenants WHERE subscription_status = 'expired'),
    'total_invoices', (SELECT COUNT(*) FROM invoices),
    'total_products', (SELECT COUNT(*) FROM products),
    'total_debts', (SELECT COALESCE(SUM(remaining_amount), 0) FROM debts WHERE status != 'paid'),
    'monthly_revenue', (
      SELECT COUNT(*) * 5
      FROM tenants
      WHERE subscription_status = 'active'
    )
  );
$$ LANGUAGE sql STABLE SECURITY DEFINER;

-- Auto-expire subscriptions (call via cron / scheduled function)
CREATE OR REPLACE FUNCTION expire_subscriptions()
RETURNS void AS $$
BEGIN
  UPDATE tenants
  SET subscription_status = 'expired'
  WHERE subscription_status = 'active'
    AND subscription_end_date < NOW();
END;
$$ LANGUAGE plpgsql;

-- Handle new user signup -> create tenant
CREATE OR REPLACE FUNCTION handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.tenants (id, store_name, email, phone)
  VALUES (
    NEW.id,
    COALESCE(NEW.raw_user_meta_data->>'store_name', 'محل جديد'),
    NEW.email,
    COALESCE(NEW.raw_user_meta_data->>'phone', '')
  )
  ON CONFLICT (id) DO NOTHING;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION handle_new_user();