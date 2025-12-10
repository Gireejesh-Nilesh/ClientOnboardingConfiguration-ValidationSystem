# Client Onboarding Configuration & Validation System

## Overview

This project simulates the client onboarding workflow for a SaaS HR product:
Configuring modules, validating client setup, assigning user roles, and ensuring data completeness before go-live.

# Database Features

- Client Master
  Stores client identifiers, industry, location, activation status.

- Product Modules
  Configurable features like Core HR, Recruitment, Attendance, etc.

- Client Configuration
  Module-level configurations (e.g., timezones, shift settings, currencies).

- User & Role Mapping
  Assigns roles to client users for authorization & module access.

- Validation & Logging
  Logs onboarding steps, validation errors, and readiness status.

## Main SQL Concepts Used

Normalized schema design

Constraints (PK, FK, UNIQUE)

Stored procedures for onboarding automation

Error handling with TRY/CATCH

JSON configuration fields

Data validation & readiness checks

Reporting queries for implementation teams

## Key Stored Procedures

Procedure Description
usp_BulkOnboardClients -> Inserts new client & logs onboarding event
usp_ValidateClientSetup -> Runs automated checks and logs validation errors
usp_CheckUserRoleMapping -> Returns all user-role mappings for a client

## Validation Checks Performed

Mandatory modules enabled

Active users must have valid email, name

Users must have at least one role

Duplicate email detection

Missing module configuration keys

Summary error logging

## Project Structure

sql/
01_create_database.sql
02_create_tables.sql
03_insert_sample_data.sql
04_stored_procedures.sql
05_validation_scripts.sql
06_reporting_queries.sql

docs/
ER_Diagram.png
Data_Dictionary.md
Validation_Workflow.md

reports/
\*.csv

## How to Run

1. Open SSMS
2. Run all scripts inside /sql in order
3. Validate a client using:
4. EXEC usp_ValidateClientSetup 1;
5. View validation errors:
6. SELECT \* FROM ValidationError ORDER BY OccurredAt DESC;

## Learning Outcomes

You will learn:

How SaaS onboarding works behind the scenes

How to use SQL for implementation and validation

How to automate configuration checks

How to create readiness reports
