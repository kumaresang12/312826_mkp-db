CREATE SCHEMA IF NOT EXISTS neump;
 

 CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

 -- =========================
-- Asset Type
-- =========================
CREATE TABLE IF NOT EXISTS neump.asset_type (
   asset_type_id integer NOT NULL GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
   asset_type_name VARCHAR(150) NOT NULL,
   description TEXT,
   is_active BOOLEAN DEFAULT TRUE,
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
-- Project Details
-- =========================
CREATE TABLE IF NOT EXISTS neump.project_details
(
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
-- industry_category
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
   catalog_id INT DEFAULT 1,
   catalog_data_id INT DEFAULT 1,
   CONSTRAINT fk_agent_department
       FOREIGN KEY (department_id)
       REFERENCES neump.department(department_id)
       ON DELETE SET NULL,
   CONSTRAINT fk_agent_catalog
       FOREIGN KEY (catalog_id)
       REFERENCES neump.catalog(catalog_id)
       ON DELETE SET NULL,
   CONSTRAINT fk_agent_catalog_data
       FOREIGN KEY (catalog_data_id)
       REFERENCES neump.catalog_data(catalog_data_id)
       ON DELETE SET NULL
);
 
 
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
   created_by VARCHAR(64) ,
   updated_at TIMESTAMP DEFAULT now() ,       
   CONSTRAINT fk_agent_asset_type
       FOREIGN KEY (asset_type_id)
       REFERENCES neump.asset_type(asset_type_id) 
);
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
-- COmpliance check 
-- =========================
CREATE TABLE IF NOT EXISTS neump.compliance_check
(
    compliance_check_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    compliance_check_name text ,
    description text ,
    fix_suggestion text,
    category text ,
    is_active boolean DEFAULT true,
    is_mandatory boolean DEFAULT false,
    url text ,
    audience TEXT[] NOT NULL
        CHECK (audience <@ ARRAY['Internal', 'Consumer-Facing']),
    asset_type text[]  NOT NULL,
    severity text  NOT NULL,
    contribution_type TEXT[] NOT NULL
        CHECK (contribution_type <@ ARRAY['package', 'hosted', 'source_code']),
    compliance_check_type text  NOT NULL
   
);

-- =========================
-- Provision
-- =========================
CREATE TABLE neump.provision
(
  id integer NOT NULL GENERATED ALWAYS AS IDENTITY ,
  order_Id UUID NOT NULL,
  name character varying(64),
  status TEXT,
  assets VARCHAR(50)[],
  order_type TEXT,
  PRIMARY KEY (id)
);
 
-- =========================
-- Triggers & Function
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

-- Index for contributions
CREATE INDEX idx_cv_contribution_status
ON neump.contribution_validation (contribution_id, validator_status);

 
CREATE OR REPLACE FUNCTION neump.agent_validation_status()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    -- Run only when status actually changes
    IF NEW.validator_status IS DISTINCT FROM OLD.validator_status THEN

        /* If ANY validation FAILED → mark agent as FAILED */
        IF EXISTS (
            SELECT 1
            FROM neump.contribution_validation cv
            WHERE cv.contribution_id = NEW.contribution_id
              AND cv.validator_status = 'failed'
        ) THEN
            UPDATE neump.agent
            SET validation_status = 'failed',
                is_publish = FALSE,
                updated_at = now()
            WHERE contribution_id = NEW.contribution_id;

        /* Else if ALL validations  PASSED → mark agent as VALIDATED */
        ELSIF NOT EXISTS (
            SELECT 1
            FROM neump.contribution_validation cv
            WHERE cv.contribution_id = NEW.contribution_id
              AND cv.validator_status <> 'passed'
        ) THEN
            UPDATE neump.agent
            SET validation_status = 'validated',
                is_publish = TRUE,
                updated_at = now()
            WHERE contribution_id = NEW.contribution_id;
        END IF;

    END IF;

    RETURN NEW;
END;
$$;

CREATE OR REPLACE TRIGGER trg_agent_validation
    AFTER UPDATE OF validator_status
    ON neump.contribution_validation
    FOR EACH ROW
    EXECUTE FUNCTION neump.agent_validation_status();
    
 

 -- =========================
-- object_storage_config
-- =========================


CREATE TABLE neump.object_storage_config
(
    object_storage_id integer NOT NULL GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    storage_type character varying(150) NOT NULL,
    bucket_name TEXT NOT NULL,
    region TEXT NOT NULL,
    access_key TEXT NOT NULL,
    secret_key TEXT NOT NULL,
    is_active boolean DEFAULT true
);



 -- =========================
-- test db connection for db mcp
-- =========================

CREATE TABLE IF NOT EXISTS neump.testconnection
(
    id integer NOT NULL GENERATED ALWAYS AS IDENTITY ,
    name character varying(100) ,
    is_active boolean DEFAULT true
);

 -- =========================
-- application configuration(eg. postgres,miluvs,scm)
-- =========================

CREATE TABLE IF NOT EXISTS neump.app_configurations
(
    id integer NOT NULL GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    config_type character varying(50) NOT NULL,
    config_name character varying(100)  NOT NULL,
    config_data jsonb NOT NULL,
    is_active boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (config_type, config_name)
)

--====================
-- validation table ( for industry specific validation )
--=====================

CREATE TABLE IF NOT EXISTS neump.validation
(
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

--====================
-- catalog table 
--=====================

CREATE TABLE neump.catalog (
    catalog_id integer NOT NULL GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    catalog_name VARCHAR(255) NOT NULL,
    catalog_description TEXT,
    is_active BOOLEAN DEFAULT TRUE
);

--====================
-- catalog data table 
--=====================

CREATE TABLE neump.catalog_data (
    catalog_data_id int NOT NULL GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    catalog_id INT NOT NULL,
    catalog_data_name VARCHAR(255) NOT NULL,
    is_active BOOLEAN DEFAULT FALSE,
    icon TEXT DEFAULT 'Users',
    CONSTRAINT fk_catalogdata_catalog
        FOREIGN KEY (catalog_id)
        REFERENCES neump.catalog(catalog_id)
        ON DELETE CASCADE
);
 
--==================================
-- navigation pane configuration  
--====================================

CREATE TABLE neump.navigation_pane_configuration (
    navigation_pane_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    navigation_pane_name VARCHAR(150) NOT NULL,
    navigation_pane_description TEXT,
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);