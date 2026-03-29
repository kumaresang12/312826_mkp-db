---------------GRANT PERMISSIONS--------------
CREATE ROLE neumpreadwrite;
GRANT SELECT, INSERT, UPDATE ON ALL TABLES IN SCHEMA neump to neumpreadwrite;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA neump TO neumpreadwrite;
GRANT ALL Privileges on SCHEMA neump TO neumpreadwrite;
GRANT neumpreadwrite TO neumpreadwriteuser;