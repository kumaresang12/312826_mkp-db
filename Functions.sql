-- Function to generate unique asset_id
CREATE OR REPLACE FUNCTION neump.generate_mcp_asset_id()
RETURNS TRIGGER AS $$
DECLARE
    type_slug TEXT;
    uuid_value TEXT;
    new_asset_id TEXT;
BEGIN
    type_slug := LOWER(REGEXP_REPLACE(COALESCE(NEW.type, 'unknown'), '[^a-zA-Z0-9]+', '-', 'g'));
    type_slug := TRIM(BOTH '-' FROM type_slug);
    uuid_value := SUBSTRING(REPLACE(gen_random_uuid()::TEXT, '-', ''), 1, 8);

    new_asset_id := 'MCP-' || type_slug || '-' || uuid_value;
    
    IF LENGTH(new_asset_id) > 100 THEN
        new_asset_id := SUBSTRING(new_asset_id, 1, 100);
    END IF;
    
    NEW.asset_id := new_asset_id;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER set_mcp_asset_id
    BEFORE INSERT ON neump.mcp
    FOR EACH ROW
    WHEN (NEW.asset_id IS NULL OR NEW.asset_id = '')
    EXECUTE FUNCTION neump.generate_mcp_asset_id();

-- Trigger for auto-updating last_updated
CREATE OR REPLACE FUNCTION neump.update_mcp_last_updated()
RETURNS TRIGGER AS $$
BEGIN
    NEW.last_updated = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_mcp_last_updated
    BEFORE UPDATE ON neump.mcp
    FOR EACH ROW
    EXECUTE FUNCTION neump.update_mcp_last_updated();

-- CREATE: Insert new MCP entry
CREATE OR REPLACE FUNCTION neump.create_mcp(
    p_name VARCHAR(255),
    p_type VARCHAR(50),
    p_version VARCHAR(20),
    p_publisher VARCHAR(100),
    p_department INTEGER,
    p_description TEXT DEFAULT NULL,
    p_license VARCHAR(100) DEFAULT NULL,
    p_domain INTEGER[] DEFAULT NULL,
    p_capabilities TEXT[] DEFAULT NULL,
    p_integrations TEXT[] DEFAULT NULL,
    p_catalog INTEGER[] DEFAULT NULL,
    p_catalog_data INTEGER[] DEFAULT NULL,
    p_runtime VARCHAR(100) DEFAULT NULL,
    p_published BOOLEAN DEFAULT FALSE,
    p_active BOOLEAN DEFAULT TRUE,
    p_status VARCHAR(50) DEFAULT 'draft',
    p_deployed BOOLEAN DEFAULT FALSE,
    p_usage JSONB DEFAULT '{"rating": "4.8", "total_runs": "10"}'::jsonb,
    p_merge_ref VARCHAR(255) DEFAULT NULL,
    p_updated_by VARCHAR(100) DEFAULT NULL
) RETURNS TABLE(
    id INTEGER,
    asset_id VARCHAR(100),
    created_at TIMESTAMP
) AS $$
BEGIN
    RETURN QUERY
    INSERT INTO neump.mcp (
        name, type, version, publisher, department, description, license,
        domain, capabilities, integrations, catalog, catalog_data, runtime,
        published, active, status, deployed, usage, merge_ref, updated_by
    ) VALUES (
        p_name, p_type, p_version, p_publisher, p_department, p_description, p_license,
        p_domain, p_capabilities, p_integrations, p_catalog, p_catalog_data, p_runtime,
        p_published, p_active, p_status, p_deployed, p_usage, p_merge_ref, p_updated_by
    )
    RETURNING neump.mcp.id, neump.mcp.asset_id, neump.mcp.created_at;
END;
$$ LANGUAGE plpgsql;

-- READ: Get MCP by ID
CREATE OR REPLACE FUNCTION neump.get_mcp_by_id(p_id INTEGER)
RETURNS SETOF neump.mcp AS $$
BEGIN
    RETURN QUERY
    SELECT * FROM neump.mcp
    WHERE id = p_id AND active = TRUE;
END;
$$ LANGUAGE plpgsql;



-- READ: List MCPs with optional filters
CREATE OR REPLACE FUNCTION neump.list_mcps(
    p_type VARCHAR(50) DEFAULT NULL,
    p_publisher VARCHAR(100) DEFAULT NULL,
    p_department INTEGER DEFAULT NULL,
    p_published BOOLEAN DEFAULT NULL,
    p_status VARCHAR(50) DEFAULT NULL
) RETURNS SETOF neump.mcp AS $$
BEGIN
    RETURN QUERY
    SELECT * FROM neump.mcp
    WHERE active = TRUE
        AND (p_type IS NULL OR type = p_type)
        AND (p_publisher IS NULL OR publisher = p_publisher)
        AND (p_department IS NULL OR department = p_department)
        AND (p_published IS NULL OR published = p_published)
        AND (p_status IS NULL OR status = p_status)
    ORDER BY created_at DESC;
END;
$$ LANGUAGE plpgsql;

-- UPDATE: Update MCP entry
CREATE OR REPLACE FUNCTION neump.update_mcp(
    p_id INTEGER,
    p_name VARCHAR(255) DEFAULT NULL,
    p_description TEXT DEFAULT NULL,
    p_version VARCHAR(20) DEFAULT NULL,
    p_license VARCHAR(100) DEFAULT NULL,
    p_domain INTEGER[] DEFAULT NULL,
    p_capabilities TEXT[] DEFAULT NULL,
    p_integrations TEXT[] DEFAULT NULL,
    p_catalog INTEGER[] DEFAULT NULL,
    p_catalog_data INTEGER[] DEFAULT NULL,
    p_runtime VARCHAR(100) DEFAULT NULL,
    p_status VARCHAR(50) DEFAULT NULL,
    p_published BOOLEAN DEFAULT NULL,
    p_deployed BOOLEAN DEFAULT NULL,
    p_merge_ref VARCHAR(255) DEFAULT NULL,
    p_updated_by VARCHAR(100) DEFAULT NULL
) RETURNS SETOF neump.mcp AS $$
BEGIN
    RETURN QUERY
    UPDATE neump.mcp
    SET
        name = COALESCE(p_name, name),
        description = COALESCE(p_description, description),
        version = COALESCE(p_version, version),
        license = COALESCE(p_license, license),
        domain = COALESCE(p_domain, domain),
        capabilities = COALESCE(p_capabilities, capabilities),
        integrations = COALESCE(p_integrations, integrations),
        catalog = COALESCE(p_catalog, catalog),
        catalog_data = COALESCE(p_catalog_data, catalog_data),
        runtime = COALESCE(p_runtime, runtime),
        status = COALESCE(p_status, status),
        published = COALESCE(p_published, published),
        deployed = COALESCE(p_deployed, deployed),
        merge_ref = COALESCE(p_merge_ref, merge_ref),
        updated_by = COALESCE(p_updated_by, updated_by)
    WHERE id = p_id AND active = TRUE
    RETURNING *;
END;
$$ LANGUAGE plpgsql; 