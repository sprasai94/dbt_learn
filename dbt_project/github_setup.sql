-- One-time setup so a Git workspace can pull from and push to GitHub.
-- Replace the <placeholders>, then run with a role that has CREATE API INTEGRATION (e.g. ACCOUNTADMIN).
-- The PAT needs "Contents: Read and write" on the repository. Do not commit this file with a real token in it.

use role accountadmin;

-- GitHub username + personal access token
create or replace secret employee_analytics.common.github_pat
    type = password
    username = ''
    password = '';

-- Allows Snowflake to reach repos under your GitHub account using the secret above
create or replace api integration github_api_integration
    api_provider = git_https_api
    api_allowed_prefixes = ('https://github.com/sprasai94')
    allowed_authentication_secrets = (employee_analytics.common.github_pat)
    enabled = true;

-- Check the setup
show secrets like 'GITHUB_PAT' in schema employee_analytics.common;
describe integration github_api_integration;
