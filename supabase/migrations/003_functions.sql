-- Database Functions and Triggers
-- Helper functions for business logic

-- Function to log audit trail
CREATE OR REPLACE FUNCTION log_audit(
    p_action VARCHAR,
    p_entity_type VARCHAR,
    p_entity_id UUID,
    p_old_values JSONB DEFAULT NULL,
    p_new_values JSONB DEFAULT NULL,
    p_metadata JSONB DEFAULT NULL
)
RETURNS UUID AS $$
DECLARE
    v_audit_id UUID;
    v_user_id UUID;
    v_department_id UUID;
BEGIN
    v_user_id := auth.uid();
    
    -- Get user's department
    SELECT department_id INTO v_department_id
    FROM user_profiles
    WHERE id = v_user_id;
    
    -- Insert audit log
    INSERT INTO audit_logs (
        user_id,
        action,
        entity_type,
        entity_id,
        old_values,
        new_values,
        department_id,
        metadata,
        ip_address
    ) VALUES (
        v_user_id,
        p_action,
        p_entity_type,
        p_entity_id,
        p_old_values,
        p_new_values,
        v_department_id,
        p_metadata,
        NULL -- IP address should be set by Edge Function
    ) RETURNING id INTO v_audit_id;
    
    RETURN v_audit_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to create notification
CREATE OR REPLACE FUNCTION create_notification(
    p_user_id UUID,
    p_title VARCHAR,
    p_message TEXT,
    p_type VARCHAR DEFAULT 'Info',
    p_category VARCHAR DEFAULT NULL,
    p_related_entity_type VARCHAR DEFAULT NULL,
    p_related_entity_id UUID DEFAULT NULL
)
RETURNS UUID AS $$
DECLARE
    v_notification_id UUID;
BEGIN
    INSERT INTO notifications (
        user_id,
        title,
        message,
        type,
        category,
        related_entity_type,
        related_entity_id
    ) VALUES (
        p_user_id,
        p_title,
        p_message,
        p_type,
        p_category,
        p_related_entity_type,
        p_related_entity_id
    ) RETURNING id INTO v_notification_id;
    
    RETURN v_notification_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger function to log asset changes
CREATE OR REPLACE FUNCTION audit_asset_changes()
RETURNS TRIGGER AS $$
BEGIN
    IF (TG_OP = 'UPDATE') THEN
        PERFORM log_audit(
            'UPDATE',
            'Asset',
            NEW.id,
            row_to_json(OLD)::jsonb,
            row_to_json(NEW)::jsonb
        );
        RETURN NEW;
    ELSIF (TG_OP = 'INSERT') THEN
        PERFORM log_audit(
            'CREATE',
            'Asset',
            NEW.id,
            NULL,
            row_to_json(NEW)::jsonb
        );
        RETURN NEW;
    ELSIF (TG_OP = 'DELETE') THEN
        PERFORM log_audit(
            'DELETE',
            'Asset',
            OLD.id,
            row_to_json(OLD)::jsonb,
            NULL
        );
        RETURN OLD;
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

-- Create trigger for asset audit
CREATE TRIGGER asset_audit_trigger
    AFTER INSERT OR UPDATE OR DELETE ON assets
    FOR EACH ROW EXECUTE FUNCTION audit_asset_changes();

-- Trigger function to log transaction changes
CREATE OR REPLACE FUNCTION audit_transaction_changes()
RETURNS TRIGGER AS $$
BEGIN
    IF (TG_OP = 'UPDATE') THEN
        PERFORM log_audit(
            'UPDATE',
            'Transaction',
            NEW.id,
            row_to_json(OLD)::jsonb,
            row_to_json(NEW)::jsonb
        );
        RETURN NEW;
    ELSIF (TG_OP = 'INSERT') THEN
        PERFORM log_audit(
            'CREATE',
            'Transaction',
            NEW.id,
            NULL,
            row_to_json(NEW)::jsonb
        );
        RETURN NEW;
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

-- Create trigger for transaction audit
CREATE TRIGGER transaction_audit_trigger
    AFTER INSERT OR UPDATE ON transactions
    FOR EACH ROW EXECUTE FUNCTION audit_transaction_changes();

-- Function to check if asset is available
CREATE OR REPLACE FUNCTION is_asset_available(p_asset_id UUID)
RETURNS BOOLEAN AS $$
DECLARE
    v_status asset_status;
    v_stock_quantity INTEGER;
    v_type asset_type;
BEGIN
    SELECT status, stock_quantity, type INTO v_status, v_stock_quantity, v_type
    FROM assets
    WHERE id = p_asset_id AND deleted_at IS NULL;
    
    IF NOT FOUND THEN
        RETURN FALSE;
    END IF;
    
    IF v_status != 'Available' THEN
        RETURN FALSE;
    END IF;
    
    IF v_type = 'Consumable' AND v_stock_quantity <= 0 THEN
        RETURN FALSE;
    END IF;
    
    RETURN TRUE;
END;
$$ LANGUAGE plpgsql;

-- Function to update asset status on transaction
CREATE OR REPLACE FUNCTION update_asset_on_transaction()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.transaction_type = 'Issue' THEN
        -- Update asset status to Issued
        UPDATE assets
        SET status = 'Issued',
            updated_at = NOW()
        WHERE id = NEW.asset_id;
        
        -- For consumables, decrease stock
        UPDATE assets
        SET stock_quantity = stock_quantity - NEW.quantity,
            updated_at = NOW()
        WHERE id = NEW.asset_id AND type = 'Consumable';
        
    ELSIF NEW.transaction_type = 'Return' AND OLD.transaction_type = 'Issue' THEN
        -- Update asset status back to Available
        UPDATE assets
        SET status = 'Available',
            updated_at = NOW()
        WHERE id = NEW.asset_id;
        
        -- For consumables, this is typically not returned, but handle if needed
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger for asset status update
CREATE TRIGGER asset_status_on_transaction
    AFTER INSERT OR UPDATE ON transactions
    FOR EACH ROW EXECUTE FUNCTION update_asset_on_transaction();

-- Function to check overdue returns
CREATE OR REPLACE FUNCTION check_overdue_returns()
RETURNS TABLE (
    transaction_id UUID,
    asset_id UUID,
    asset_name VARCHAR,
    issued_to UUID,
    user_name TEXT,
    expected_return_date DATE,
    days_overdue INTEGER
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        t.id,
        t.asset_id,
        a.name,
        t.issued_to,
        (up.first_name || ' ' || up.last_name)::TEXT,
        t.expected_return_date,
        (CURRENT_DATE - t.expected_return_date)::INTEGER
    FROM transactions t
    JOIN assets a ON a.id = t.asset_id
    JOIN user_profiles up ON up.id = t.issued_to
    WHERE t.transaction_type = 'Issue'
        AND t.actual_return_date IS NULL
        AND t.expected_return_date < CURRENT_DATE
        AND t.deleted_at IS NULL;
END;
$$ LANGUAGE plpgsql;

-- Function to get low stock items
CREATE OR REPLACE FUNCTION get_low_stock_items()
RETURNS TABLE (
    asset_id UUID,
    asset_name VARCHAR,
    department_id UUID,
    department_name VARCHAR,
    current_stock INTEGER,
    min_stock_level INTEGER
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        a.id,
        a.name,
        a.department_id,
        d.name,
        a.stock_quantity,
        a.min_stock_level
    FROM assets a
    JOIN departments d ON d.id = a.department_id
    WHERE a.type = 'Consumable'
        AND a.stock_quantity <= a.min_stock_level
        AND a.deleted_at IS NULL
        AND d.deleted_at IS NULL;
END;
$$ LANGUAGE plpgsql;

-- Function to get expiring chemicals
CREATE OR REPLACE FUNCTION get_expiring_chemicals(p_days_ahead INTEGER DEFAULT 30)
RETURNS TABLE (
    asset_id UUID,
    asset_name VARCHAR,
    chemical_id UUID,
    expiry_date DATE,
    days_until_expiry INTEGER,
    department_id UUID,
    department_name VARCHAR
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        a.id,
        a.name,
        c.id,
        a.expiry_date,
        (a.expiry_date - CURRENT_DATE)::INTEGER,
        a.department_id,
        d.name
    FROM assets a
    JOIN chemicals c ON c.asset_id = a.id
    JOIN departments d ON d.id = a.department_id
    WHERE a.expiry_date IS NOT NULL
        AND a.expiry_date BETWEEN CURRENT_DATE AND (CURRENT_DATE + (p_days_ahead || ' days')::INTERVAL)::DATE
        AND a.deleted_at IS NULL
        AND c.deleted_at IS NULL
    ORDER BY a.expiry_date ASC;
END;
$$ LANGUAGE plpgsql;

-- Function to get maintenance due items
CREATE OR REPLACE FUNCTION get_maintenance_due_items()
RETURNS TABLE (
    asset_id UUID,
    asset_name VARCHAR,
    schedule_id UUID,
    next_due_date DATE,
    days_until_due INTEGER,
    department_id UUID,
    department_name VARCHAR
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        a.id,
        a.name,
        ms.id,
        ms.next_due_date,
        (ms.next_due_date - CURRENT_DATE)::INTEGER,
        a.department_id,
        d.name
    FROM assets a
    JOIN maintenance_schedules ms ON ms.asset_id = a.id
    JOIN departments d ON d.id = a.department_id
    WHERE ms.is_active = true
        AND ms.next_due_date <= (CURRENT_DATE + INTERVAL '7 days')
        AND a.deleted_at IS NULL
        AND ms.deleted_at IS NULL
    ORDER BY ms.next_due_date ASC;
END;
$$ LANGUAGE plpgsql;

-- Function to calculate department usage statistics
CREATE OR REPLACE FUNCTION get_department_usage_stats(
    p_start_date DATE DEFAULT NULL,
    p_end_date DATE DEFAULT NULL
)
RETURNS TABLE (
    department_id UUID,
    department_name VARCHAR,
    total_assets INTEGER,
    issued_assets INTEGER,
    total_transactions BIGINT,
    total_borrow_requests BIGINT
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        d.id,
        d.name,
        COUNT(DISTINCT a.id)::INTEGER,
        COUNT(DISTINCT CASE WHEN a.status = 'Issued' THEN a.id END)::INTEGER,
        COUNT(DISTINCT t.id),
        COUNT(DISTINCT br.id)
    FROM departments d
    LEFT JOIN assets a ON a.department_id = d.id AND a.deleted_at IS NULL
    LEFT JOIN transactions t ON t.asset_id = a.id 
        AND (p_start_date IS NULL OR DATE(t.created_at) >= p_start_date)
        AND (p_end_date IS NULL OR DATE(t.created_at) <= p_end_date)
        AND t.deleted_at IS NULL
    LEFT JOIN borrow_requests br ON br.department_id = d.id
        AND (p_start_date IS NULL OR DATE(br.created_at) >= p_start_date)
        AND (p_end_date IS NULL OR DATE(br.created_at) <= p_end_date)
        AND br.deleted_at IS NULL
    WHERE d.deleted_at IS NULL
    GROUP BY d.id, d.name;
END;
$$ LANGUAGE plpgsql;

-- Function to soft delete records
CREATE OR REPLACE FUNCTION soft_delete_record(
    p_table_name TEXT,
    p_record_id UUID
)
RETURNS BOOLEAN AS $$
DECLARE
    v_sql TEXT;
BEGIN
    v_sql := format('UPDATE %I SET deleted_at = NOW() WHERE id = $1 AND deleted_at IS NULL', p_table_name);
    EXECUTE v_sql USING p_record_id;
    RETURN FOUND;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

