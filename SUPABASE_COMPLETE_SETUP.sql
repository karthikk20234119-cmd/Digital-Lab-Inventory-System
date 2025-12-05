-- ============================================
-- COMPLETE SUPABASE DATABASE SETUP
-- Digital Lab Inventory System
-- ============================================
-- Run this entire file in Supabase SQL Editor
-- Project: cgmegogqrnodygkqrunm
-- URL: https://cgmegogqrnodygkqrunm.supabase.co
-- ============================================

-- ============================================
-- PART 1: INITIAL SCHEMA
-- ============================================

-- Enable required extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Departments table
CREATE TABLE IF NOT EXISTS departments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(100) NOT NULL UNIQUE,
    code VARCHAR(20) NOT NULL UNIQUE,
    description TEXT,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    deleted_at TIMESTAMP WITH TIME ZONE
);

-- User roles enum
DO $$ BEGIN
    CREATE TYPE user_role AS ENUM ('Admin', 'Staff', 'Student', 'Technician', 'SystemAI');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

-- Users table (extends Supabase auth.users)
CREATE TABLE IF NOT EXISTS user_profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    email VARCHAR(255) NOT NULL UNIQUE,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    role user_role NOT NULL DEFAULT 'Student',
    department_id UUID REFERENCES departments(id),
    phone VARCHAR(20),
    avatar_url TEXT,
    is_active BOOLEAN DEFAULT true,
    mfa_enabled BOOLEAN DEFAULT false,
    mfa_secret TEXT,
    last_login_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    deleted_at TIMESTAMP WITH TIME ZONE
);

-- Asset categories
CREATE TABLE IF NOT EXISTS asset_categories (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(100) NOT NULL,
    code VARCHAR(50) NOT NULL UNIQUE,
    description TEXT,
    parent_id UUID REFERENCES asset_categories(id),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    deleted_at TIMESTAMP WITH TIME ZONE
);

-- Asset types enum
DO $$ BEGIN
    CREATE TYPE asset_type AS ENUM ('Durable', 'Consumable');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

-- Asset status enum
DO $$ BEGIN
    CREATE TYPE asset_status AS ENUM ('Available', 'Issued', 'Maintenance', 'Disposed', 'Reserved');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

-- Assets table
CREATE TABLE IF NOT EXISTS assets (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    description TEXT,
    asset_code VARCHAR(100) NOT NULL UNIQUE,
    category_id UUID REFERENCES asset_categories(id),
    department_id UUID REFERENCES departments(id) NOT NULL,
    type asset_type NOT NULL,
    status asset_status NOT NULL DEFAULT 'Available',
    manufacturer VARCHAR(255),
    model_number VARCHAR(100),
    serial_number VARCHAR(100),
    purchase_date DATE,
    purchase_cost DECIMAL(12, 2),
    current_value DECIMAL(12, 2),
    location VARCHAR(255),
    image_url TEXT,
    qr_code_data TEXT,
    qr_code_signature TEXT,
    qr_generated_at TIMESTAMP WITH TIME ZONE,
    stock_quantity INTEGER DEFAULT 1,
    min_stock_level INTEGER DEFAULT 0,
    max_stock_level INTEGER,
    unit_of_measure VARCHAR(50),
    expiry_date DATE,
    warranty_expiry DATE,
    notes TEXT,
    metadata JSONB,
    created_by UUID REFERENCES user_profiles(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    deleted_at TIMESTAMP WITH TIME ZONE
);

-- Chemicals table (specialized assets)
CREATE TABLE IF NOT EXISTS chemicals (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    asset_id UUID REFERENCES assets(id) ON DELETE CASCADE,
    cas_number VARCHAR(50),
    molecular_formula VARCHAR(100),
    molecular_weight DECIMAL(10, 2),
    hazard_classification TEXT[],
    ghs_pictograms TEXT[],
    hazard_statements TEXT[],
    precautionary_statements TEXT[],
    sds_file_url TEXT,
    sds_version VARCHAR(20),
    storage_conditions TEXT,
    ventilation_required BOOLEAN DEFAULT false,
    ventilation_index INTEGER DEFAULT 0,
    incompatibility_notes TEXT,
    disposal_procedure TEXT,
    emergency_contact TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    deleted_at TIMESTAMP WITH TIME ZONE
);

-- Borrow requests table
CREATE TABLE IF NOT EXISTS borrow_requests (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    asset_id UUID REFERENCES assets(id) NOT NULL,
    requested_by UUID REFERENCES user_profiles(id) NOT NULL,
    department_id UUID REFERENCES departments(id) NOT NULL,
    purpose TEXT,
    expected_return_date DATE,
    status VARCHAR(50) NOT NULL DEFAULT 'Pending',
    approval_required BOOLEAN DEFAULT true,
    approved_by UUID REFERENCES user_profiles(id),
    approved_at TIMESTAMP WITH TIME ZONE,
    rejection_reason TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    deleted_at TIMESTAMP WITH TIME ZONE
);

-- Approval workflow table
CREATE TABLE IF NOT EXISTS approval_workflows (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    borrow_request_id UUID REFERENCES borrow_requests(id) ON DELETE CASCADE,
    approver_id UUID REFERENCES user_profiles(id) NOT NULL,
    level INTEGER NOT NULL,
    status VARCHAR(50) NOT NULL DEFAULT 'Pending',
    comments TEXT,
    approved_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Transactions table (issue/return)
CREATE TABLE IF NOT EXISTS transactions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    asset_id UUID REFERENCES assets(id) NOT NULL,
    borrow_request_id UUID REFERENCES borrow_requests(id),
    issued_to UUID REFERENCES user_profiles(id) NOT NULL,
    issued_by UUID REFERENCES user_profiles(id) NOT NULL,
    transaction_type VARCHAR(20) NOT NULL,
    quantity INTEGER DEFAULT 1,
    issue_date TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    expected_return_date DATE,
    actual_return_date TIMESTAMP WITH TIME ZONE,
    return_condition VARCHAR(50),
    return_notes TEXT,
    qr_code_used TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    deleted_at TIMESTAMP WITH TIME ZONE
);

-- Damage reports table
CREATE TABLE IF NOT EXISTS damage_reports (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    asset_id UUID REFERENCES assets(id) NOT NULL,
    transaction_id UUID REFERENCES transactions(id),
    reported_by UUID REFERENCES user_profiles(id) NOT NULL,
    damage_type VARCHAR(100) NOT NULL,
    description TEXT NOT NULL,
    severity VARCHAR(50) NOT NULL,
    photos_urls TEXT[],
    estimated_repair_cost DECIMAL(12, 2),
    ai_fraud_score DECIMAL(5, 2),
    ai_fraud_reason TEXT,
    status VARCHAR(50) NOT NULL DEFAULT 'Reported',
    reviewed_by UUID REFERENCES user_profiles(id),
    reviewed_at TIMESTAMP WITH TIME ZONE,
    repair_notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    deleted_at TIMESTAMP WITH TIME ZONE
);

-- Maintenance logs table
CREATE TABLE IF NOT EXISTS maintenance_logs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    asset_id UUID REFERENCES assets(id) NOT NULL,
    scheduled_by UUID REFERENCES user_profiles(id),
    assigned_to UUID REFERENCES user_profiles(id),
    maintenance_type VARCHAR(50) NOT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    scheduled_date DATE,
    completed_date TIMESTAMP WITH TIME ZONE,
    status VARCHAR(50) NOT NULL DEFAULT 'Scheduled',
    cost DECIMAL(12, 2),
    parts_used TEXT[],
    technician_notes TEXT,
    next_maintenance_date DATE,
    sla_deadline TIMESTAMP WITH TIME ZONE,
    sla_status VARCHAR(50),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    deleted_at TIMESTAMP WITH TIME ZONE
);

-- Maintenance schedules table
CREATE TABLE IF NOT EXISTS maintenance_schedules (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    asset_id UUID REFERENCES assets(id) NOT NULL,
    schedule_type VARCHAR(50) NOT NULL,
    interval_days INTEGER,
    next_due_date DATE NOT NULL,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    deleted_at TIMESTAMP WITH TIME ZONE
);

-- Equipment certifications table
CREATE TABLE IF NOT EXISTS equipment_certifications (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    asset_id UUID REFERENCES assets(id) NOT NULL,
    certification_type VARCHAR(100) NOT NULL,
    certifying_authority VARCHAR(255),
    certificate_number VARCHAR(100),
    issue_date DATE NOT NULL,
    expiry_date DATE NOT NULL,
    certificate_file_url TEXT,
    is_valid BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    deleted_at TIMESTAMP WITH TIME ZONE
);

-- Notifications table
CREATE TABLE IF NOT EXISTS notifications (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES user_profiles(id) NOT NULL,
    title VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    type VARCHAR(50) NOT NULL,
    category VARCHAR(50),
    related_entity_type VARCHAR(50),
    related_entity_id UUID,
    is_read BOOLEAN DEFAULT false,
    read_at TIMESTAMP WITH TIME ZONE,
    fcm_sent BOOLEAN DEFAULT false,
    email_sent BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    deleted_at TIMESTAMP WITH TIME ZONE
);

-- Audit logs table
CREATE TABLE IF NOT EXISTS audit_logs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES user_profiles(id),
    action VARCHAR(100) NOT NULL,
    entity_type VARCHAR(50) NOT NULL,
    entity_id UUID,
    old_values JSONB,
    new_values JSONB,
    ip_address INET,
    user_agent TEXT,
    department_id UUID REFERENCES departments(id),
    metadata JSONB,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- QR code scans table
CREATE TABLE IF NOT EXISTS qr_scans (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    asset_id UUID REFERENCES assets(id) NOT NULL,
    scanned_by UUID REFERENCES user_profiles(id),
    qr_data TEXT NOT NULL,
    signature_valid BOOLEAN NOT NULL,
    scan_type VARCHAR(50) NOT NULL,
    location_latitude DECIMAL(10, 8),
    location_longitude DECIMAL(11, 8),
    device_info TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- SOP (Standard Operating Procedures) table
CREATE TABLE IF NOT EXISTS sops (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title VARCHAR(255) NOT NULL,
    code VARCHAR(100) NOT NULL UNIQUE,
    version VARCHAR(20) NOT NULL,
    department_id UUID REFERENCES departments(id),
    category VARCHAR(100),
    content TEXT,
    document_url TEXT,
    is_active BOOLEAN DEFAULT true,
    approved_by UUID REFERENCES user_profiles(id),
    approved_at TIMESTAMP WITH TIME ZONE,
    created_by UUID REFERENCES user_profiles(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    deleted_at TIMESTAMP WITH TIME ZONE
);

-- SOP violations table
CREATE TABLE IF NOT EXISTS sop_violations (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    sop_id UUID REFERENCES sops(id) NOT NULL,
    reported_by UUID REFERENCES user_profiles(id) NOT NULL,
    user_id UUID REFERENCES user_profiles(id),
    description TEXT NOT NULL,
    severity VARCHAR(50) NOT NULL,
    status VARCHAR(50) NOT NULL DEFAULT 'Reported',
    resolved_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- LMS (Learning Management System) courses table
CREATE TABLE IF NOT EXISTS lms_courses (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title VARCHAR(255) NOT NULL,
    description TEXT,
    department_id UUID REFERENCES departments(id),
    video_url TEXT,
    duration_minutes INTEGER,
    is_required BOOLEAN DEFAULT false,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    deleted_at TIMESTAMP WITH TIME ZONE
);

-- LMS course completions table
CREATE TABLE IF NOT EXISTS lms_completions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    course_id UUID REFERENCES lms_courses(id) NOT NULL,
    user_id UUID REFERENCES user_profiles(id) NOT NULL,
    completed_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    score DECIMAL(5, 2),
    certificate_url TEXT,
    UNIQUE(course_id, user_id)
);

-- Inspections table
CREATE TABLE IF NOT EXISTS inspections (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title VARCHAR(255) NOT NULL,
    asset_id UUID REFERENCES assets(id),
    department_id UUID REFERENCES departments(id),
    inspection_type VARCHAR(50) NOT NULL,
    scheduled_date DATE NOT NULL,
    completed_date TIMESTAMP WITH TIME ZONE,
    conducted_by UUID REFERENCES user_profiles(id),
    status VARCHAR(50) NOT NULL DEFAULT 'Scheduled',
    checklist_data JSONB,
    findings TEXT,
    recommendations TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    deleted_at TIMESTAMP WITH TIME ZONE
);

-- Feedback and suggestions table
CREATE TABLE IF NOT EXISTS feedback (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES user_profiles(id) NOT NULL,
    category VARCHAR(50) NOT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    status VARCHAR(50) NOT NULL DEFAULT 'Pending',
    votes_count INTEGER DEFAULT 0,
    reviewed_by UUID REFERENCES user_profiles(id),
    reviewed_at TIMESTAMP WITH TIME ZONE,
    response TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    deleted_at TIMESTAMP WITH TIME ZONE
);

-- Feedback votes table
CREATE TABLE IF NOT EXISTS feedback_votes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    feedback_id UUID REFERENCES feedback(id) ON DELETE CASCADE,
    user_id UUID REFERENCES user_profiles(id) NOT NULL,
    vote_type VARCHAR(10) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(feedback_id, user_id)
);

-- Chat messages table
CREATE TABLE IF NOT EXISTS chat_messages (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    sender_id UUID REFERENCES user_profiles(id) NOT NULL,
    receiver_id UUID REFERENCES user_profiles(id),
    thread_id UUID,
    message TEXT NOT NULL,
    message_type VARCHAR(20) NOT NULL DEFAULT 'Text',
    file_url TEXT,
    is_read BOOLEAN DEFAULT false,
    read_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    deleted_at TIMESTAMP WITH TIME ZONE
);

-- Attendance table
CREATE TABLE IF NOT EXISTS attendance (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES user_profiles(id) NOT NULL,
    department_id UUID REFERENCES departments(id) NOT NULL,
    check_in_time TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    check_out_time TIMESTAMP WITH TIME ZONE,
    qr_code_used TEXT,
    location_latitude DECIMAL(10, 8),
    location_longitude DECIMAL(11, 8),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Geo-fencing locations table
CREATE TABLE IF NOT EXISTS geo_locations (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    asset_id UUID REFERENCES assets(id),
    latitude DECIMAL(10, 8) NOT NULL,
    longitude DECIMAL(11, 8) NOT NULL,
    radius_meters INTEGER DEFAULT 100,
    location_name VARCHAR(255),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Location history table
CREATE TABLE IF NOT EXISTS location_history (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    asset_id UUID REFERENCES assets(id) NOT NULL,
    latitude DECIMAL(10, 8) NOT NULL,
    longitude DECIMAL(11, 8) NOT NULL,
    recorded_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Bluetooth sensors table
CREATE TABLE IF NOT EXISTS bluetooth_sensors (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    asset_id UUID REFERENCES assets(id),
    sensor_name VARCHAR(255) NOT NULL,
    mac_address VARCHAR(17) UNIQUE,
    sensor_type VARCHAR(50) NOT NULL,
    is_active BOOLEAN DEFAULT true,
    last_seen_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Sensor readings table
CREATE TABLE IF NOT EXISTS sensor_readings (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    sensor_id UUID REFERENCES bluetooth_sensors(id) NOT NULL,
    value DECIMAL(10, 2) NOT NULL,
    unit VARCHAR(20),
    threshold_exceeded BOOLEAN DEFAULT false,
    recorded_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create indexes
CREATE INDEX IF NOT EXISTS idx_user_profiles_department ON user_profiles(department_id);
CREATE INDEX IF NOT EXISTS idx_user_profiles_role ON user_profiles(role);
CREATE INDEX IF NOT EXISTS idx_assets_department ON assets(department_id);
CREATE INDEX IF NOT EXISTS idx_assets_category ON assets(category_id);
CREATE INDEX IF NOT EXISTS idx_assets_status ON assets(status);
CREATE INDEX IF NOT EXISTS idx_assets_type ON assets(type);
CREATE INDEX IF NOT EXISTS idx_transactions_issued_to ON transactions(issued_to);
CREATE INDEX IF NOT EXISTS idx_transactions_asset ON transactions(asset_id);
CREATE INDEX IF NOT EXISTS idx_transactions_type ON transactions(transaction_type);
CREATE INDEX IF NOT EXISTS idx_borrow_requests_status ON borrow_requests(status);
CREATE INDEX IF NOT EXISTS idx_borrow_requests_requested_by ON borrow_requests(requested_by);
CREATE INDEX IF NOT EXISTS idx_maintenance_logs_asset ON maintenance_logs(asset_id);
CREATE INDEX IF NOT EXISTS idx_maintenance_logs_status ON maintenance_logs(status);
CREATE INDEX IF NOT EXISTS idx_notifications_user ON notifications(user_id);
CREATE INDEX IF NOT EXISTS idx_notifications_read ON notifications(is_read);
CREATE INDEX IF NOT EXISTS idx_audit_logs_user ON audit_logs(user_id);
CREATE INDEX IF NOT EXISTS idx_audit_logs_entity ON audit_logs(entity_type, entity_id);
CREATE INDEX IF NOT EXISTS idx_audit_logs_created_at ON audit_logs(created_at);
CREATE INDEX IF NOT EXISTS idx_qr_scans_asset ON qr_scans(asset_id);
CREATE INDEX IF NOT EXISTS idx_qr_scans_created_at ON qr_scans(created_at);

-- Create updated_at trigger function
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Apply updated_at triggers
DROP TRIGGER IF EXISTS update_departments_updated_at ON departments;
CREATE TRIGGER update_departments_updated_at BEFORE UPDATE ON departments FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_user_profiles_updated_at ON user_profiles;
CREATE TRIGGER update_user_profiles_updated_at BEFORE UPDATE ON user_profiles FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_asset_categories_updated_at ON asset_categories;
CREATE TRIGGER update_asset_categories_updated_at BEFORE UPDATE ON asset_categories FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_assets_updated_at ON assets;
CREATE TRIGGER update_assets_updated_at BEFORE UPDATE ON assets FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ============================================
-- PART 2: RLS POLICIES
-- ============================================
-- (Continue with RLS policies from 002_rls_policies.sql)
-- Note: Due to length, RLS policies should be run separately
-- See RUN_SUPABASE_SETUP.md for complete instructions

-- ============================================
-- PART 3: SEED DATA
-- ============================================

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

-- ============================================
-- IMPORTANT: Run RLS policies separately
-- Copy contents of supabase/migrations/002_rls_policies.sql
-- and run in SQL Editor after this script
-- ============================================

-- ============================================
-- IMPORTANT: Run database functions separately
-- Copy contents of supabase/migrations/003_functions.sql
-- and run in SQL Editor after RLS policies
-- ============================================

