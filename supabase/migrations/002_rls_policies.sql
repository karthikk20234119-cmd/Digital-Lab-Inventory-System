-- Row Level Security (RLS) Policies
-- Implements role-based and department-based access control

-- Enable RLS on all tables
ALTER TABLE departments ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE asset_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE assets ENABLE ROW LEVEL SECURITY;
ALTER TABLE chemicals ENABLE ROW LEVEL SECURITY;
ALTER TABLE borrow_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE approval_workflows ENABLE ROW LEVEL SECURITY;
ALTER TABLE transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE damage_reports ENABLE ROW LEVEL SECURITY;
ALTER TABLE maintenance_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE maintenance_schedules ENABLE ROW LEVEL SECURITY;
ALTER TABLE equipment_certifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE audit_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE qr_scans ENABLE ROW LEVEL SECURITY;
ALTER TABLE sops ENABLE ROW LEVEL SECURITY;
ALTER TABLE sop_violations ENABLE ROW LEVEL SECURITY;
ALTER TABLE lms_courses ENABLE ROW LEVEL SECURITY;
ALTER TABLE lms_completions ENABLE ROW LEVEL SECURITY;
ALTER TABLE inspections ENABLE ROW LEVEL SECURITY;
ALTER TABLE feedback ENABLE ROW LEVEL SECURITY;
ALTER TABLE feedback_votes ENABLE ROW LEVEL SECURITY;
ALTER TABLE chat_messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE attendance ENABLE ROW LEVEL SECURITY;
ALTER TABLE geo_locations ENABLE ROW LEVEL SECURITY;
ALTER TABLE location_history ENABLE ROW LEVEL SECURITY;
ALTER TABLE bluetooth_sensors ENABLE ROW LEVEL SECURITY;
ALTER TABLE sensor_readings ENABLE ROW LEVEL SECURITY;

-- Helper function to get current user's role
CREATE OR REPLACE FUNCTION get_user_role()
RETURNS user_role AS $$
BEGIN
    RETURN (SELECT role FROM user_profiles WHERE id = auth.uid());
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Helper function to get current user's department
CREATE OR REPLACE FUNCTION get_user_department()
RETURNS UUID AS $$
BEGIN
    RETURN (SELECT department_id FROM user_profiles WHERE id = auth.uid());
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Helper function to check if user is admin
CREATE OR REPLACE FUNCTION is_admin()
RETURNS BOOLEAN AS $$
BEGIN
    RETURN (SELECT role = 'Admin'::user_role FROM user_profiles WHERE id = auth.uid());
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Helper function to check if user is staff
CREATE OR REPLACE FUNCTION is_staff()
RETURNS BOOLEAN AS $$
BEGIN
    RETURN (SELECT role IN ('Admin'::user_role, 'Staff'::user_role) FROM user_profiles WHERE id = auth.uid());
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Helper function to check if user is technician
CREATE OR REPLACE FUNCTION is_technician()
RETURNS BOOLEAN AS $$
BEGIN
    RETURN (SELECT role = 'Technician'::user_role FROM user_profiles WHERE id = auth.uid());
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ============================================
-- DEPARTMENTS POLICIES
-- ============================================
-- Everyone can view active departments
CREATE POLICY "Departments: View active"
    ON departments FOR SELECT
    USING (is_active = true AND deleted_at IS NULL);

-- Only admins can manage departments
CREATE POLICY "Departments: Admin manage"
    ON departments FOR ALL
    USING (is_admin())
    WITH CHECK (is_admin());

-- ============================================
-- USER_PROFILES POLICIES
-- ============================================
-- Users can view their own profile
CREATE POLICY "User profiles: View own"
    ON user_profiles FOR SELECT
    USING (id = auth.uid() OR is_admin());

-- Users can update their own profile (limited fields)
CREATE POLICY "User profiles: Update own"
    ON user_profiles FOR UPDATE
    USING (id = auth.uid())
    WITH CHECK (id = auth.uid());

-- Admins can manage all profiles
CREATE POLICY "User profiles: Admin manage"
    ON user_profiles FOR ALL
    USING (is_admin())
    WITH CHECK (is_admin());

-- Staff can view profiles in their department
CREATE POLICY "User profiles: Staff view department"
    ON user_profiles FOR SELECT
    USING (
        is_staff() AND 
        (department_id = get_user_department() OR id = auth.uid())
    );

-- ============================================
-- ASSET_CATEGORIES POLICIES
-- ============================================
-- Everyone can view active categories
CREATE POLICY "Asset categories: View active"
    ON asset_categories FOR SELECT
    USING (is_active = true AND deleted_at IS NULL);

-- Only admins and staff can manage categories
CREATE POLICY "Asset categories: Staff manage"
    ON asset_categories FOR ALL
    USING (is_staff())
    WITH CHECK (is_staff());

-- ============================================
-- ASSETS POLICIES
-- ============================================
-- Admins can do everything
CREATE POLICY "Assets: Admin full access"
    ON assets FOR ALL
    USING (is_admin())
    WITH CHECK (is_admin());

-- Staff can view and manage assets in their department
CREATE POLICY "Assets: Staff department access"
    ON assets FOR SELECT
    USING (
        is_staff() AND 
        (department_id = get_user_department() OR department_id IS NULL)
    );

CREATE POLICY "Assets: Staff department manage"
    ON assets FOR INSERT
    WITH CHECK (
        is_staff() AND 
        (department_id = get_user_department() OR department_id IS NULL)
    );

CREATE POLICY "Assets: Staff department update"
    ON assets FOR UPDATE
    USING (
        is_staff() AND 
        (department_id = get_user_department() OR department_id IS NULL)
    )
    WITH CHECK (
        is_staff() AND 
        (department_id = get_user_department() OR department_id IS NULL)
    );

-- Students can view available assets
CREATE POLICY "Assets: Students view available"
    ON assets FOR SELECT
    USING (
        status = 'Available' AND 
        deleted_at IS NULL
    );

-- Technicians can view all assets and manage maintenance-related fields
CREATE POLICY "Assets: Technicians view"
    ON assets FOR SELECT
    USING (is_technician() OR is_staff());

CREATE POLICY "Assets: Technicians maintenance update"
    ON assets FOR UPDATE
    USING (is_technician() OR is_staff())
    WITH CHECK (is_technician() OR is_staff());

-- ============================================
-- CHEMICALS POLICIES
-- ============================================
-- Staff can view chemicals in their department
CREATE POLICY "Chemicals: Staff view"
    ON chemicals FOR SELECT
    USING (
        is_staff() OR
        EXISTS (
            SELECT 1 FROM assets 
            WHERE assets.id = chemicals.asset_id 
            AND assets.department_id = get_user_department()
        )
    );

-- Staff can manage chemicals in their department
CREATE POLICY "Chemicals: Staff manage"
    ON chemicals FOR ALL
    USING (is_staff())
    WITH CHECK (is_staff());

-- Students can view chemicals (read-only for safety)
CREATE POLICY "Chemicals: Students view"
    ON chemicals FOR SELECT
    USING (
        EXISTS (
            SELECT 1 FROM assets 
            WHERE assets.id = chemicals.asset_id 
            AND assets.status = 'Available'
            AND assets.deleted_at IS NULL
        )
    );

-- ============================================
-- BORROW_REQUESTS POLICIES
-- ============================================
-- Users can view their own requests
CREATE POLICY "Borrow requests: View own"
    ON borrow_requests FOR SELECT
    USING (
        requested_by = auth.uid() OR
        is_staff() OR
        approved_by = auth.uid()
    );

-- Users can create their own requests
CREATE POLICY "Borrow requests: Create own"
    ON borrow_requests FOR INSERT
    WITH CHECK (requested_by = auth.uid());

-- Users can update their own pending requests
CREATE POLICY "Borrow requests: Update own pending"
    ON borrow_requests FOR UPDATE
    USING (
        requested_by = auth.uid() AND 
        status = 'Pending'
    )
    WITH CHECK (
        requested_by = auth.uid() AND 
        status = 'Pending'
    );

-- Staff can approve/reject requests in their department
CREATE POLICY "Borrow requests: Staff approve"
    ON borrow_requests FOR UPDATE
    USING (
        is_staff() AND 
        department_id = get_user_department()
    )
    WITH CHECK (
        is_staff() AND 
        department_id = get_user_department()
    );

-- ============================================
-- APPROVAL_WORKFLOWS POLICIES
-- ============================================
-- Users can view workflows for their requests
CREATE POLICY "Approval workflows: View related"
    ON approval_workflows FOR SELECT
    USING (
        approver_id = auth.uid() OR
        EXISTS (
            SELECT 1 FROM borrow_requests 
            WHERE borrow_requests.id = approval_workflows.borrow_request_id 
            AND borrow_requests.requested_by = auth.uid()
        ) OR
        is_staff()
    );

-- Approvers can update their assigned workflows
CREATE POLICY "Approval workflows: Approver update"
    ON approval_workflows FOR UPDATE
    USING (approver_id = auth.uid())
    WITH CHECK (approver_id = auth.uid());

-- ============================================
-- TRANSACTIONS POLICIES
-- ============================================
-- Users can view their own transactions
CREATE POLICY "Transactions: View own"
    ON transactions FOR SELECT
    USING (
        issued_to = auth.uid() OR
        issued_by = auth.uid() OR
        is_staff()
    );

-- Staff can create transactions
CREATE POLICY "Transactions: Staff create"
    ON transactions FOR INSERT
    WITH CHECK (is_staff());

-- Staff can update transactions
CREATE POLICY "Transactions: Staff update"
    ON transactions FOR UPDATE
    USING (is_staff())
    WITH CHECK (is_staff());

-- ============================================
-- DAMAGE_REPORTS POLICIES
-- ============================================
-- Users can view their own reports
CREATE POLICY "Damage reports: View own"
    ON damage_reports FOR SELECT
    USING (
        reported_by = auth.uid() OR
        is_staff() OR
        reviewed_by = auth.uid()
    );

-- Users can create damage reports
CREATE POLICY "Damage reports: Create"
    ON damage_reports FOR INSERT
    WITH CHECK (reported_by = auth.uid());

-- Staff can update damage reports
CREATE POLICY "Damage reports: Staff update"
    ON damage_reports FOR UPDATE
    USING (is_staff())
    WITH CHECK (is_staff());

-- ============================================
-- MAINTENANCE_LOGS POLICIES
-- ============================================
-- Technicians and staff can view all maintenance logs
CREATE POLICY "Maintenance logs: Technicians view"
    ON maintenance_logs FOR SELECT
    USING (is_technician() OR is_staff());

-- Technicians can create and update maintenance logs
CREATE POLICY "Maintenance logs: Technicians manage"
    ON maintenance_logs FOR ALL
    USING (is_technician() OR is_staff())
    WITH CHECK (is_technician() OR is_staff());

-- ============================================
-- MAINTENANCE_SCHEDULES POLICIES
-- ============================================
-- Staff and technicians can view schedules
CREATE POLICY "Maintenance schedules: View"
    ON maintenance_schedules FOR SELECT
    USING (is_technician() OR is_staff());

-- Staff can manage schedules
CREATE POLICY "Maintenance schedules: Staff manage"
    ON maintenance_schedules FOR ALL
    USING (is_staff())
    WITH CHECK (is_staff());

-- ============================================
-- EQUIPMENT_CERTIFICATIONS POLICIES
-- ============================================
-- Staff can view certifications
CREATE POLICY "Certifications: Staff view"
    ON equipment_certifications FOR SELECT
    USING (is_staff());

-- Staff can manage certifications
CREATE POLICY "Certifications: Staff manage"
    ON equipment_certifications FOR ALL
    USING (is_staff())
    WITH CHECK (is_staff());

-- ============================================
-- NOTIFICATIONS POLICIES
-- ============================================
-- Users can only view their own notifications
CREATE POLICY "Notifications: View own"
    ON notifications FOR SELECT
    USING (user_id = auth.uid());

-- Users can update their own notifications
CREATE POLICY "Notifications: Update own"
    ON notifications FOR UPDATE
    USING (user_id = auth.uid())
    WITH CHECK (user_id = auth.uid());

-- System can create notifications (via Edge Functions)
CREATE POLICY "Notifications: System create"
    ON notifications FOR INSERT
    WITH CHECK (true);

-- ============================================
-- AUDIT_LOGS POLICIES
-- ============================================
-- Only admins can view audit logs
CREATE POLICY "Audit logs: Admin view"
    ON audit_logs FOR SELECT
    USING (is_admin());

-- System can create audit logs (via triggers/functions)
CREATE POLICY "Audit logs: System create"
    ON audit_logs FOR INSERT
    WITH CHECK (true);

-- ============================================
-- QR_SCANS POLICIES
-- ============================================
-- Users can view their own scans
CREATE POLICY "QR scans: View own"
    ON qr_scans FOR SELECT
    USING (
        scanned_by = auth.uid() OR
        is_staff()
    );

-- Users can create scans
CREATE POLICY "QR scans: Create"
    ON qr_scans FOR INSERT
    WITH CHECK (scanned_by = auth.uid());

-- ============================================
-- SOPS POLICIES
-- ============================================
-- Everyone can view active SOPs
CREATE POLICY "SOPs: View active"
    ON sops FOR SELECT
    USING (is_active = true AND deleted_at IS NULL);

-- Staff can manage SOPs
CREATE POLICY "SOPs: Staff manage"
    ON sops FOR ALL
    USING (is_staff())
    WITH CHECK (is_staff());

-- ============================================
-- SOP_VIOLATIONS POLICIES
-- ============================================
-- Users can view violations they reported
CREATE POLICY "SOP violations: View own reports"
    ON sop_violations FOR SELECT
    USING (
        reported_by = auth.uid() OR
        user_id = auth.uid() OR
        is_staff()
    );

-- Users can create violation reports
CREATE POLICY "SOP violations: Create"
    ON sop_violations FOR INSERT
    WITH CHECK (reported_by = auth.uid());

-- Staff can update violations
CREATE POLICY "SOP violations: Staff update"
    ON sop_violations FOR UPDATE
    USING (is_staff())
    WITH CHECK (is_staff());

-- ============================================
-- LMS_COURSES POLICIES
-- ============================================
-- Everyone can view active courses
CREATE POLICY "LMS courses: View active"
    ON lms_courses FOR SELECT
    USING (is_active = true AND deleted_at IS NULL);

-- Staff can manage courses
CREATE POLICY "LMS courses: Staff manage"
    ON lms_courses FOR ALL
    USING (is_staff())
    WITH CHECK (is_staff());

-- ============================================
-- LMS_COMPLETIONS POLICIES
-- ============================================
-- Users can view their own completions
CREATE POLICY "LMS completions: View own"
    ON lms_completions FOR SELECT
    USING (user_id = auth.uid() OR is_staff());

-- Users can create their own completions
CREATE POLICY "LMS completions: Create own"
    ON lms_completions FOR INSERT
    WITH CHECK (user_id = auth.uid());

-- ============================================
-- INSPECTIONS POLICIES
-- ============================================
-- Staff can view inspections
CREATE POLICY "Inspections: Staff view"
    ON inspections FOR SELECT
    USING (is_staff());

-- Staff can manage inspections
CREATE POLICY "Inspections: Staff manage"
    ON inspections FOR ALL
    USING (is_staff())
    WITH CHECK (is_staff());

-- ============================================
-- FEEDBACK POLICIES
-- ============================================
-- Everyone can view active feedback
CREATE POLICY "Feedback: View active"
    ON feedback FOR SELECT
    USING (deleted_at IS NULL);

-- Users can create feedback
CREATE POLICY "Feedback: Create"
    ON feedback FOR INSERT
    WITH CHECK (user_id = auth.uid());

-- Users can update their own feedback
CREATE POLICY "Feedback: Update own"
    ON feedback FOR UPDATE
    USING (
        user_id = auth.uid() AND 
        status = 'Pending'
    )
    WITH CHECK (
        user_id = auth.uid() AND 
        status = 'Pending'
    );

-- Staff can update feedback
CREATE POLICY "Feedback: Staff update"
    ON feedback FOR UPDATE
    USING (is_staff())
    WITH CHECK (is_staff());

-- ============================================
-- FEEDBACK_VOTES POLICIES
-- ============================================
-- Users can view votes
CREATE POLICY "Feedback votes: View"
    ON feedback_votes FOR SELECT
    USING (true);

-- Users can create their own votes
CREATE POLICY "Feedback votes: Create own"
    ON feedback_votes FOR INSERT
    WITH CHECK (user_id = auth.uid());

-- Users can update their own votes
CREATE POLICY "Feedback votes: Update own"
    ON feedback_votes FOR UPDATE
    USING (user_id = auth.uid())
    WITH CHECK (user_id = auth.uid());

-- ============================================
-- CHAT_MESSAGES POLICIES
-- ============================================
-- Users can view messages they sent or received
CREATE POLICY "Chat messages: View own"
    ON chat_messages FOR SELECT
    USING (
        sender_id = auth.uid() OR
        receiver_id = auth.uid() OR
        receiver_id IS NULL -- Group messages
    );

-- Users can create messages
CREATE POLICY "Chat messages: Create"
    ON chat_messages FOR INSERT
    WITH CHECK (sender_id = auth.uid());

-- Users can update their own messages
CREATE POLICY "Chat messages: Update own"
    ON chat_messages FOR UPDATE
    USING (sender_id = auth.uid())
    WITH CHECK (sender_id = auth.uid());

-- ============================================
-- ATTENDANCE POLICIES
-- ============================================
-- Users can view their own attendance
CREATE POLICY "Attendance: View own"
    ON attendance FOR SELECT
    USING (
        user_id = auth.uid() OR
        is_staff()
    );

-- Users can create their own attendance records
CREATE POLICY "Attendance: Create own"
    ON attendance FOR INSERT
    WITH CHECK (user_id = auth.uid());

-- ============================================
-- GEO_LOCATIONS POLICIES
-- ============================================
-- Staff can view geo-locations
CREATE POLICY "Geo locations: Staff view"
    ON geo_locations FOR SELECT
    USING (is_staff());

-- Staff can manage geo-locations
CREATE POLICY "Geo locations: Staff manage"
    ON geo_locations FOR ALL
    USING (is_staff())
    WITH CHECK (is_staff());

-- ============================================
-- LOCATION_HISTORY POLICIES
-- ============================================
-- Staff can view location history
CREATE POLICY "Location history: Staff view"
    ON location_history FOR SELECT
    USING (is_staff());

-- System can create location history
CREATE POLICY "Location history: System create"
    ON location_history FOR INSERT
    WITH CHECK (true);

-- ============================================
-- BLUETOOTH_SENSORS POLICIES
-- ============================================
-- Staff and technicians can view sensors
CREATE POLICY "Bluetooth sensors: View"
    ON bluetooth_sensors FOR SELECT
    USING (is_technician() OR is_staff());

-- Staff can manage sensors
CREATE POLICY "Bluetooth sensors: Staff manage"
    ON bluetooth_sensors FOR ALL
    USING (is_staff())
    WITH CHECK (is_staff());

-- ============================================
-- SENSOR_READINGS POLICIES
-- ============================================
-- Staff and technicians can view readings
CREATE POLICY "Sensor readings: View"
    ON sensor_readings FOR SELECT
    USING (is_technician() OR is_staff());

-- System can create readings
CREATE POLICY "Sensor readings: System create"
    ON sensor_readings FOR INSERT
    WITH CHECK (true);

