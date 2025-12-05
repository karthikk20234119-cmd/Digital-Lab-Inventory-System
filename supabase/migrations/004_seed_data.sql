-- Seed Data for Digital Lab Inventory System
-- Initial departments, categories, and admin user setup

-- Insert Departments
INSERT INTO departments (id, name, code, description, is_active) VALUES
    ('00000000-0000-0000-0000-000000000001', 'Forge Lab', 'FORGE', 'Primary Forge Lab Department', true),
    ('00000000-0000-0000-0000-000000000002', 'Computer Science Engineering', 'CSE', 'CSE Department', true),
    ('00000000-0000-0000-0000-000000000003', 'Electrical and Electronics Engineering', 'EEE', 'EEE Department', true),
    ('00000000-0000-0000-0000-000000000004', 'Civil Engineering', 'CIVIL', 'Civil Engineering Department', true),
    ('00000000-0000-0000-0000-000000000005', 'Mechanical Engineering', 'MECH', 'Mechanical Engineering Department', true),
    ('00000000-0000-0000-0000-000000000006', 'Web Development', 'WEB', 'Web Development Department', true),
    ('00000000-0000-0000-0000-000000000007', 'Plastic Engineering', 'PLASTIC', 'Plastic Engineering Department', true),
    ('00000000-0000-0000-0000-000000000008', 'Polymer Engineering', 'POLYMER', 'Polymer Engineering Department', true)
ON CONFLICT (id) DO NOTHING;

-- Insert Asset Categories
INSERT INTO asset_categories (id, name, code, description, is_active) VALUES
    ('10000000-0000-0000-0000-000000000001', 'Electronics', 'ELEC', 'Electronic equipment and devices', true),
    ('10000000-0000-0000-0000-000000000002', 'Computers', 'COMP', 'Computer systems and accessories', true),
    ('10000000-0000-0000-0000-000000000003', 'Laboratory Equipment', 'LAB', 'Laboratory instruments and equipment', true),
    ('10000000-0000-0000-0000-000000000004', 'Chemicals', 'CHEM', 'Chemical substances and reagents', true),
    ('10000000-0000-0000-0000-000000000005', 'Tools', 'TOOL', 'Hand tools and power tools', true),
    ('10000000-0000-0000-0000-000000000006', 'Furniture', 'FURN', 'Lab furniture and fixtures', true),
    ('10000000-0000-0000-0000-000000000007', 'Safety Equipment', 'SAFE', 'Safety gear and equipment', true),
    ('10000000-0000-0000-0000-000000000008', 'Measuring Instruments', 'MEAS', 'Measurement and testing instruments', true),
    ('10000000-0000-0000-0000-000000000009', 'Consumables', 'CONS', 'Consumable supplies', true),
    ('10000000-0000-0000-0000-000000000010', 'Software', 'SOFT', 'Software licenses and applications', true)
ON CONFLICT (id) DO NOTHING;

-- Note: User profiles will be created through Supabase Auth
-- The admin user should be created via the Flutter app or Supabase dashboard
-- This is a placeholder structure

-- Create a function to initialize admin user (to be called after auth user creation)
CREATE OR REPLACE FUNCTION initialize_admin_profile(
    p_user_id UUID,
    p_email VARCHAR,
    p_first_name VARCHAR,
    p_last_name VARCHAR
)
RETURNS UUID AS $$
DECLARE
    v_forge_lab_id UUID;
BEGIN
    -- Get Forge Lab department ID
    SELECT id INTO v_forge_lab_id
    FROM departments
    WHERE code = 'FORGE'
    LIMIT 1;
    
    -- Insert or update user profile
    INSERT INTO user_profiles (
        id,
        email,
        first_name,
        last_name,
        role,
        department_id,
        is_active
    ) VALUES (
        p_user_id,
        p_email,
        p_first_name,
        p_last_name,
        'Admin'::user_role,
        v_forge_lab_id,
        true
    )
    ON CONFLICT (id) DO UPDATE SET
        email = EXCLUDED.email,
        first_name = EXCLUDED.first_name,
        last_name = EXCLUDED.last_name,
        role = 'Admin'::user_role,
        department_id = EXCLUDED.department_id,
        updated_at = NOW();
    
    RETURN p_user_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Create sample asset categories hierarchy (subcategories)
INSERT INTO asset_categories (id, name, code, description, parent_id, is_active) VALUES
    ('20000000-0000-0000-0000-000000000001', 'Laptops', 'LAPTOP', 'Laptop computers', '10000000-0000-0000-0000-000000000002', true),
    ('20000000-0000-0000-0000-000000000002', 'Desktops', 'DESKTOP', 'Desktop computers', '10000000-0000-0000-0000-000000000002', true),
    ('20000000-0000-0000-0000-000000000003', 'Microscopes', 'MICRO', 'Microscopes and related equipment', '10000000-0000-0000-0000-000000000003', true),
    ('20000000-0000-0000-0000-000000000004', 'Reagents', 'REAG', 'Laboratory reagents', '10000000-0000-0000-0000-000000000004', true),
    ('20000000-0000-0000-0000-000000000005', 'Solvents', 'SOLV', 'Chemical solvents', '10000000-0000-0000-0000-000000000004', true)
ON CONFLICT (id) DO NOTHING;

