-- AI Comprehensive Nutrient Tracking System
-- PostgreSQL Database Schema

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Users table
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    -- User preferences and profile
    age INTEGER,
    height_cm DECIMAL(5,2),
    weight_kg DECIMAL(5,2),
    gender VARCHAR(20),
    activity_level VARCHAR(20), -- sedentary, lightly_active, moderately_active, very_active, extra_active
    health_goals TEXT[], -- weight_loss, muscle_gain, maintenance, etc.
    dietary_preferences TEXT[], -- vegetarian, vegan, keto, paleo, etc.
    allergies TEXT[]
);

-- Food entries table
CREATE TABLE food_entries (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    -- Input data
    raw_input TEXT NOT NULL,
    parsed_items JSONB, -- Array of parsed food items with quantities
    -- Timestamp
    consumed_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    logged_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    
    -- Macronutrients
    calories DECIMAL(10,2) NOT NULL DEFAULT 0,
    protein_g DECIMAL(8,3) NOT NULL DEFAULT 0,
    carbohydrates_g DECIMAL(8,3) NOT NULL DEFAULT 0,
    fiber_g DECIMAL(8,3) NOT NULL DEFAULT 0,
    sugars_g DECIMAL(8,3) NOT NULL DEFAULT 0,
    added_sugars_g DECIMAL(8,3) DEFAULT 0,
    total_fat_g DECIMAL(8,3) NOT NULL DEFAULT 0,
    saturated_fat_g DECIMAL(8,3) NOT NULL DEFAULT 0,
    unsaturated_fat_g DECIMAL(8,3) NOT NULL DEFAULT 0,
    monounsaturated_fat_g DECIMAL(8,3) DEFAULT 0,
    polyunsaturated_fat_g DECIMAL(8,3) DEFAULT 0,
    trans_fat_g DECIMAL(8,3) DEFAULT 0,
    
    -- Micronutrients (Vitamins)
    vitamin_a_mcg DECIMAL(10,3) DEFAULT 0,
    vitamin_b1_mg DECIMAL(8,4) DEFAULT 0,
    vitamin_b2_mg DECIMAL(8,4) DEFAULT 0,
    vitamin_b3_mg DECIMAL(8,4) DEFAULT 0,
    vitamin_b5_mg DECIMAL(8,4) DEFAULT 0,
    vitamin_b6_mg DECIMAL(8,4) DEFAULT 0,
    vitamin_b7_mcg DECIMAL(10,3) DEFAULT 0,
    vitamin_b9_mcg DECIMAL(10,3) DEFAULT 0,
    vitamin_b12_mcg DECIMAL(8,4) DEFAULT 0,
    vitamin_c_mg DECIMAL(8,3) DEFAULT 0,
    vitamin_d_mcg DECIMAL(8,3) DEFAULT 0,
    vitamin_e_mg DECIMAL(8,3) DEFAULT 0,
    vitamin_k_mcg DECIMAL(8,3) DEFAULT 0,
    
    -- Micronutrients (Minerals)
    calcium_mg DECIMAL(10,3) DEFAULT 0,
    iron_mg DECIMAL(8,3) DEFAULT 0,
    magnesium_mg DECIMAL(10,3) DEFAULT 0,
    phosphorus_mg DECIMAL(10,3) DEFAULT 0,
    potassium_mg DECIMAL(10,3) DEFAULT 0,
    sodium_mg DECIMAL(10,3) DEFAULT 0,
    zinc_mg DECIMAL(8,3) DEFAULT 0,
    copper_mg DECIMAL(8,3) DEFAULT 0,
    manganese_mg DECIMAL(8,3) DEFAULT 0,
    selenium_mcg DECIMAL(10,3) DEFAULT 0,
    
    -- Extended nutrients
    cholesterol_mg DECIMAL(8,3) DEFAULT 0,
    water_g DECIMAL(8,3) DEFAULT 0,
    glycemic_load DECIMAL(6,2) DEFAULT 0,
    omega_3_g DECIMAL(8,3) DEFAULT 0,
    omega_6_g DECIMAL(8,3) DEFAULT 0,
    
    -- Amino acids (from protein sources)
    amino_acids JSONB, -- Profile of essential amino acids
    
    -- Metadata
    confidence_score DECIMAL(3,2) DEFAULT 0.8, -- 0-1 confidence in estimation
    meal_type VARCHAR(20), -- breakfast, lunch, dinner, snack, etc.
    source VARCHAR(50) DEFAULT 'user_input', -- user_input, barcode_scan, recipe, etc.
    notes TEXT,
    
    -- Indexes for performance
    INDEX idx_user_timestamp (user_id, consumed_at),
    INDEX idx_consumed_at (consumed_at),
    INDEX idx_meal_type (user_id, meal_type, consumed_at)
);

-- Daily nutrient summaries (materialized view or summary table)
CREATE TABLE daily_nutrient_summary (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    date DATE NOT NULL,
    
    -- Same nutrient fields as food_entries for aggregation
    calories DECIMAL(10,2) DEFAULT 0,
    protein_g DECIMAL(8,3) DEFAULT 0,
    carbohydrates_g DECIMAL(8,3) DEFAULT 0,
    fiber_g DECIMAL(8,3) DEFAULT 0,
    sugars_g DECIMAL(8,3) DEFAULT 0,
    added_sugars_g DECIMAL(8,3) DEFAULT 0,
    total_fat_g DECIMAL(8,3) DEFAULT 0,
    saturated_fat_g DECIMAL(8,3) DEFAULT 0,
    unsaturated_fat_g DECIMAL(8,3) DEFAULT 0,
    monounsaturated_fat_g DECIMAL(8,3) DEFAULT 0,
    polyunsaturated_fat_g DECIMAL(8,3) DEFAULT 0,
    trans_fat_g DECIMAL(8,3) DEFAULT 0,
    
    -- Vitamins
    vitamin_a_mcg DECIMAL(10,3) DEFAULT 0,
    vitamin_b1_mg DECIMAL(8,4) DEFAULT 0,
    vitamin_b2_mg DECIMAL(8,4) DEFAULT 0,
    vitamin_b3_mg DECIMAL(8,4) DEFAULT 0,
    vitamin_b5_mg DECIMAL(8,4) DEFAULT 0,
    vitamin_b6_mg DECIMAL(8,4) DEFAULT 0,
    vitamin_b7_mcg DECIMAL(10,3) DEFAULT 0,
    vitamin_b9_mcg DECIMAL(10,3) DEFAULT 0,
    vitamin_b12_mcg DECIMAL(8,4) DEFAULT 0,
    vitamin_c_mg DECIMAL(8,3) DEFAULT 0,
    vitamin_d_mcg DECIMAL(8,3) DEFAULT 0,
    vitamin_e_mg DECIMAL(8,3) DEFAULT 0,
    vitamin_k_mcg DECIMAL(8,3) DEFAULT 0,
    
    -- Minerals
    calcium_mg DECIMAL(10,3) DEFAULT 0,
    iron_mg DECIMAL(8,3) DEFAULT 0,
    magnesium_mg DECIMAL(10,3) DEFAULT 0,
    phosphorus_mg DECIMAL(10,3) DEFAULT 0,
    potassium_mg DECIMAL(10,3) DEFAULT 0,
    sodium_mg DECIMAL(10,3) DEFAULT 0,
    zinc_mg DECIMAL(8,3) DEFAULT 0,
    copper_mg DECIMAL(8,3) DEFAULT 0,
    manganese_mg DECIMAL(8,3) DEFAULT 0,
    selenium_mcg DECIMAL(10,3) DEFAULT 0,
    
    -- Extended
    cholesterol_mg DECIMAL(8,3) DEFAULT 0,
    water_g DECIMAL(8,3) DEFAULT 0,
    glycemic_load DECIMAL(6,2) DEFAULT 0,
    omega_3_g DECIMAL(8,3) DEFAULT 0,
    omega_6_g DECIMAL(8,3) DEFAULT 0,
    
    -- Metadata
    entry_count INTEGER DEFAULT 0,
    UNIQUE(user_id, date),
    INDEX idx_user_date (user_id, date)
);

-- Weekly nutrient summaries
CREATE TABLE weekly_nutrient_summary (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    week_start_date DATE NOT NULL, -- Monday of the week
    
    -- Aggregated nutrient fields (same structure as daily)
    calories DECIMAL(10,2) DEFAULT 0,
    protein_g DECIMAL(8,3) DEFAULT 0,
    carbohydrates_g DECIMAL(8,3) DEFAULT 0,
    fiber_g DECIMAL(8,3) DEFAULT 0,
    sugars_g DECIMAL(8,3) DEFAULT 0,
    added_sugars_g DECIMAL(8,3) DEFAULT 0,
    total_fat_g DECIMAL(8,3) DEFAULT 0,
    saturated_fat_g DECIMAL(8,3) DEFAULT 0,
    unsaturated_fat_g DECIMAL(8,3) DEFAULT 0,
    monounsaturated_fat_g DECIMAL(8,3) DEFAULT 0,
    polyunsaturated_fat_g DECIMAL(8,3) DEFAULT 0,
    trans_fat_g DECIMAL(8,3) DEFAULT 0,
    
    -- Vitamins
    vitamin_a_mcg DECIMAL(10,3) DEFAULT 0,
    vitamin_b1_mg DECIMAL(8,4) DEFAULT 0,
    vitamin_b2_mg DECIMAL(8,4) DEFAULT 0,
    vitamin_b3_mg DECIMAL(8,4) DEFAULT 0,
    vitamin_b5_mg DECIMAL(8,4) DEFAULT 0,
    vitamin_b6_mg DECIMAL(8,4) DEFAULT 0,
    vitamin_b7_mcg DECIMAL(10,3) DEFAULT 0,
    vitamin_b9_mcg DECIMAL(10,3) DEFAULT 0,
    vitamin_b12_mcg DECIMAL(8,4) DEFAULT 0,
    vitamin_c_mg DECIMAL(8,3) DEFAULT 0,
    vitamin_d_mcg DECIMAL(8,3) DEFAULT 0,
    vitamin_e_mg DECIMAL(8,3) DEFAULT 0,
    vitamin_k_mcg DECIMAL(8,3) DEFAULT 0,
    
    -- Minerals
    calcium_mg DECIMAL(10,3) DEFAULT 0,
    iron_mg DECIMAL(8,3) DEFAULT 0,
    magnesium_mg DECIMAL(10,3) DEFAULT 0,
    phosphorus_mg DECIMAL(10,3) DEFAULT 0,
    potassium_mg DECIMAL(10,3) DEFAULT 0,
    sodium_mg DECIMAL(10,3) DEFAULT 0,
    zinc_mg DECIMAL(8,3) DEFAULT 0,
    copper_mg DECIMAL(8,3) DEFAULT 0,
    manganese_mg DECIMAL(8,3) DEFAULT 0,
    selenium_mcg DECIMAL(10,3) DEFAULT 0,
    
    -- Extended
    cholesterol_mg DECIMAL(8,3) DEFAULT 0,
    water_g DECIMAL(8,3) DEFAULT 0,
    glycemic_load DECIMAL(6,2) DEFAULT 0,
    omega_3_g DECIMAL(8,3) DEFAULT 0,
    omega_6_g DECIMAL(8,3) DEFAULT 0,
    
    -- Metadata
    entry_count INTEGER DEFAULT 0,
    day_counts JSONB, -- Per-day breakdown
    UNIQUE(user_id, week_start_date),
    INDEX idx_user_week (user_id, week_start_date)
);

-- Food database cache (for faster lookups)
CREATE TABLE food_database (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    food_name VARCHAR(255) NOT NULL,
    brand VARCHAR(255),
    category VARCHAR(100),
    -- Nutrients per 100g or standard serving
    calories_per_100g DECIMAL(8,2),
    protein_per_100g DECIMAL(6,3),
    carbs_per_100g DECIMAL(6,3),
    fat_per_100g DECIMAL(6,3),
    fiber_per_100g DECIMAL(6,3),
    sugar_per_100g DECIMAL(6,3),
    -- Micronutrients per 100g
    vitamin_a_mcg_per_100g DECIMAL(10,3),
    vitamin_c_mg_per_100g DECIMAL(8,3),
    vitamin_d_mcg_per_100g DECIMAL(8,3),
    vitamin_e_mg_per_100g DECIMAL(8,3),
    vitamin_k_mcg_per_100g DECIMAL(8,3),
    vitamin_b1_mg_per_100g DECIMAL(8,4),
    vitamin_b2_mg_per_100g DECIMAL(8,4),
    vitamin_b3_mg_per_100g DECIMAL(8,4),
    vitamin_b6_mg_per_100g DECIMAL(8,4),
    vitamin_b12_mcg_per_100g DECIMAL(8,4),
    folate_mcg_per_100g DECIMAL(10,3),
    calcium_mg_per_100g DECIMAL(10,3),
    iron_mg_per_100g DECIMAL(8,3),
    magnesium_mg_per_100g DECIMAL(10,3),
    phosphorus_mg_per_100g DECIMAL(10,3),
    potassium_mg_per_100g DECIMAL(10,3),
    sodium_mg_per_100g DECIMAL(10,3),
    zinc_mg_per_100g DECIMAL(8,3),
    -- Created/updated timestamps
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    source VARCHAR(100) DEFAULT 'USDA', -- USDA, EFSA, etc.
    UNIQUE(food_name, brand)
);

-- Indexes for food database
CREATE INDEX idx_food_name ON food_database(food_name);
CREATE INDEX idx_food_category ON food_database(category);

-- Meal templates / learned patterns
CREATE TABLE meal_templates (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    template_name VARCHAR(100) NOT NULL,
    -- Pattern: e.g., {"apple": 1, "eggs": 2, "toast": 2}
    food_pattern JSONB NOT NULL,
    -- Nutritional profile of the template
    avg_calories DECIMAL(10,2),
    avg_protein_g DECIMAL(8,3),
    avg_carbs_g DECIMAL(8,3),
    avg_fat_g DECIMAL(8,3),
    -- Usage statistics
    usage_count INTEGER DEFAULT 0,
    last_used TIMESTAMP WITH ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, template_name)
);

-- Insert some common foods for initial database
INSERT INTO food_database (food_name, brand, category, calories_per_100g, protein_per_100g, carbs_per_100g, fat_per_100g, fiber_per_100g, sugar_per_100g) VALUES
('Apple', NULL, 'Fruit', 52, 0.3, 14, 0.2, 2.4, 10),
('Banana', NULL, 'Fruit', 89, 1.1, 23, 0.3, 2.6, 12),
('Egg', NULL, 'Protein', 155, 13, 1.1, 11, 0, 1.1),
('Chicken Breast', NULL, 'Protein', 165, 31, 0, 3.6, 0, 0),
('White Rice', NULL, 'Grain', 130, 2.7, 28, 0.3, 0.4, 0.1),
('Brown Rice', NULL, 'Grain', 112, 2.6, 23, 0.9, 1.8, 0.4),
('Whole Wheat Bread', NULL, 'Bakery', 247, 13, 41, 4.2, 6, 6),
('White Bread', NULL, 'Bakery', 265, 9, 49, 3.2, 2.7, 5),
('Milk (whole)', NULL, 'Dairy', 61, 3.2, 4.8, 3.3, 0, 5.1),
('Almonds', NULL, 'Nut', 579, 21, 22, 50, 12, 4.3),
('Spinach', NULL, 'Vegetable', 23, 2.9, 3.6, 0.4, 2.2, 0.4),
('Broccoli', NULL, 'Vegetable', 34, 2.8, 7, 0.4, 2.6, 1.7),
('Carrot', NULL, 'Vegetable', 41, 0.9, 10, 0.2, 2.8, 4.7),
('Salmon', NULL, 'Fish', 208, 20, 0, 13, 0, 0),
('Olive Oil', NULL, 'Fat', 884, 0, 0, 100, 0, 0),
('Water', NULL, 'Beverage', 0, 0, 0, 0, 0, 0)
ON CONFLICT DO NOTHING;

-- Create updated_at triggers
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

DROP TRIGGER IF EXISTS update_users_updated_at ON users;
CREATE TRIGGER update_users_updated_at
    BEFORE UPDATE ON users
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_food_database_updated_at ON food_database;
CREATE TRIGGER update_food_database_updated_at
    BEFORE UPDATE ON food_database
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- Views for easy querying
CREATE VIEW v_user_daily_nutrients AS
SELECT 
    u.id as user_id,
    u.username,
    dns.date,
    dns.calories,
    dns.protein_g,
    dns.carbohydrates_g,
    dns.fat_g,
    dns.fiber_g,
    dns.sugars_g,
    dns.sodium_mg,
    dns.vitamin_c_mg,
    dns.vitamin_d_mcg,
    dns.calcium_mg,
    dns.iron_mg,
    dns.potassium_mg,
    dns.entry_count
FROM users u
JOIN daily_nutrient_summary dns ON u.id = dns.user_id
ORDER BY dns.date DESC;

-- Comments
COMMENT ON TABLE users IS 'Stores user profile information and preferences';
COMMENT ON TABLE food_entries IS 'Individual food consumption records with complete nutritional breakdown';
COMMENT ON TABLE daily_nutrient_summary IS 'Pre-aggregated daily nutrient totals for fast querying';
COMMENT ON TABLE weekly_nutrient_summary IS 'Pre-aggregated weekly nutrient totals for trend analysis';
COMMENT ON TABLE food_database IS 'Cached nutritional information for common foods';
COMMENT ON TABLE meal_templates IS 'Learned food patterns and frequent meals for each user';
COMMENT ON VIEW v_user_daily_nutrients IS 'Simplified view of daily nutrients for dashboard display';
