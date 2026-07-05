-- Seeding initial database categories for CashControl

INSERT INTO "categories" ("id", "nom", "type", "couleur", "icone") VALUES
('cat-1', 'Alimentation', 'expense', '#EF4444', 'restaurant'),
('cat-2', 'Transport', 'expense', '#3B82F6', 'directions_car'),
('cat-3', 'Logement', 'expense', '#F59E0B', 'home'),
('cat-4', 'Loisirs', 'expense', '#8B5CF6', 'sports_esports'),
('cat-5', 'Santé', 'expense', '#EC4899', 'medical_services'),
('cat-6', 'Salaire', 'income', '#10B981', 'payments'),
('cat-7', 'Investissement', 'income', '#06B6D4', 'trending_up'),
('cat-8', 'Cadeau/Prime', 'income', '#F43F5E', 'redeem')
ON CONFLICT ("id") DO NOTHING;
