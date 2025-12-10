-- Example: validate client 1
EXEC dbo.usp_ValidateClientSetup @ClientID = 1;

-- View latest validation errors
SELECT TOP 50 * FROM dbo.ValidationError ORDER BY OccurredAt DESC;

SELECT c.ClientID, c.ClientCode, c.ClientName, pm.ModuleName, cc.IsEnabled, cc.ConfigJson
FROM dbo.Client c
LEFT JOIN dbo.ClientConfig cc ON c.ClientID = cc.ClientID
LEFT JOIN dbo.ProductModule pm ON cc.ModuleID = pm.ModuleID
ORDER BY c.ClientID, pm.ModuleName;

SELECT ol.ClientID, c.ClientCode, c.ClientName, ol.StepName, ol.Status, ol.Message, ol.LoggedAt
FROM dbo.OnboardingLog ol
JOIN dbo.Client c ON ol.ClientID = c.ClientID
WHERE ol.Status = 'Failed'
ORDER BY ol.LoggedAt DESC;

SELECT cu.ClientID, cu.UserID, cu.Email, cu.UserName
FROM dbo.ClientUser cu
WHERE NOT EXISTS (SELECT 1 FROM dbo.UserRoleMapping urm WHERE urm.UserID = cu.UserID)
ORDER BY cu.ClientID;

SELECT 
    (SELECT COUNT(*) FROM dbo.Client) AS TotalClients,
    (SELECT COUNT(*) FROM dbo.ProductModule) AS TotalModules,
    (SELECT COUNT(*) FROM dbo.ClientUser) AS TotalUsers;
