# automated_audit_tracking_4vector_lkp.sql
# purpose: Demonstrates the creation of an automated audit tracking schema with native vector indexing for high-dimensional semantic search, alongside Microsoft Purview extended properties for data governance and auditing.

-- 4. Deploy an Audit Logging Ledger to Track Vector Ingestion Passes
CREATE TABLE Compliance.VectorAccessAuditTrail (
    AuditID BIGINT IDENTITY(1,1) NOT NULL,
    ExecutingUser SYSNAME NOT NULL DEFAULT USER_NAME(),
    TargetProjectCode VARCHAR(150) NOT NULL,
    AccessTimestamp DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    QueryVectorProximity FLOAT NOT NULL,
    CONSTRAINT PK_VectorAccessAuditTrail PRIMARY KEY CLUSTERED (AccessTimestamp DESC, AuditID)
);
GO

-- 5. Build an Execution Wrapper to Enforce Audited Vector Discovery Passes
CREATE PROCEDURE Compliance.usp_AuditedVectorProximitySearch
    @InboundQueryVector VECTOR(1536),
    @FilterProjectCode VARCHAR(150)
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @CalculatedDistance FLOAT;
    
    -- Execute search pass while logging target metrics to the secure audit table
    INSERT INTO Compliance.VectorAccessAuditTrail (TargetProjectCode, QueryVectorProximity)
    SELECT TOP 1 
        @FilterProjectCode,
        VECTOR_DISTANCE('cosine', SemanticResearchVector, @InboundQueryVector)
    FROM Compliance.CorporateIntellectualProperty
    WHERE ProjectCode = @FilterProjectCode;
    
    -- Return the proximity results stream to the requesting AI Agent
    SELECT TOP 5 
        AssetID,
        ProjectCode,
        VECTOR_DISTANCE('cosine', SemanticResearchVector, @InboundQueryVector) AS VectorDistanceScore
    FROM Compliance.CorporateIntellectualProperty WITH (FORCESEEK)
    WHERE ProjectCode = @FilterProjectCode
    ORDER BY VectorDistanceScore ASC;
END;
GO
