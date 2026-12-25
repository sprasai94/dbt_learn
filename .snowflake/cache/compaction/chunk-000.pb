
D
	README.md# dbt_learn*
Óô∑Ÿ 08797a5c7fcffd6ec4d714168359579b
Ö
.fast_dbt_learning/seeds/leave_type_mapping.csv¶country_code,source_leave_code,standard_leave_type,is_paid
US,PTO,Annual Leave,TRUE
US,SICK,Sick Leave,TRUE
US,UNPAID,Unpaid Leave,FALSE
DE,URLAUB,Annual Leave,TRUE
DE,KRANK,Sick Leave,TRUE
DE,UNBEZAHLT,Unpaid Leave,FALSE
IN,PL,Annual Leave,TRUE
IN,SL,Sick Leave,TRUE
IN,LOP,Unpaid Leave,FALSE
*
Åú∑Ÿ b713ae2c51d14953a63496ef4826c999
å
.fast_dbt_learning/seeds/department_mapping.csv≠country_code,source_department_name,standard_department_name
US,Engineering,Engineering
US,Human Resources,Human Resources
US,Finance,Finance
DE,Technik,Engineering
DE,Personalwesen,Human Resources
DE,Finanzen,Finance
IN,Technology,Engineering
IN,People Operations,Human Resources
IN,Accounts,Finance
*
˝õ∑Ÿ adefac6ff53caca95c4f41dfa9c074b4
∆
+fast_dbt_learning/seeds/country_mapping.csvkcountry_code,country_name,region,currency_code
US,United States,NA,USD
DE,Germany,EU,EUR
IN,India,APAC,INR
*
¯õ∑Ÿ 25487b405ca0ec45ce59491c5a5a5142
º
6fast_dbt_learning/tests/assert_days_taked_positive.sqlVselect
    leave_id,
    days_taken
from {{ ref('fct_leave') }}
where days_taken <= 0
*
èú∑Ÿ a603d2ae4a1863702ea5f49ede4f631e
ﬂ
5fast_dbt_learning/models/staging/stg_leave_events.sql˘with source as (

    select
        leave_id,
        employee_id,
        country_code,
        source_leave_code,
        leave_date,
        days_taken,
        source_updated_at
    from {{ source('raw', 'leave_events') }}

)

select
    leave_id,
    employee_id,
    country_code,
    source_leave_code,
    leave_date,
    days_taken,
    source_updated_at
from source
*
Íõ∑Ÿ f4076f57570b3068dbbca4ccd71f3e8a
ß
2fast_dbt_learning/models/staging/stg_employees.sqlƒwith source as (

    select
        employee_id,
        first_name,
        last_name,
        work_email,
        country_code,
        department_id,
        hire_date,
        employment_status,
        source_updated_at
    from {{ source('raw', 'employees') }}

)

select
    employee_id,
    first_name,
    last_name,
    work_email,
    country_code,
    department_id,
    hire_date,
    employment_status,
    source_updated_at
from source
*
Êõ∑Ÿ 9c6779ba9a43c6cbd124ec0bcbcfb3fc
˚
4fast_dbt_learning/models/staging/stg_departments.sqlñwith source as (

    select
        department_id,
        country_code,
        local_department_name,
        effective_from
    from {{ source('raw', 'departments') }}

)

select
    department_id,
    country_code,
    local_department_name,
    effective_from
from source
*
·õ∑Ÿ b37df1ed5301d7fef14da939a1251471
ﬂ
-fast_dbt_learning/models/marts/fact_leave.sqlÅ{{
    config(
        materialized='incremental',
        unique_key='leave_id'
    )
}}

with leave_data as (

    select
        leave_id,
        employee_id,
        leave_date,
        standard_leave_type,
        is_paid,
        days_taken,
        source_updated_at
    from {{ ref('int_leave_standardized') }}

)

select
    leave_id,
    employee_id,
    leave_date,
    standard_leave_type,
    is_paid,
    days_taken,
    {{ days_to_hours('days_taken') }} as hours_taken,
    source_updated_at
from leave_data

{% if is_incremental() %}
    where source_updated_at > (select max(source_updated_at) from {{ this }})
{% endif %}
*
–õ∑Ÿ ac81e78f683d216bca1bd5928f6c2ddc
à
/fast_dbt_learning/models/marts/dim_employee.sql®with employees as (

    select
        employee_id,
        first_name,
        last_name,
        country_code,
        country_name,
        region,
        department_id,
        standard_department_name,
        employment_status,
        hire_date
    from {{ ref('int_employees_standardized') }}

)

select
    employee_id,
    first_name || ' ' || last_name as employee_name,
    country_code,
    country_name,
    region,
    department_id,
    standard_department_name as department_name,
    employment_status,
    hire_date
from employees
*
Àõ∑Ÿ f1324d510f3dfebe3e5024218b871932
‹
1fast_dbt_learning/models/marts/dim_department.sql˙with departments as (

    select
        department_id,
        country_code,
        local_department_name,
        effective_from
    from {{ ref('stg_departments') }}

),

department_mapping as (

    select
        country_code,
        source_department_name,
        standard_department_name
    from {{ ref('department_mapping') }}

),

joined as (

    select
        d.department_id,
        d.country_code,
        dm.standard_department_name,
        d.effective_from
    from departments as d
    left join department_mapping as dm
        on d.country_code = dm.country_code
        and d.local_department_name = dm.source_department_name

)

select
    department_id,
    country_code,
    standard_department_name,
    effective_from
from joined
*
«õ∑Ÿ d5ac4ad3b91ae8e59c69b066124fb1c9
Ì
@fast_dbt_learning/models/intermediate/int_leave_standardized.sql¸with leave_events as (

    select
        leave_id,
        employee_id,
        country_code,
        source_leave_code,
        leave_date,
        days_taken,
        source_updated_at
    from {{ ref('stg_leave_events') }}

),

leave_type_mapping as (

    select
        country_code,
        source_leave_code,
        standard_leave_type,
        is_paid
    from {{ ref('leave_type_mapping') }}

),

joined as (

    select
        le.leave_id,
        le.employee_id,
        le.country_code,
        le.source_leave_code,
        ltm.standard_leave_type,
        ltm.is_paid,
        le.leave_date,
        le.days_taken,
        le.source_updated_at
    from leave_events as le
    left join leave_type_mapping as ltm
        on le.country_code = ltm.country_code
        and le.source_leave_code = ltm.source_leave_code

)

select
    leave_id,
    employee_id,
    country_code,
    source_leave_code,
    standard_leave_type,
    is_paid,
    leave_date,
    days_taken,
    source_updated_at
from joined
*
πõ∑Ÿ f31bc420b4b431480e03102ee353e97a
˝
Dfast_dbt_learning/models/intermediate/int_employees_standardized.sqlàwith employees as (

    select
        employee_id,
        first_name,
        last_name,
        work_email,
        country_code,
        department_id,
        hire_date,
        employment_status,
        source_updated_at
    from {{ ref('stg_employees') }}

),

departments as (

    select
        department_id,
        country_code,
        local_department_name
    from {{ ref('stg_departments') }}

),

department_mapping as (

    select
        country_code,
        source_department_name,
        standard_department_name
    from {{ ref('department_mapping') }}

),

country_mapping as (

    select
        country_code,
        country_name,
        region
    from {{ ref('country_mapping') }}

),

joined as (

    select
        e.employee_id,
        e.first_name,
        e.last_name,
        e.work_email,
        e.country_code,
        cm.country_name,
        cm.region,
        e.department_id,
        d.local_department_name,
        dm.standard_department_name,
        e.hire_date,
        e.employment_status,
        e.source_updated_at
    from employees as e
    left join departments as d
        on e.department_id = d.department_id
    left join department_mapping as dm
        on d.country_code = dm.country_code
        and d.local_department_name = dm.source_department_name
    left join country_mapping as cm
        on e.country_code = cm.country_code

)

select
    employee_id,
    first_name,
    last_name,
    work_email,
    country_code,
    country_name,
    region,
    department_id,
    local_department_name,
    standard_department_name,
    hire_date,
    employment_status,
    source_updated_at
from joined
*
¥õ∑Ÿ 43f2a449bdadf6ec36c0818c89b310bb
ò
8fast_dbt_learning/macros/helper/generate_schema_name.sqlØ{# use the custom schema name exactly as
specified, without the default prefix #}
{% macro generate_schema_name(custom_schema_name, node) -%}
    {%- if custom_schema_name is none -%}
        {{ default_schema }}
    {%- else -%}
        {{ custom_schema_name | trim }}
    {%- endif -%}
{%- endmacro %}*
´õ∑Ÿ 630c2baedf45b520b73a2276a70b9b17
Ò
1fast_dbt_learning/macros/helper/days_to_hours.sqlè{# Convert leave days to hours assuming an 8-hour workday. #}
{% macro days_to_hours(days_column) %}
    ({{ days_column }} * 8)
{% endmacro %}*
ßõ∑Ÿ d81278ebc7e470e03ee0494d70de4b2f
ˇ
fast_dbt_learning/packages.yml∞# Uncomment the lines below and run dbt deps to use the Snowflake semantic view materialization
# packages:
#   - package: Snowflake-Labs/dbt_semantic_view
#     version: 1.0.3*
Ôõ∑Ÿ 22c17294ec3f0022b26b795f03923cf1
ë

,fast_dbt_learning/models/staging/sources.yml¥	# staging layer schema definitions and descriptions
version: 2

sources:
  - name: raw
    database: EMPLOYEE_ANALYTICS
    schema: RAW
    tables:
      - name: employees
        description: Raw employee master data with personal info, department assignment, and hire details.
      - name: departments
        description: Raw department reference data with country-specific department names.
      - name: leave_events
        description: Raw leave transaction events with country-specific leave codes.

models:
  - name: stg_employees
    description: Staged employee data ‚Äî minimal transformation over the raw employees table.
    columns:
      - name: employee_id
        description: Unique identifier for each employee.

  - name: stg_departments
    description: Staged department data ‚Äî minimal transformation over the raw departments table.
    columns:
      - name: department_id
        description: Unique identifier for each country-specific department.

  - name: stg_leave_events
    description: Staged leave events ‚Äî minimal transformation over the raw leave transactions.
    columns:
      - name: leave_id
        description: Unique identifier for each leave transaction.*
›õ∑Ÿ eab77351d431afedb92631d658d24bba
¡
)fast_dbt_learning/models/marts/schema.ymlÁ# data tests for analytics marts ‚Äî referential integrity, uniqueness, not-null
version: 2

models:
  - name: dim_employee
    description: One row per employee with standardized department and country info.
    columns:
      - name: employee_id
        tests:
          - unique
          - not_null
      - name: department_id
        tests:
          - relationships:
              to: ref('dim_department')
              field: department_id

  - name: dim_department
    description: One row per country-specific department with standardized name.
    columns:
      - name: department_id
        tests:
          - unique
          - not_null

  - name: fct_leave
    description: One row per leave transaction with standardized leave type.
    columns:
      - name: leave_id
        tests:
          - unique
          - not_null
      - name: employee_id
        tests:
          - not_null
          - relationships:
              to: ref('dim_employee')
              field: employee_id*
‘õ∑Ÿ 8d7259593c0aa1b095724b568eeb70d4
€
0fast_dbt_learning/models/intermediate/schema.yml˙# intermediate layer schema definitions and descriptions
version: 2

models:
  - name: int_employees_standardized
    description: Employees enriched with standardized department names, country names, and regions via seed lookups.

  - name: int_leave_standardized
    description: Leave events enriched with standardized leave types and paid/unpaid indicators via seed lookups.*
Ωõ∑Ÿ 1cf77cf8d8a7683e10448e2a535cda1c
–
+fast_dbt_learning/dbt_projects_profiles.ymlÙ# The dbt_projects_profiles.yml works the same way as profiles.yml, but is specifically for dbt Projects on Snowflake.
# This allows your team to work seamlessly between local setups (~/.dbt/profiles.yml) and dbt Projects.
# You can rename this file to profiles.yml if you only work in Snowflake.

employee_analytics:
  target: dev
  outputs:
    dev:
      type: snowflake
      role: ACCOUNTADMIN
      warehouse: COMPUTE_WH
      database: EMPLOYEE_ANALYTICS
      schema: COMMON
      threads: 8
*
öõ∑Ÿ 2df049d910778bd0344e3910044da2d1
â
!fast_dbt_learning/dbt_project.yml∑# dbt project configuration for Global Employee Analytics
# profile: employee_analytics | version: 1.0.0
name: 'employee_analytics'
version: '1.0.0'
profile: 'employee_analytics'

# project component paths
model-paths: ["models"]
test-paths: ["tests"]
seed-paths: ["seeds"]
macro-paths: ["macros"]

# directories removed by dbt clean
clean-targets:
  - "target"
  - "dbt_packages"

# seed tables route to the SEEDS schema
seeds:
  employee_analytics:
    +schema: SEEDS

# persist model descriptions as Snowflake COMMENT on tables and views
models:
  employee_analytics:
    +persist_docs:
      relation: true
      columns: true
    staging:
      +materialized: view
      +schema: STAGING
    intermediate:
      +materialized: view
      +schema: INTERMEDIATE
    marts:
      +materialized: table
      +schema: MARTS*
ïõ∑Ÿ 16bf99c37812259dfa891da35122d484