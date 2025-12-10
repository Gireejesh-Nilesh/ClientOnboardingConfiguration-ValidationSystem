SELECT c.ClientID, c.ClientCode, c.ClientName
FROM dbo.Client c
WHERE NOT EXISTS (SELECT 1 FROM dbo.ClientConfig cc WHERE cc.ClientID = c.ClientID AND cc.IsEnabled = 1);

SELECT * FROM dbo.ClientUser
WHERE LEN(ISNULL(UserName,'')) = 0 OR Email NOT LIKE '%_@_%_.%';

SELECT ClientCode, COUNT(*) FROM dbo.Client GROUP BY ClientCode HAVING COUNT(*) > 1;
SELECT ClientName, COUNT(*) FROM dbo.Client GROUP BY ClientName HAVING COUNT(*) > 1;

;WITH LastStep AS (
  SELECT ClientID, StepName, Status, ROW_NUMBER() OVER (PARTITION BY ClientID, StepName ORDER BY LoggedAt DESC) rn
  FROM dbo.OnboardingLog
)
SELECT ls.ClientID, c.ClientCode, ls.StepName, ls.Status
FROM LastStep ls
JOIN dbo.Client c ON ls.ClientID = c.ClientID
WHERE ls.rn = 1 AND ls.Status <> 'Success';

SELECT * FROM dbo.Client;

EXEC dbo.usp_CheckUserRoleMapping @ClientID = 1;
SELECT * FROM dbo.ClientConfig WHERE ClientID = 1;

EXEC dbo.usp_ValidateClientSetup @ClientID = 2;
SELECT TOP 10 * FROM dbo.ValidationError WHERE ClientID = 2 ORDER BY OccurredAt DESC;

SELECT * FROM dbo.OnboardingLog WHERE ClientID = 2 ORDER BY LoggedAt DESC;
