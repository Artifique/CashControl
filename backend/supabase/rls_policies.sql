-- CashControl — Politiques RLS Supabase (mise à jour)
-- Exécuter dans le SQL Editor Supabase après `npx prisma db push`

ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE incomes ENABLE ROW LEVEL SECURITY;
ALTER TABLE expenses ENABLE ROW LEVEL SECURITY;
ALTER TABLE budgets ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE payment_reminders ENABLE ROW LEVEL SECURITY;

-- Helper : vérifie si l'utilisateur courant est admin
CREATE OR REPLACE FUNCTION is_admin() RETURNS boolean AS $$
  SELECT EXISTS (SELECT 1 FROM users WHERE id = auth.uid()::text AND role = 'admin');
$$ LANGUAGE sql SECURITY DEFINER STABLE;

-- ─── USERS ─────────────────────────────────────────────────────────────────
DROP POLICY IF EXISTS "users_select_own" ON users;
DROP POLICY IF EXISTS "users_select_admin" ON users;
DROP POLICY IF EXISTS "users_insert_own" ON users;
DROP POLICY IF EXISTS "users_update_own" ON users;
DROP POLICY IF EXISTS "users_update_admin" ON users;
DROP POLICY IF EXISTS "users_delete_admin" ON users;

CREATE POLICY "users_select_own" ON users FOR SELECT TO authenticated USING (auth.uid()::text = id);
CREATE POLICY "users_select_admin" ON users FOR SELECT TO authenticated USING (is_admin());
CREATE POLICY "users_insert_own" ON users FOR INSERT TO authenticated WITH CHECK (auth.uid()::text = id);
CREATE POLICY "users_update_own" ON users FOR UPDATE TO authenticated USING (auth.uid()::text = id) WITH CHECK (auth.uid()::text = id);
CREATE POLICY "users_update_admin" ON users FOR UPDATE TO authenticated USING (is_admin());
CREATE POLICY "users_delete_admin" ON users FOR DELETE TO authenticated USING (is_admin());

-- ─── CATEGORIES ──────────────────────────────────────────────────────────────
DROP POLICY IF EXISTS "categories_select" ON categories;
DROP POLICY IF EXISTS "categories_insert_own" ON categories;
DROP POLICY IF EXISTS "categories_update_own" ON categories;
DROP POLICY IF EXISTS "categories_delete_own" ON categories;

CREATE POLICY "categories_select" ON categories FOR SELECT TO authenticated
  USING ("userId" IS NULL OR "userId" = auth.uid()::text);

CREATE POLICY "categories_insert_own" ON categories FOR INSERT TO authenticated
  WITH CHECK ("userId" = auth.uid()::text);

CREATE POLICY "categories_update_own" ON categories FOR UPDATE TO authenticated
  USING ("userId" = auth.uid()::text) WITH CHECK ("userId" = auth.uid()::text);

CREATE POLICY "categories_delete_own" ON categories FOR DELETE TO authenticated
  USING ("userId" = auth.uid()::text);

-- ─── INCOMES ───────────────────────────────────────────────────────────────
DROP POLICY IF EXISTS "incomes_select_own" ON incomes;
DROP POLICY IF EXISTS "incomes_select_admin" ON incomes;
DROP POLICY IF EXISTS "incomes_insert_own" ON incomes;
DROP POLICY IF EXISTS "incomes_update_own" ON incomes;
DROP POLICY IF EXISTS "incomes_delete_own" ON incomes;
DROP POLICY IF EXISTS "incomes_delete_admin" ON incomes;

CREATE POLICY "incomes_select_own" ON incomes FOR SELECT TO authenticated USING (auth.uid()::text = "userId");
CREATE POLICY "incomes_select_admin" ON incomes FOR SELECT TO authenticated USING (is_admin());
CREATE POLICY "incomes_insert_own" ON incomes FOR INSERT TO authenticated WITH CHECK (auth.uid()::text = "userId");
CREATE POLICY "incomes_update_own" ON incomes FOR UPDATE TO authenticated USING (auth.uid()::text = "userId") WITH CHECK (auth.uid()::text = "userId");
CREATE POLICY "incomes_delete_own" ON incomes FOR DELETE TO authenticated USING (auth.uid()::text = "userId");
CREATE POLICY "incomes_delete_admin" ON incomes FOR DELETE TO authenticated USING (is_admin());

-- ─── EXPENSES ──────────────────────────────────────────────────────────────
DROP POLICY IF EXISTS "expenses_select_own" ON expenses;
DROP POLICY IF EXISTS "expenses_select_admin" ON expenses;
DROP POLICY IF EXISTS "expenses_insert_own" ON expenses;
DROP POLICY IF EXISTS "expenses_update_own" ON expenses;
DROP POLICY IF EXISTS "expenses_delete_own" ON expenses;
DROP POLICY IF EXISTS "expenses_delete_admin" ON expenses;

CREATE POLICY "expenses_select_own" ON expenses FOR SELECT TO authenticated USING (auth.uid()::text = "userId");
CREATE POLICY "expenses_select_admin" ON expenses FOR SELECT TO authenticated USING (is_admin());
CREATE POLICY "expenses_insert_own" ON expenses FOR INSERT TO authenticated WITH CHECK (auth.uid()::text = "userId");
CREATE POLICY "expenses_update_own" ON expenses FOR UPDATE TO authenticated USING (auth.uid()::text = "userId") WITH CHECK (auth.uid()::text = "userId");
CREATE POLICY "expenses_delete_own" ON expenses FOR DELETE TO authenticated USING (auth.uid()::text = "userId");
CREATE POLICY "expenses_delete_admin" ON expenses FOR DELETE TO authenticated USING (is_admin());

-- ─── BUDGETS ───────────────────────────────────────────────────────────────
DROP POLICY IF EXISTS "budgets_select_own" ON budgets;
DROP POLICY IF EXISTS "budgets_insert_own" ON budgets;
DROP POLICY IF EXISTS "budgets_update_own" ON budgets;
DROP POLICY IF EXISTS "budgets_delete_own" ON budgets;
DROP POLICY IF EXISTS "budgets_delete_admin" ON budgets;

CREATE POLICY "budgets_select_own" ON budgets FOR SELECT TO authenticated USING (auth.uid()::text = "userId");
CREATE POLICY "budgets_insert_own" ON budgets FOR INSERT TO authenticated WITH CHECK (auth.uid()::text = "userId");
CREATE POLICY "budgets_update_own" ON budgets FOR UPDATE TO authenticated USING (auth.uid()::text = "userId") WITH CHECK (auth.uid()::text = "userId");
CREATE POLICY "budgets_delete_own" ON budgets FOR DELETE TO authenticated USING (auth.uid()::text = "userId");
CREATE POLICY "budgets_delete_admin" ON budgets FOR DELETE TO authenticated USING (is_admin());

-- ─── NOTIFICATIONS ─────────────────────────────────────────────────────────
DROP POLICY IF EXISTS "notifications_select_own" ON notifications;
DROP POLICY IF EXISTS "notifications_insert_own" ON notifications;
DROP POLICY IF EXISTS "notifications_update_own" ON notifications;
DROP POLICY IF EXISTS "notifications_delete_own" ON notifications;
DROP POLICY IF EXISTS "notifications_delete_admin" ON notifications;

CREATE POLICY "notifications_select_own" ON notifications FOR SELECT TO authenticated USING (auth.uid()::text = "userId");
CREATE POLICY "notifications_insert_own" ON notifications FOR INSERT TO authenticated WITH CHECK (auth.uid()::text = "userId");
CREATE POLICY "notifications_update_own" ON notifications FOR UPDATE TO authenticated USING (auth.uid()::text = "userId") WITH CHECK (auth.uid()::text = "userId");
CREATE POLICY "notifications_delete_own" ON notifications FOR DELETE TO authenticated USING (auth.uid()::text = "userId");
CREATE POLICY "notifications_delete_admin" ON notifications FOR DELETE TO authenticated USING (is_admin());

-- ─── PAYMENT REMINDERS ───────────────────────────────────────────────────────
DROP POLICY IF EXISTS "reminders_select_own" ON payment_reminders;
DROP POLICY IF EXISTS "reminders_insert_own" ON payment_reminders;
DROP POLICY IF EXISTS "reminders_update_own" ON payment_reminders;
DROP POLICY IF EXISTS "reminders_delete_own" ON payment_reminders;

CREATE POLICY "reminders_select_own" ON payment_reminders FOR SELECT TO authenticated USING (auth.uid()::text = "userId");
CREATE POLICY "reminders_insert_own" ON payment_reminders FOR INSERT TO authenticated WITH CHECK (auth.uid()::text = "userId");
CREATE POLICY "reminders_update_own" ON payment_reminders FOR UPDATE TO authenticated USING (auth.uid()::text = "userId") WITH CHECK (auth.uid()::text = "userId");
CREATE POLICY "reminders_delete_own" ON payment_reminders FOR DELETE TO authenticated USING (auth.uid()::text = "userId");
