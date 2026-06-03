--------Ecosystem Partner Insertion ------------------
INSERT INTO neump.ecosystem_partner (ecosystem_partner_name, description, is_active, image) VALUES ('Google', 'Sample ecosystem partner description', TRUE, 'google.png');
 
INSERT INTO neump.ecosystem_partner (ecosystem_partner_name, description, is_active, image) VALUES ('Microsoft description 
', 'Sample ecosystem partner description', TRUE, 'microsoft-logo.png');
 
-----Industry Insertion -----------------------
INSERT INTO neump.industry (industry_name, description, is_active, image) VALUES ('Banking', 'sample industry description', TRUE, 'bank.svg');
 
INSERT INTO neump.industry (industry_name, description, is_active, image) VALUES ('Retail', 'sample industry description', TRUE, 'retail.svg');
 
INSERT INTO neump.industry (industry_name, description, is_active, image) VALUES ('Healthcare', 'sample industry description', TRUE, 'heart.svg');
 
INSERT INTO neump.industry (industry_name, description, is_active, image) VALUES ('Insurance', 'sample industry description', TRUE, 'Insurance.svg');
 
INSERT INTO neump.industry (industry_name, description, is_active, image) VALUES ('Telecom', 'sample industry description', TRUE, 'telecom.svg');
 
INSERT INTO neump.industry (industry_name, description, is_active, image) VALUES ('Logistics', 'sample industry description', TRUE, 'Logistics.svg');
 
INSERT INTO neump.industry (industry_name, description, is_active, image) VALUES ('Software development', 'sample industry description', TRUE, 'code.svg');
 
----- solution insertion ----------------------------
 
INSERT INTO neump.solution (solution_name, description, is_active, image, reference_table_name) VALUES ('Agents', 'Instantly deploy ready-to-use AI agents designed to automate specific tasks across your business functions.', TRUE, NULL, 'agent');
 
INSERT INTO neump.solution (solution_name, description, is_active, image, reference_table_name) VALUES ('Agentic Solution', 'Instantly deploy ready-to-use AI agents designed to automate specific tasks across your business functions.', TRUE, NULL, 'agenticsolution');
 
INSERT INTO neump.solution (solution_name, description, is_active, image, reference_table_name) VALUES ('MCP', 'Instantly deploy ready-to-use AI agents designed to automate specific tasks across your business functions.', TRUE, NULL, 'mcp');


-----  industry_category insertion ----------------------------

INSERT INTO neump.industry_category
    (industry_category_name, description, is_active)
VALUES
    ('Resources', 'Industries related to natural resources, energy, and mining', TRUE),
    ('Products', 'Industries focused on manufacturing, consumer goods, and retail products', TRUE),
    ('H&PS', 'Healthcare and Public Sector related industries', TRUE),
    ('Financial Services', 'Banking, insurance, and financial institutions', TRUE),
    ('CMT', 'Communications, Media, and Technology industries', TRUE);


-- Dummy insert for neump.skill
-- Note: asset_id is auto-set by trigger (trg_skill_asset_insert)

INSERT INTO neump.skill (
    name,
    description,
    type,
    version,
    publisher,
    license,
    executable,
    domain,
    department,
    capabilities,
    integrations,
    published,
    active,
    status,
    repo_url,
    branch,
    merge_ref,
    catalog,
    catalog_data,
    runtime,
    deployed,
    usage,
    created_by,
    updated_by
)
VALUES (
    'plan-text-normalizer-demo',
    'Dummy deployed skill for testing contribution flow',
    'deployed',
    '1.0.0',
    'user',
    'MIT',
    TRUE,
    ARRAY[1,2],
    1,
    ARRAY['Skill Discovery','Schema Contract'],
    ARRAY['API Generation Agent'],
    FALSE,
    TRUE,
    'submitted',
    NULL,
    NULL,
    '',
    ARRAY[1],
    ARRAY[10],
    'api',
    TRUE,
    '{"rating":"4.8","total_runs":"10"}'::jsonb,
    'user',
    'user'
);