CREATE SCHEMA IF NOT EXISTS neump;
CREATE SCHEMA IF NOT EXISTS hierarchy_app;

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- =========================
-- Asset Type
-- =========================
CREATE TABLE IF NOT EXISTS neump.asset_type (
   asset_type_id integer NOT NULL GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
   asset_type_name VARCHAR(150) NOT NULL,
   description TEXT,
   is_active BOOLEAN DEFAULT TRUE,
   is_enabled BOOLEAN DEFAULT TRUE,
   image TEXT,
   reference_table_name TEXT,
   label TEXT
);

-- =========================
-- Department
-- =========================
CREATE TABLE IF NOT EXISTS neump.department (
   department_id integer NOT NULL GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
   department_name VARCHAR(150) NOT NULL,
   description TEXT,
   is_active BOOLEAN DEFAULT TRUE
);

-- =========================
-- Domain
-- =========================
CREATE TABLE IF NOT EXISTS neump.domain (
   domain_id integer NOT NULL GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
   domain_name VARCHAR(150) NOT NULL,
   description TEXT,
   is_active BOOLEAN DEFAULT TRUE
);

-- =========================
-- Industry Category
-- =========================
CREATE TABLE neump.industry_category (
    industry_category_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    industry_category_name VARCHAR(150) NOT NULL,
    description TEXT,
    is_active BOOLEAN
);

-- =========================
-- Industry
-- =========================
CREATE TABLE neump.industry (
   industry_id integer NOT NULL GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
   industry_name VARCHAR(150) NOT NULL,
   description TEXT,
   is_active BOOLEAN DEFAULT TRUE,
   image TEXT,
   industry_category_id INTEGER,
   CONSTRAINT fk_industry_category
      FOREIGN KEY (industry_category_id)
      REFERENCES neump.industry_category(industry_category_id)
);

-- =========================
-- Solution
-- =========================
CREATE TABLE neump.solution (
   solution_id integer NOT NULL GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
   solution_name VARCHAR(150) NOT NULL,
   description TEXT,
   is_active BOOLEAN DEFAULT TRUE,
   image TEXT,
   reference_table_name TEXT
);

-- =========================
-- Catalog
-- =========================
CREATE TABLE neump.catalog (
    catalog_id integer NOT NULL GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    catalog_name VARCHAR(255) NOT NULL,
    catalog_description TEXT,
    is_active BOOLEAN DEFAULT TRUE
);

-- =========================
-- Catalog Data
-- =========================
CREATE TABLE neump.catalog_data (
    catalog_data_id int NOT NULL GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    catalog_id INT NOT NULL,
    catalog_data_name VARCHAR(255) NOT NULL,
    is_active BOOLEAN DEFAULT FALSE,
    icon TEXT DEFAULT 'Users',
    display_order INT,
    CONSTRAINT fk_catalogdata_catalog
        FOREIGN KEY (catalog_id)
        REFERENCES neump.catalog(catalog_id)
        ON DELETE CASCADE
);
-- =========================
-- function and function trigger for order
-- on table catalog_data
-- =========================
CREATE OR REPLACE FUNCTION neump.set_catalog_data_order()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.display_order IS NULL THEN
        SELECT COALESCE(MAX(display_order), 0) + 1
        INTO NEW.display_order
        FROM neump.catalog_data
        WHERE catalog_id = NEW.catalog_id;
    END IF;
 
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
 
CREATE TRIGGER trg_set_catalog_data_order
BEFORE INSERT ON neump.catalog_data
FOR EACH ROW
EXECUTE FUNCTION neump.set_catalog_data_order();

-- =========================
-- Project Details
-- =========================
CREATE TABLE IF NOT EXISTS neump.project_details (
   project_id integer NOT NULL GENERATED ALWAYS AS IDENTITY,
   project_name character varying(64),
   project_description text,
   project_owner character varying(64),
   created_on timestamp with time zone,
   updated_on timestamp with time zone,
   created_by character varying(64),
   updated_by character varying(64),
   is_active boolean,
   budget_allocated integer,
   PRIMARY KEY (project_id)
);

-- =========================
-- LLM Config
-- =========================
CREATE TABLE IF NOT EXISTS neump.llm_config (
   llm_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
   agent_orchestrator_name varchar(100) NOT NULL,
   provider varchar(100) NOT NULL,
   model varchar(100) NOT NULL,
   model_description TEXT,
   endpoint TEXT,
   token TEXT NOT NULL
);
-- =========================
-- vector config
-- =========================
CREATE TABLE IF NOT EXISTS neump.vector_config
(
   vector_config_id integer NOT NULL GENERATED ALWAYS AS IDENTITY,
   vector_type character varying(255),
   url character varying(255),
   port integer,
   username character varying(256) NOT NULL UNIQUE,
   password character varying(256),
   is_active boolean DEFAULT true,
   PRIMARY KEY (vector_config_id)
);
-- =========================
-- Agent
-- =========================
CREATE TABLE neump.agent (
   agent_id INTEGER NOT NULL GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
   asset_id VARCHAR(50) UNIQUE,
   agent_type VARCHAR(20) NOT NULL
       CHECK (agent_type IN ('packaged', 'deployed', 'source_code')),
   contribution_id UUID NOT NULL,
   name TEXT NOT NULL,
   description TEXT,
   audience VARCHAR(20)[],
   version VARCHAR(20),
   domain_ids INT[],
   department_id INT,
   capabilities TEXT[],
   repo_url TEXT DEFAULT '',
   ecr_url TEXT DEFAULT '',
   branch VARCHAR(100),
   agent_endpoint TEXT DEFAULT '',
   validation_status VARCHAR(50) DEFAULT 'not_started',
   is_publish BOOLEAN DEFAULT FALSE,
   is_active BOOLEAN DEFAULT TRUE,
   a2a_compliant BOOLEAN DEFAULT TRUE,
   mcp_compliant BOOLEAN DEFAULT FALSE,
   time_saved_per_exec NUMERIC DEFAULT 0,
   cost_per_exec NUMERIC(12,2) DEFAULT 0.00,
   est_roi NUMERIC DEFAULT 0,
   est_time_per_month NUMERIC DEFAULT 0,
   est_net_val_per_month NUMERIC DEFAULT 0,
   created_by VARCHAR(64),
   created_at TIMESTAMP DEFAULT now(),
   updated_at TIMESTAMP DEFAULT now(),
   merge_ref TEXT DEFAULT '',
   catalog_id INTEGER[],
   catalog_data_id INTEGER[],
   runtime TEXT DEFAULT '',
   deployed BOOLEAN DEFAULT FALSE,
   has_ui BOOLEAN DEFAULT FALSE,
   agentasmcp BOOLEAN DEFAULT FALSE,
   usage JSONB DEFAULT '{"rating": "4.8", "total_runs": "10"}',
   integration TEXT[] DEFAULT ARRAY['Figma','jira','ServiceNow'],
   CONSTRAINT fk_agent_department
       FOREIGN KEY (department_id)
       REFERENCES neump.department(department_id)
       ON DELETE SET NULL
);


-- =========================
-- MCP
-- =========================

CREATE TABLE neump.mcp (
    id INTEGER NOT NULL GENERATED ALWAYS AS IDENTITY,
    contribution_id UUID NOT NULL DEFAULT uuid_generate_v4(),
    asset_id VARCHAR(100) NOT NULL,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    type VARCHAR(50) NOT NULL,
    version VARCHAR(20) NOT NULL,
    publisher VARCHAR(100) NOT NULL,
    license VARCHAR(100),
    domain INTEGER[],
    department INTEGER NOT NULL,
    capabilities TEXT[],
    integrations TEXT[],
    published BOOLEAN DEFAULT FALSE,
    active BOOLEAN DEFAULT TRUE,
    status VARCHAR(50) DEFAULT 'draft',
    merge_ref VARCHAR(255),
    catalog INTEGER[],
    catalog_data INTEGER[],
    runtime VARCHAR(100) DEFAULT NULL,
    deployed BOOLEAN DEFAULT FALSE,
    updated_by VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    usage JSONB DEFAULT '{"rating": "4.8", "total_runs": "10"}',
    CONSTRAINT mcp_pkey PRIMARY KEY (id),
    CONSTRAINT mcp_asset_id_key UNIQUE (asset_id),
    CONSTRAINT fk_mcp_department FOREIGN KEY (department)
        REFERENCES neump.department (department_id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT mcp_type_check CHECK (
        type::text = ANY (ARRAY[
            'packaged'::character varying::text,
            'deployed'::character varying::text,
            'source_code'::character varying::text
        ])
    )
);


CREATE INDEX idx_mcp_type ON neump.mcp(type);
CREATE INDEX idx_mcp_publisher ON neump.mcp(publisher);
CREATE INDEX idx_mcp_status ON neump.mcp(status);
CREATE INDEX idx_mcp_published ON neump.mcp(published);
CREATE INDEX idx_mcp_department ON neump.mcp(department);
CREATE INDEX idx_mcp_catalog ON neump.mcp USING GIN (catalog);
CREATE INDEX idx_mcp_catalog_data ON neump.mcp USING GIN (catalog_data);
CREATE INDEX idx_mcp_asset_id ON neump.mcp(asset_id);
CREATE INDEX idx_mcp_active ON neump.mcp(active);


-- =========================
-- Contribution Validation
-- =========================
CREATE TABLE neump.contribution_validation (
   id integer NOT NULL GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
   contribution_id UUID NOT NULL,
   asset_type_id INT,
   validator_id INT,
   validator_name TEXT,
   validator_status VARCHAR(20)
       CHECK (validator_status IN ('not_started', 'in_progress', 'passed', 'failed')),
   severity VARCHAR(20),
   created_at timestamp with time zone,
   created_by VARCHAR(64),
   updated_at TIMESTAMP DEFAULT now(),
   CONSTRAINT fk_agent_asset_type
       FOREIGN KEY (asset_type_id)
       REFERENCES neump.asset_type(asset_type_id)
);

CREATE INDEX idx_cv_contribution_status
ON neump.contribution_validation (contribution_id, validator_status);

-- =========================
-- Ecosystem Partner
-- =========================
CREATE TABLE neump.ecosystem_partner (
  ecosystem_partner_id integer NOT NULL GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  ecosystem_partner_name VARCHAR(150) NOT NULL,
  description TEXT,
  is_active BOOLEAN DEFAULT TRUE,
  image TEXT
);

-- =========================
-- Compliance Check
-- =========================
CREATE TABLE IF NOT EXISTS neump.compliance_check (
    compliance_check_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    compliance_check_name text,
    description text,
    fix_suggestion text,
    category text,
    is_active boolean DEFAULT true,
    is_mandatory boolean DEFAULT false,
    url text,
    audience TEXT[] NOT NULL
        CHECK (audience <@ ARRAY['Internal', 'Consumer-Facing']),
    asset_type text[] NOT NULL,
    severity text NOT NULL,
    contribution_type TEXT[] NOT NULL
        CHECK (contribution_type <@ ARRAY['package', 'hosted', 'source_code']),
    compliance_check_type text NOT NULL
);

-- =========================
-- Provision
-- =========================
CREATE TABLE neump.provision (
  id integer NOT NULL GENERATED ALWAYS AS IDENTITY,
  order_Id UUID NOT NULL,
  name character varying(64),
  status TEXT,
  assets VARCHAR(50)[],
  order_type TEXT,
  PRIMARY KEY (id)
);

-- =========================
-- Object Storage Config
-- =========================
CREATE TABLE neump.object_storage_config (
    object_storage_id integer NOT NULL GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    storage_type character varying(150) NOT NULL,
    bucket_name TEXT NOT NULL,
    region TEXT NOT NULL,
    access_key TEXT NOT NULL,
    secret_key TEXT NOT NULL,
    is_active boolean DEFAULT true
);

-- =========================
-- Test Connection
-- =========================
CREATE TABLE IF NOT EXISTS neump.testconnection (
    id integer NOT NULL GENERATED ALWAYS AS IDENTITY,
    name character varying(100),
    is_active boolean DEFAULT true
);

-- =========================
-- App Configurations 
-- =========================
CREATE TABLE IF NOT EXISTS neump.app_configurations (
    id integer NOT NULL GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    config_type character varying(50) NOT NULL,
    config_name character varying(100) NOT NULL,
    config_data jsonb NOT NULL,
	secret_name TEXT,
    is_active boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (config_type, config_name)
);

-- =========================
-- Runtime Configuration (comment fixed)
-- =========================


CREATE TABLE neump.runtime_configuration (
   runtime_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
   runtime_name VARCHAR(255) NOT NULL UNIQUE,
   description TEXT,
   runtime_service VARCHAR(150),
   runtime_type VARCHAR(50) NOT NULL CHECK (runtime_type IN ('managed', 'common')),
   cloud_provider VARCHAR(150),
   common_runtime_type VARCHAR(150),
   runtime_input_registration_details JSONB,
   runtime_output_registration_details JSONB,
   namespace VARCHAR(150),
   status VARCHAR(100),
   is_active BOOLEAN DEFAULT TRUE,
   created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
   updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =========================
-- Department Catalog Mapper
-- =========================
CREATE TABLE neump.department_catalog_mapper (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 
    department_id INTEGER NOT NULL,
    catalog_id INTEGER NOT NULL,
    catalog_data_id INTEGER NOT NULL,
 
    is_active BOOLEAN DEFAULT FALSE,
 
    -- Foreign Keys
    CONSTRAINT fk_department
        FOREIGN KEY (department_id)
        REFERENCES neump.department(department_id)
        ON DELETE CASCADE,
 
    CONSTRAINT fk_catalog
        FOREIGN KEY (catalog_id)
        REFERENCES neump.catalog(catalog_id)
        ON DELETE CASCADE,
 
    CONSTRAINT fk_catalog_data
        FOREIGN KEY (catalog_data_id)
        REFERENCES neump.catalog_data(catalog_data_id)
        ON DELETE CASCADE,

    CONSTRAINT unique_department_catalog_data
        UNIQUE (department_id, catalog_id, catalog_data_id)
);

-- =========================
-- Default Department Validations
-- =========================
CREATE TABLE neump.default_department_validations (
    default_validation_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    validation_name text,
    description text,
    fix_suggestion text,
    category text,
    is_active boolean DEFAULT true,
    is_mandatory boolean DEFAULT false,
    url text,
    audience TEXT[] NOT NULL
        CHECK (audience <@ ARRAY['Internal', 'Consumer-Facing']),
    asset_type text[] NOT NULL,
    severity text NOT NULL,
    contribution_type TEXT[] NOT NULL
        CHECK (contribution_type <@ ARRAY['package', 'hosted', 'source_code']),
    validation_type text NOT NULL
);

-- =========================
-- Validation
-- =========================
CREATE TABLE IF NOT EXISTS neump.validation (
    validation_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    department_id integer NOT NULL
        REFERENCES neump.department(department_id)
        ON DELETE CASCADE,
    validation_name text,
    description text,
    fix_suggestion text,
    category text,
    is_active boolean DEFAULT true,
    is_mandatory boolean DEFAULT false,
    url text,
    audience TEXT[] NOT NULL
        CHECK (audience <@ ARRAY['Internal', 'Consumer-Facing']),
    asset_type text[] NOT NULL,
    severity text NOT NULL,
    contribution_type TEXT[] NOT NULL
        CHECK (contribution_type <@ ARRAY['package', 'hosted', 'source_code']),
    validation_type text NOT NULL
);

-- =========================
-- Navigation Pane Configuration
-- =========================
CREATE TABLE neump.navigation_pane_configuration (
    navigation_pane_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    navigation_pane_name VARCHAR(150) NOT NULL,
    navigation_pane_description TEXT,
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

-- =========================
-- Display Card Items
-- =========================
CREATE TABLE neump.display_card_items (
    card_items_id integer NOT NULL GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    card_name TEXT NOT NULL UNIQUE,                       
    description TEXT NOT NULL,              
    logo TEXT,                              
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);
-- =========================
-- FUNCTIONS & TRIGGERS
-- =========================

CREATE OR REPLACE FUNCTION neump.agent_id_guard()
RETURNS TRIGGER AS $$
BEGIN
   IF TG_OP = 'INSERT' THEN
       NEW.asset_id := 'agent_' || NEW.agent_id;
       RETURN NEW;
   END IF;

   IF TG_OP = 'UPDATE' THEN
       IF OLD.asset_id IS NOT NULL AND NEW.asset_id <> OLD.asset_id THEN
           RAISE EXCEPTION 'asset_id cannot be updated';
       END IF;

       NEW.updated_at := now();
       RETURN NEW;
   END IF;

   RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_agent_asset_insert
BEFORE INSERT ON neump.agent
FOR EACH ROW
EXECUTE FUNCTION neump.agent_id_guard();

CREATE TRIGGER trg_agent_asset_update
BEFORE UPDATE ON neump.agent
FOR EACH ROW
EXECUTE FUNCTION neump.agent_id_guard();


--- Trigger to update agent validation status based on contribution_validation entries

CREATE OR REPLACE FUNCTION neump.agent_validation_status()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    -- Run only when status actually changes
    IF NEW.validator_status IS DISTINCT FROM OLD.validator_status THEN

        -- Ensure no validations are in_progress
        IF NOT EXISTS (
            SELECT 1
            FROM neump.contribution_validation cv
            WHERE cv.contribution_id = NEW.contribution_id
              AND cv.validator_status = 'in_progress'
        ) THEN

            -- If ANY validation FAILED → mark agent as FAILED
            IF EXISTS (
                SELECT 1
                FROM neump.contribution_validation cv
                WHERE cv.contribution_id = NEW.contribution_id
                  AND cv.validator_status = 'failed'
            ) THEN
                UPDATE neump.agent
                SET validation_status = 'failed',
                    updated_at = now()
                WHERE contribution_id = NEW.contribution_id;

            -- Else ALL must be PASSED → mark VALIDATED
            ELSE
                UPDATE neump.agent
                SET validation_status = 'validated',
                    updated_at = now()
                WHERE contribution_id = NEW.contribution_id;
            END IF;

        END IF;

    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_agent_validation
AFTER UPDATE OF validator_status
ON neump.contribution_validation
FOR EACH ROW
EXECUTE FUNCTION neump.agent_validation_status();

CREATE OR REPLACE FUNCTION neump.insert_default_validations_for_department()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO neump.validation (
        department_id,
        validation_name,
        description,
        fix_suggestion,
        category,
        is_active,
        is_mandatory,
        url,
        audience,
        asset_type,
        severity,
        contribution_type,
        validation_type
    )
    SELECT
        NEW.department_id,
        t.validation_name,
        t.description,
        t.fix_suggestion,
        t.category,
        t.is_active,
        t.is_mandatory,
        t.url,
        t.audience,
        t.asset_type,
        t.severity,
        t.contribution_type,
        t.validation_type
    FROM neump.default_department_validations t;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_insert_default_validations_for_department
AFTER INSERT ON neump.department
FOR EACH ROW
EXECUTE FUNCTION neump.insert_default_validations_for_department();

CREATE OR REPLACE FUNCTION neump.insert_active_catalogs_for_department()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO neump.department_catalog_mapper 
        (department_id, catalog_id, catalog_data_id, is_active)
    SELECT 
        NEW.department_id,
        c.catalog_id,
        cd.catalog_data_id,
        False   
    FROM neump.catalog c
    JOIN neump.catalog_data cd 
        ON cd.catalog_id = c.catalog_id
    WHERE 
        c.is_active = TRUE
        AND cd.is_active = TRUE
    ON CONFLICT (department_id, catalog_id, catalog_data_id) DO NOTHING;
 
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


CREATE TRIGGER trg_insert_active_catalogs
AFTER INSERT ON neump.department
FOR EACH ROW
EXECUTE FUNCTION neump.insert_active_catalogs_for_department();


----SECRET STORE-------------
CREATE TABLE neump.secret_store_config
(
    secret_store_id integer NOT NULL GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    provider_type character varying(150) NOT NULL,
    region TEXT NOT NULL,
	 access_key character varying NOT NULL,
	 secret_key character varying NOT NULL,
	 kms_key character varying NOT NULL,
	 config_mode character varying NOT NULL,
    is_active boolean DEFAULT true
);

--session management--------

CREATE TABLE neump.session_management (
   id integer NOT NULL GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
   session_id UUID NOT NULL,
   asset_id VARCHAR(255) NOT NULL,
   agent_name VARCHAR(255),
   user_name VARCHAR(255),
   session_name VARCHAR(255), 
   created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
   CONSTRAINT session_management_session_id_key UNIQUE (session_id),
   CONSTRAINT session_management_asset_id_fkey
      FOREIGN KEY (asset_id) REFERENCES neump.agent(asset_id) ON DELETE CASCADE
);

--chat messages-----------------
CREATE TABLE neump.chat_messages (
  id            integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  session_id    UUID NOT NULL REFERENCES neump.session_management(session_id) ON DELETE CASCADE,
  role          VARCHAR(20) NOT NULL CHECK (role IN ('user', 'assistant', 'system', 'tool')),        
  content       TEXT NOT NULL,
  metadata      JSONB,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_messages_id_created
  ON neump.chat_messages (session_id, id);

-- attachments -----------------
CREATE TABLE neump.attachments (
  attachment_id  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  session_id     UUID NOT NULL
                 REFERENCES neump.session_management(session_id) ON DELETE CASCADE,
  user_name      VARCHAR(255) NOT NULL,
  filename       VARCHAR(512) NOT NULL,
  mime_type      VARCHAR(255) NOT NULL,
  size_bytes     BIGINT NOT NULL,
  storage_key    TEXT NOT NULL,
  status         VARCHAR(32) NOT NULL DEFAULT 'pending'
                 CHECK (status IN ('pending','uploaded','ready','failed','deleted')),
  metadata       JSONB,
  created_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
  expires_at     TIMESTAMPTZ
);

-- attachments and messages join table for many-to-many relationship -------------
CREATE TABLE neump.message_attachments (
  message_id     BIGINT NOT NULL
                 REFERENCES neump.chat_messages(id) ON DELETE CASCADE,
  attachment_id  UUID NOT NULL
                 REFERENCES neump.attachments(attachment_id) ON DELETE CASCADE,
  PRIMARY KEY (message_id, attachment_id)
);

-- scm config-------------------

CREATE TABLE neump.scm_config(
scm_id integer NOT NULL GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
   scm_name character varying(100) NOT NULL,
   repo_url TEXT,
   organization TEXT,
   token_name TEXT NOT NULL,
   mcp_name varchar(100) NOT NULL
);

--agent authentication ----

CREATE TABLE neump.agent_authentication (
    agent_authentication_id INTEGER NOT NULL GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 
    agent_type VARCHAR(100) NOT NULL,
    agent_id INT,
    agent_name VARCHAR(100),
 
    auth_type VARCHAR(20) NOT NULL CHECK (
        auth_type IN ('oauth', 'api_key', 'jwt', 'basic', 'bearer')
    ),
 
    -- Basic Auth
    username TEXT,
    password TEXT,
 
    -- OAuth / JWT
    client_id TEXT,
    client_secret TEXT,
    token_endpoint TEXT,
 
    -- Common token field (API Key / JWT / Bearer)
    token TEXT,
 
    -- Metadata
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    headers TEXT,
    client_scope TEXT,
    agentcard_endpoint TEXT,
    CONSTRAINT fk_agent_id
        FOREIGN KEY (agent_id)
        REFERENCES neump.agent(agent_id)
);


----FAVORITES-------------
CREATE TABLE neump.favorites (
    enterprise_id TEXT PRIMARY KEY,
favorites_assets TEXT[]
);


-----Non Compliant Agent Tracking Added for temprory based to run the synops agent -------------
CREATE TABLE neump.non_compliant_agent (
    id integer NOT NULL GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    agent_id INT NOT NULL,
    name VARCHAR(255) NOT NULL,
    input_schema JSONB,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_non_compliant_agent
        FOREIGN KEY (agent_id)
        REFERENCES neump.agent(agent_id)
);
 
-- =========================
-- SKILL TABLE
-- =========================
CREATE TABLE IF NOT EXISTS neump.skill (
    id INTEGER GENERATED ALWAYS AS IDENTITY,
    contribution_id UUID NOT NULL DEFAULT uuid_generate_v4(),
    asset_id VARCHAR(100) NOT NULL,
    name VARCHAR(255) NOT NULL,
    description TEXT,

    -- aligned with agent/mcp contribution type
    type VARCHAR(50) NOT NULL
        CHECK (type IN ('packaged', 'deployed', 'source_code')),

    version VARCHAR(20) NOT NULL,
    publisher VARCHAR(100),
    license VARCHAR(100),

    -- minimal skill flags
    executable BOOLEAN DEFAULT TRUE,

    -- platform classification
    domain INTEGER[],
    department INTEGER,
    capabilities TEXT[],
    integrations TEXT[],

    -- lifecycle/governance (aligned with existing tables)
    published BOOLEAN DEFAULT FALSE,
    active BOOLEAN DEFAULT TRUE,
    status VARCHAR(50) DEFAULT 'draft',
    repo_url VARCHAR(500),
    branch VARCHAR(255),
    merge_ref VARCHAR(255),
    catalog INTEGER[],
    catalog_data INTEGER[],
    runtime VARCHAR(100),
    deployed BOOLEAN DEFAULT FALSE,

    usage JSONB DEFAULT '{"rating":"4.8","total_runs":"10"}'::jsonb,

    created_by VARCHAR(100),
    updated_by VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_updated TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT skill_pkey PRIMARY KEY (id),
    CONSTRAINT skill_asset_id_key UNIQUE (asset_id),
    CONSTRAINT fk_skill_department FOREIGN KEY (department)
        REFERENCES neump.department (department_id)
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);

-- =========================
-- INDEXES
-- =========================
CREATE INDEX IF NOT EXISTS idx_skill_status
    ON neump.skill(status);

CREATE INDEX IF NOT EXISTS idx_skill_published_active
    ON neump.skill(published, active);

-- Case-insensitive, trimmed uniqueness for name
CREATE UNIQUE INDEX IF NOT EXISTS ux_skill_name_ci
    ON neump.skill (lower(btrim(name)));

-- =========================
-- DATA PRODUCTS TABLE
-- =========================

CREATE TABLE IF NOT EXISTS neump.dataproduct (
    id INTEGER GENERATED ALWAYS AS IDENTITY,
    contribution_id UUID NOT NULL DEFAULT uuid_generate_v4(),
    asset_id VARCHAR(100) NOT NULL,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    type VARCHAR(50) NOT NULL,
    version VARCHAR(20) NOT NULL,
    publisher VARCHAR(100) NOT NULL,
    domain INTEGER[],
    department INTEGER NOT NULL,
    published BOOLEAN DEFAULT FALSE,
    active BOOLEAN DEFAULT TRUE,
    status VARCHAR(50) DEFAULT 'draft',
    catalog INTEGER[],
    catalog_data INTEGER[],
    usage JSONB DEFAULT '{"rating":"4.8"}'::jsonb,
    updated_by VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_updated TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT dataproduct_pkey PRIMARY KEY (id),
    CONSTRAINT dataproduct_asset_id_key UNIQUE (asset_id),
    CONSTRAINT fk_dataproduct_department
        FOREIGN KEY (department)
        REFERENCES neump.department (department_id)
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);

-- =========================
-- INDEXES
-- =========================

CREATE INDEX IF NOT EXISTS idx_dataproduct_status
    ON neump.dataproduct(status);

CREATE INDEX IF NOT EXISTS idx_dataproduct_published_active
    ON neump.dataproduct(published, active);

CREATE UNIQUE INDEX IF NOT EXISTS ux_dataproduct_name_ci
    ON neump.dataproduct(lower(btrim(name)));


-- =========================
-- PLUGIN TABLE
-- =========================
CREATE TABLE IF NOT EXISTS neump.plugin (
    id INTEGER GENERATED ALWAYS AS IDENTITY,
    contribution_id UUID NOT NULL DEFAULT uuid_generate_v4(),
    asset_id VARCHAR(100) NOT NULL,
    name VARCHAR(255) NOT NULL,
    description TEXT,

    -- aligned with plugin contribution type
    type VARCHAR(50) NOT NULL
        CHECK (type IN ('generic', 'platform_specific')),

    version VARCHAR(20) NOT NULL,
    publisher VARCHAR(100),
    platform VARCHAR(100),
    license VARCHAR(100),

    -- platform classification
    domain INTEGER[],
    department INTEGER,
    capabilities TEXT[],
    integrations TEXT[],

    -- lifecycle/governance (aligned with existing tables)
    published BOOLEAN DEFAULT FALSE,
    active BOOLEAN DEFAULT TRUE,
    status VARCHAR(50) DEFAULT 'draft',
    repo_url VARCHAR(500),
    branch VARCHAR(255),
    merge_ref VARCHAR(255),
    catalog INTEGER[],
    catalog_data INTEGER[],

    usage JSONB DEFAULT '{"rating":"4.8","total_runs":"10"}'::jsonb,

    created_by VARCHAR(100),
    updated_by VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_updated TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT plugin_pkey PRIMARY KEY (id),
    CONSTRAINT plugin_asset_id_key UNIQUE (asset_id),
    CONSTRAINT fk_plugin_department FOREIGN KEY (department)
        REFERENCES neump.department (department_id)
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);

-- =========================
-- INDEXES
-- =========================
CREATE INDEX IF NOT EXISTS idx_plugin_status
    ON neump.plugin(status);

CREATE INDEX IF NOT EXISTS idx_plugin_published_active
    ON neump.plugin(published, active);

-- Case-insensitive, trimmed uniqueness for name
CREATE UNIQUE INDEX IF NOT EXISTS ux_plugin_name_ci
    ON neump.plugin (lower(btrim(name)));

-- hierarchyapp schema L1 to L9 flow
CREATE TABLE IF NOT EXISTS hierarchy_app.tenant ( 
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, 
    code VARCHAR(100) NOT NULL UNIQUE, 
    name VARCHAR(200) NOT NULL, 
    description TEXT NULL, 
    max_depth SMALLINT NOT NULL DEFAULT 9, 
    status VARCHAR(20) NOT NULL DEFAULT 'active', 
    created_by VARCHAR(200) NULL, 
    updated_by VARCHAR(200) NULL, 
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, 
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, 
    CONSTRAINT ck_tenant_max_depth 
        CHECK (max_depth BETWEEN 1 AND 9), 
    CONSTRAINT ck_tenant_status 
        CHECK (status IN ('active', 'archived')) 
); 

CREATE TABLE IF NOT EXISTS hierarchy_app.hierarchy_node ( 
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, 
    tenant_id BIGINT NOT NULL, 
    parent_id BIGINT NULL, 
    name VARCHAR(200) NOT NULL, 
    slug VARCHAR(200) NOT NULL, 
    description TEXT NULL, 
    depth SMALLINT NOT NULL, 
    sort_order INTEGER NOT NULL DEFAULT 0, 
    status VARCHAR(20) NOT NULL DEFAULT 'active', 
    metadata JSONB NULL, 
    created_by VARCHAR(200) NULL, 
    updated_by VARCHAR(200) NULL,
    is_active  BOOLEAN NOT NULL DEFAULT TRUE,
    is_enabled BOOLEAN NOT NULL DEFAULT TRUE,
    icon TEXT  NOT NULL DEFAULT 'Folder'
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, 
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, 
    archived_at TIMESTAMPTZ NULL, 
    CONSTRAINT uq_hierarchy_node_tenant_id_id 
        UNIQUE (tenant_id, id), 
    CONSTRAINT fk_hierarchy_node_tenant 
        FOREIGN KEY (tenant_id) 
        REFERENCES hierarchy_app.tenant(id), 
    CONSTRAINT fk_hierarchy_node_parent_same_tenant 
        FOREIGN KEY (tenant_id, parent_id) 
        REFERENCES hierarchy_app.hierarchy_node(tenant_id, id), 
    CONSTRAINT ck_hierarchy_node_depth 
        CHECK (depth BETWEEN 1 AND 9), 
    CONSTRAINT ck_hierarchy_node_status 
        CHECK (status IN ('active', 'archived')), 
    CONSTRAINT ck_hierarchy_node_not_own_parent 
        CHECK (parent_id IS NULL OR parent_id <> id), 
    CONSTRAINT ck_hierarchy_node_root_depth 
        CHECK ( 
            (parent_id IS NULL AND depth = 1) 
            OR 
            (parent_id IS NOT NULL AND depth >= 2) 
        ) 
); 

CREATE TABLE IF NOT EXISTS hierarchy_app.attached_entity ( 
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, 
    tenant_id BIGINT NOT NULL, 
    node_id BIGINT NOT NULL, 
    owner_service VARCHAR(200) NULL, 
    entity_type VARCHAR(100) NOT NULL, 
    entity_id VARCHAR(500) NOT NULL, 
    relation_metadata JSONB NULL, 
    attached_by VARCHAR(200) NULL, 
    attached_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, 
    detached_by VARCHAR(200) NULL, 
    detached_at TIMESTAMPTZ NULL, 
    CONSTRAINT fk_attached_entity_tenant 
        FOREIGN KEY (tenant_id) 
        REFERENCES hierarchy_app.tenant(id), 
    CONSTRAINT fk_attached_entity_node_same_tenant 
        FOREIGN KEY (tenant_id, node_id) 
        REFERENCES hierarchy_app.hierarchy_node(tenant_id, id) 
); 

-- required index for the L1 to L9 flow --

CREATE UNIQUE INDEX IF NOT EXISTS uq_active_root_slug 
ON hierarchy_app.hierarchy_node (tenant_id, slug) 
WHERE parent_id IS NULL AND status = 'active'; 

 
CREATE UNIQUE INDEX IF NOT EXISTS uq_active_sibling_slug 
ON hierarchy_app.hierarchy_node (tenant_id, parent_id, slug) 
WHERE parent_id IS NOT NULL AND status = 'active'; 

CREATE INDEX IF NOT EXISTS ix_active_children 
ON hierarchy_app.hierarchy_node (tenant_id, parent_id, sort_order, id) 
WHERE status = 'active'; 

CREATE UNIQUE INDEX IF NOT EXISTS uq_active_attachment 
ON hierarchy_app.attached_entity ( 
    tenant_id, 
    node_id, 
    COALESCE(owner_service, ''), 
    entity_type, 
    entity_id 
) 
WHERE detached_at IS NULL; 

CREATE INDEX IF NOT EXISTS ix_active_node_attachments 
ON hierarchy_app.attached_entity (tenant_id, node_id, id) 
WHERE detached_at IS NULL;