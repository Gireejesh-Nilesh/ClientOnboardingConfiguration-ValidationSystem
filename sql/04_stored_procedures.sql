USE ClientOnboarding;
GO

-- Procedure: Bulk onboard clients (simple example)
CREATE OR ALTER PROCEDURE dbo.usp_BulkOnboardClients
    @ClientCode VARCHAR(50),
    @ClientName VARCHAR(200),
    @Industry VARCHAR(100),
    @Country VARCHAR(100),
    @CreatedBy VARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        INSERT INTO dbo.Client (ClientCode, ClientName, Industry, Country, IsActive, CreatedBy)
        VALUES (@ClientCode, @ClientName, @Industry, @Country, 0, @CreatedBy);

        DECLARE @NewID INT = SCOPE_IDENTITY();
        INSERT INTO dbo.OnboardingLog (ClientID, StepName, Status, Message)
        VALUES (@NewID, 'Upload Client Master', 'Success', 'Bulk onboarded');

        SELECT @NewID AS ClientID;
    END TRY
    BEGIN CATCH
        INSERT INTO dbo.ValidationError (ClientID, ErrorCode, ErrorMessage, ContextJson)
        VALUES (NULL, 'ONBOARD_ERR', ERROR_MESSAGE(), '');
        THROW;
    END CATCH
END;
GO

-- Procedure: Validate client setup (core QA routine)
CREATE OR ALTER PROCEDURE dbo.usp_ValidateClientSetup
    @ClientID INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @errors TABLE (ErrorCode VARCHAR(50), ErrorMessage VARCHAR(1000), Context NVARCHAR(MAX));

    -- 1. Client exists?
    IF NOT EXISTS (SELECT 1 FROM dbo.Client WHERE ClientID = @ClientID)
    BEGIN
        INSERT INTO @errors VALUES ('CLIENT_NOT_FOUND','Client not found',NULL);
        -- record and return
        INSERT INTO dbo.ValidationError (ClientID, ErrorCode, ErrorMessage) SELECT @ClientID, ErrorCode, ErrorMessage FROM @errors;
        SELECT * FROM @errors; RETURN;
    END

    -- 2. Required module: Core HR must be enabled
    IF NOT EXISTS (SELECT 1 FROM dbo.ClientConfig WHERE ClientID=@ClientID AND ModuleID = (SELECT ModuleID FROM dbo.ProductModule WHERE ModuleName='Core HR') AND IsEnabled=1)
    BEGIN
        INSERT INTO @errors VALUES ('COREHR_NOT_ENABLED','Core HR module not enabled',NULL);
    END

    -- 3. At least one active user exists with valid email and username
    IF NOT EXISTS (SELECT 1 FROM dbo.ClientUser WHERE ClientID=@ClientID AND IsActive=1 AND LEN(ISNULL(UserName,''))>0 AND LEN(ISNULL(Email,''))>3)
    BEGIN
        INSERT INTO @errors VALUES ('NO_VALID_USER','No active users with valid username/email',NULL);
    END

    -- 4. Each active user must have at least one role mapping
    INSERT INTO @errors
    SELECT 'USER_ROLE_MISSING', CONCAT('User missing role mapping: ', cu.UserID, ':', cu.Email),
           JSON_QUERY('{"UserID":'+CAST(cu.UserID AS VARCHAR(10)) + ',"Email":"' + ISNULL(cu.Email,'')+'"}')
    FROM dbo.ClientUser cu
    WHERE cu.ClientID = @ClientID AND cu.IsActive = 1
      AND NOT EXISTS (SELECT 1 FROM dbo.UserRoleMapping urm WHERE urm.UserID = cu.UserID);

    -- 5. Check for duplicate emails within client
    INSERT INTO @errors
    SELECT 'DUPLICATE_EMAIL', CONCAT('Duplicate email: ', Email), JSON_QUERY('{"Email":"' + Email + '"}')
    FROM dbo.ClientUser
    WHERE ClientID = @ClientID AND Email IS NOT NULL
    GROUP BY Email
    HAVING COUNT(*) > 1;

    -- 6. Missing configuration for payroll if Compensation module enabled
    IF EXISTS (SELECT 1 FROM dbo.ClientConfig WHERE ClientID=@ClientID AND ModuleID = (SELECT ModuleID FROM dbo.ProductModule WHERE ModuleName='Compensation') AND IsEnabled=1)
    BEGIN
        -- example check: currency must be set in ConfigJson
        IF NOT EXISTS (SELECT 1 FROM dbo.ClientConfig WHERE ClientID=@ClientID AND ModuleID = (SELECT ModuleID FROM dbo.ProductModule WHERE ModuleName='Compensation') AND IsEnabled=1 AND ConfigJson LIKE '%currency%')
        BEGIN
            INSERT INTO @errors VALUES ('COMP_CURRENCY_MISSING','Compensation module enabled but currency config missing',NULL);
        END
    END

    -- Persist errors to ValidationError table
    IF EXISTS (SELECT 1 FROM @errors)
    BEGIN
        INSERT INTO dbo.ValidationError (ClientID, ErrorCode, ErrorMessage, ContextJson)
        SELECT @ClientID, ErrorCode, ErrorMessage, Context FROM @errors;
    END

    -- Return summary for UI
    SELECT CASE WHEN EXISTS (SELECT 1 FROM @errors) THEN 0 ELSE 1 END AS IsReady, COUNT(*) AS ErrorCount FROM @errors;
    -- Optionally return full errors
    SELECT * FROM @errors;
END;
GO

-- Procedure: Check user-role mapping across client (report)
CREATE OR ALTER PROCEDURE dbo.usp_CheckUserRoleMapping
    @ClientID INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT cu.UserID, cu.UserName, cu.Email, r.RoleName, urm.AssignedAt
    FROM dbo.ClientUser cu
    LEFT JOIN dbo.UserRoleMapping urm ON cu.UserID = urm.UserID
    LEFT JOIN dbo.Role r ON urm.RoleID = r.RoleID
    WHERE cu.ClientID = @ClientID
    ORDER BY cu.UserID;
END;
GO
