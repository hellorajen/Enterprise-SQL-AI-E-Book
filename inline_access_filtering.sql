# inline_access_filtering.sql
# purpose: Demonstrates the creation of an inline access filtering schema with row-level security (RLS) policies for secure multi-tenant access to sensitive vector data, alongside native vector indexing for high-dimensional semantic search.

SQL
-- 4. Create the Inline Security Predicate Function
CREATE FUNCTION Security.fn_AccessPredicate (@ClientID INT)
RETURNS TABLE
WITH SCHEMABINDING
AS
RETURN (
    SELECT 1 
    FROM Security.UserAccessRights
    WHERE Username = USER_NAME() AND AllowedClientID = @ClientID
);
GO

-- 5. Bind the Security Policy to the Contracts Table
CREATE SECURITY POLICY Security.ContractsAccessPolicy
ADD FILTER PREDICATE Security.fn_AccessPredicate(ClientID)
ON Corpus.Contracts
WITH (STATE = ON);
GO
