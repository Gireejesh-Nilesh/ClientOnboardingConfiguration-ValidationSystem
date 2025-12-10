USE ClientOnboarding;
GO

-- Product modules
INSERT INTO dbo.ProductModule (ModuleName, Description) VALUES
('Core HR','Employee master, org structure'),
('Compensation','Salary & benefits module'),
('Time & Attendance','Attendance and shifts'),
('Recruitment','ATS & hiring workflows'),
('Analytics','Reports & dashboards');

-- Roles
INSERT INTO dbo.Role (RoleName, Description) VALUES
('Admin','Full access'),
('HR Manager','HR operations access'),
('Payroll Manager','Payroll access'),
('Employee','Self-service access'),
('Recruiter','Hiring access');

-- Clients
INSERT INTO dbo.Client (ClientCode, ClientName, Industry, Country, IsActive, CreatedBy)
VALUES
('CLT1001','BlueTech Solutions','IT Services','India',0,'seeder'),
('CLT1002','GreenFoods Pvt Ltd','FMCG','India',0,'seeder'),
('CLT1003','HealthFirst Clinics','Healthcare','USA',0,'seeder'),
('CLT1004','EduPeak Academy','Education','India',0,'seeder');

-- Client Users (some intentionally incomplete for QA)
INSERT INTO dbo.ClientUser (ClientID, UserName, Email)
VALUES
(1,'Amit Kumar','amit@bluetech.com'),
(1,'Riya Sharma','riya@bluetech.com'),
(2,'Suresh Rao','suresh@greenfoods.com'),
(2,'','unknown@greenfoods.com'), -- missing name -> invalid
(3,'Dr. Paul','paul@healthfirst.com'),
(4,'Nisha Patel','nisha@edupeak.edu');

-- Client Config: enable some modules for some clients
INSERT INTO dbo.ClientConfig (ClientID, ModuleID, IsEnabled, ConfigJson)
VALUES
(1,1,1,'{"timezone":"Asia/Kolkata"}'),
(1,3,1,'{"shift":"9-6"}'),
(1,5,1,'{"reports":"enabled"}'),
(2,1,1,'{"timezone":"Asia/Kolkata"}'),
(2,2,1,'{"currency":"INR"}'),
(3,1,1,'{"timezone":"America/New_York"}'),
(3,4,1,'{"recruitment_flow":"enabled"}');

-- UserRoleMapping (some clients missing role mappings to test QA)
INSERT INTO dbo.UserRoleMapping (UserID, RoleID) VALUES
(1,1), -- Amit Admin
(2,2), -- Riya HR Manager
(3,5), -- Suresh Recruiter
(5,2); -- Dr. Paul HR Manager

-- Onboarding logs (sample)
INSERT INTO dbo.OnboardingLog (ClientID, StepName, Status, Message)
VALUES
(1,'Upload Client Master','Success','Client master uploaded'),
(1,'Configure Modules','Success','Core HR & T&A enabled'),
(2,'Upload Client Master','Success','Client master uploaded'),
(2,'Configure Modules','Failed','Missing currency config for payroll'),
(3,'Upload Client Master','Success','Client master uploaded');
GO
