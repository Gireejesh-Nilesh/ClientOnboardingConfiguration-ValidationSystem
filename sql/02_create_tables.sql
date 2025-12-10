
USE ClientOnboarding;
GO

-- Clients master
CREATE TABLE dbo.Client (
    ClientID INT IDENTITY(1,1) PRIMARY KEY,
    ClientCode VARCHAR(50) NOT NULL UNIQUE,
    ClientName VARCHAR(200) NOT NULL,
    Industry VARCHAR(100),
    Country VARCHAR(100),
    IsActive BIT DEFAULT 0, -- active after onboarding complete
    CreatedAt DATETIME DEFAULT SYSUTCDATETIME(),
    CreatedBy VARCHAR(100)
);

-- Modules/features that can be enabled per client
CREATE TABLE dbo.ProductModule (
    ModuleID INT IDENTITY(1,1) PRIMARY KEY,
    ModuleName VARCHAR(100) NOT NULL UNIQUE,
    Description VARCHAR(400)
);

-- Client configuration / feature toggles
CREATE TABLE dbo.ClientConfig (
    ConfigID INT IDENTITY(1,1) PRIMARY KEY,
    ClientID INT NOT NULL,
    ModuleID INT NOT NULL,
    IsEnabled BIT DEFAULT 0,
    ConfigJson NVARCHAR(MAX) NULL,
    CONSTRAINT FK_ClientConfig_Client FOREIGN KEY (ClientID) REFERENCES dbo.Client(ClientID),
    CONSTRAINT FK_ClientConfig_Module FOREIGN KEY (ModuleID) REFERENCES dbo.ProductModule(ModuleID),
    CONSTRAINT UQ_Client_Module UNIQUE (ClientID, ModuleID)
);

-- Roles table
CREATE TABLE dbo.Role (
    RoleID INT IDENTITY(1,1) PRIMARY KEY,
    RoleName VARCHAR(100) NOT NULL UNIQUE,
    Description VARCHAR(400)
);

-- Users for a client (client-specific users)
CREATE TABLE dbo.ClientUser (
    UserID INT IDENTITY(1,1) PRIMARY KEY,
    ClientID INT NOT NULL,
    UserName VARCHAR(150) NOT NULL,
    Email VARCHAR(200) NOT NULL,
    IsActive BIT DEFAULT 1,
    CreatedAt DATETIME DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_ClientUser_Client FOREIGN KEY (ClientID) REFERENCES dbo.Client(ClientID),
    CONSTRAINT UQ_ClientUser_Email_Client UNIQUE (ClientID, Email)
);

-- Mapping of users to roles (for each client)
CREATE TABLE dbo.UserRoleMapping (
    MappingID INT IDENTITY(1,1) PRIMARY KEY,
    UserID INT NOT NULL,
    RoleID INT NOT NULL,
    AssignedAt DATETIME DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_UserRole_User FOREIGN KEY (UserID) REFERENCES dbo.ClientUser(UserID),
    CONSTRAINT FK_UserRole_Role FOREIGN KEY (RoleID) REFERENCES dbo.Role(RoleID),
    CONSTRAINT UQ_User_Role UNIQUE (UserID, RoleID)
);

-- Onboarding process logs & status (per client)
CREATE TABLE dbo.OnboardingLog (
    LogID INT IDENTITY(1,1) PRIMARY KEY,
    ClientID INT NOT NULL,
    StepName VARCHAR(200),
    Status VARCHAR(50), -- Started, Success, Failed
    Message VARCHAR(1000) NULL,
    LoggedAt DATETIME DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_OnboardingLog_Client FOREIGN KEY (ClientID) REFERENCES dbo.Client(ClientID)
);

-- Error log (validation errors)
CREATE TABLE dbo.ValidationError (
    ErrorID INT IDENTITY(1,1) PRIMARY KEY,
    ClientID INT NULL,
    ErrorCode VARCHAR(50),
    ErrorMessage VARCHAR(1000),
    OccurredAt DATETIME DEFAULT SYSUTCDATETIME(),
    ContextJson NVARCHAR(MAX) NULL
);
GO
