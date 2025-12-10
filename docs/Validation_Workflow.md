1. Client Configuration Audit Report
Description
Shows enabled modules and configuration details for each client.

Generated Using:
SELECT ...
FROM ClientConfig;

Sample Output
| ClientID | ClientName          | ModuleName  | Enabled | ConfigJson                      |
| -------- | ------------------- | ----------- | ------- | ------------------------------- |
| 1        | BlueTech Solutions  | Core HR     | Yes     | {"timezone":"Asia/Kolkata"}     |
| 1        | BlueTech Solutions  | Attendance  | Yes     | {"shift":"9-6"}                 |
| 1        | BlueTech Solutions  | Analytics   | Yes     | {"reports":"enabled"}           |
| 2        | GreenFoods Pvt Ltd  | Core HR     | Yes     | {"timezone":"Asia/Kolkata"}     |
| 3        | HealthFirst Clinics | Core HR     | Yes     | {"timezone":"America/New_York"} |
| 3        | HealthFirst Clinics | Recruitment | Yes     | {"recruitment_flow":"enabled"}  |


2. User Role Mapping Report
Description
Shows which users have which roles; identifies users with missing roles.

Generated Using:
EXEC usp_CheckUserRoleMapping 1;

Sample Output
| UserID | UserName       | Email                                                   | RoleName   | AssignedAt          |
| -----: | -------------- | ------------------------------------------------------- | ---------- | ------------------- |
|      1 | Amit Kumar     | [amit@bluetech.com](mailto:amit@bluetech.com)           | Admin      | 2025-11-01 12:05:00 |
|      2 | Riya Sharma    | [riya@bluetech.com](mailto:riya@bluetech.com)           | HR Manager | 2025-11-01 12:06:00 |
|      3 | Suresh Rao     | [suresh@greenfoods.com](mailto:suresh@greenfoods.com)   | Recruiter  | 2025-11-01 12:07:00 |
|      4 | *Missing Name* | [unknown@greenfoods.com](mailto:unknown@greenfoods.com) | NULL       | NULL                |


3. Client Readiness / Validation Report
Description
Runs validation checks to determine whether a client is ready for go-live.

Generated Using:
EXEC usp_ValidateClientSetup 2;

Sample Output – Summary
| ClientID | IsReady  | ErrorCount |
| -------- | -------- | ---------- |
| 2        | 0 (Fail) | 3          |

Sample Output – Errors
| ErrorCode             | ErrorMessage                                        | ContextJson                       |
| --------------------- | --------------------------------------------------- | --------------------------------- |
| NO_VALID_USER         | No active users with valid username/email           | NULL                              |
| USER_ROLE_MISSING     | User missing role mapping: 4:unknown@greenfoods.com | {"UserID":4,"Email":"unknown..."} |
| COMP_CURRENCY_MISSING | Currency missing in Compensation configuration      | NULL                              |

4. Failed Onboarding Steps Report
Description
Shows onboarding steps with status = “Failed.”

Sample Output
| ClientID | ClientName         | StepName          | Status | Message                 |
| -------- | ------------------ | ----------------- | ------ | ----------------------- |
| 2        | GreenFoods Pvt Ltd | Configure Modules | Failed | Missing currency config |

5. Duplicate Email QA Report
Description
Finds clients where duplicate user emails exist.

Sample Output
| ClientID | Email                                                   | DuplicateCount |
| -------- | ------------------------------------------------------- | -------------- |
| 2        | [support@greenfoods.com](mailto:support@greenfoods.com) | 2              |
