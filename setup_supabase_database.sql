-- Complete Database Setup Script for Supabase
-- Run this in your Supabase SQL Editor to set up the entire database

-- ============================================
-- STEP 1: Run Initial Schema
-- ============================================
-- Copy and paste the contents of supabase/migrations/001_initial_schema.sql here
-- OR run it separately first

-- ============================================
-- STEP 2: Run RLS Policies  
-- ============================================
-- Copy and paste the contents of supabase/migrations/002_rls_policies.sql here
-- OR run it separately

-- ============================================
-- STEP 3: Run Database Functions
-- ============================================
-- Copy and paste the contents of supabase/migrations/003_functions.sql here
-- OR run it separately

-- ============================================
-- STEP 4: Run Seed Data
-- ============================================
-- Copy and paste the contents of supabase/migrations/004_seed_data.sql here
-- OR run it separately

-- ============================================
-- QUICK SETUP: Run all migrations in order
-- ============================================
-- 1. Go to Supabase Dashboard > SQL Editor
-- 2. Run each migration file in order:
--    - 001_initial_schema.sql
--    - 002_rls_policies.sql
--    - 003_functions.sql
--    - 004_seed_data.sql

-- ============================================
-- SETUP STORAGE BUCKETS
-- ============================================
-- Go to Storage in Supabase Dashboard and create these buckets:
-- 1. qr-codes (private)
-- 2. sds-files (private)
-- 3. asset-images (public)
-- 4. damage-reports (private)
-- 5. sop-documents (private)
-- 6. lms-videos (private)

-- ============================================
-- SETUP SECRETS (Edge Functions)
-- ============================================
-- Go to Project Settings > Edge Functions > Secrets
-- Add these secrets:
-- 1. QR_CODE_SECRET: (generate a random string)
-- 2. GOOGLE_AI_API_KEY: (your Google AI Studio key)

