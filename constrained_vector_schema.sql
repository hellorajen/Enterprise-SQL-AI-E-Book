# constrained_vector_schema.sql
# purpose: Demonstrates the creation of a constrained vector schema with relational integrity and native vector indexing for high-dimensional semantic search.


SQL
-- ENTERPRISE TRANSACTIONAL-VECTOR TOPOLOGY
CREATE DATABASE EnterpriseCoreDB;
GO
USE EnterpriseCoreDB;
GO

CREATE SCHEMA Operations;
GO

-- 1. Create a reference lookup table to establish foreign key constraints
CREATE TABLE Operations.CustomerTiers (
    TierID INT NOT NULL,
    TierName VARCHAR(512) NOT NULL,
    DiscountRate DECIMAL(5,2) NOT NULL,
    CONSTRAINT PK_CustomerTiers PRIMARY KEY CLUSTERED (TierID),
    CONSTRAINT CHK_DiscountRange CHECK (DiscountRate >= 0.00 AND DiscountRate <= 100.00)
);

-- Populate reference data
INSERT INTO Operations.CustomerTiers (TierID, TierName, DiscountRate)
VALUES (1, 'Enterprise Platinum', 15.00), (2, 'Corporate Gold', 10.00);
GO

-- 2. Construct the primary constrained table containing high-dimensional vectors
CREATE TABLE Operations.CustomerInteractionLogs (
    InteractionID BIGINT IDENTITY(1,1) NOT NULL,
    CustomerID INT NOT NULL,
    CustomerTierID INT NOT NULL,
    LogTimestamp DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    TransactionValue MONEY NOT NULL,
    InteractionSummary VARCHAR(MAX) NOT NULL,
    InteractionVector VECTOR(1536) NOT NULL, -- 1536-Dimensional Semantic Text Embedding
    
    -- Enforce strict relational constraints
    CONSTRAINT PK_CustomerInteractionLogs PRIMARY KEY CLUSTERED (InteractionTimestamp DESC, InteractionID),
    CONSTRAINT FK_Logs_CustomerTiers FOREIGN KEY (CustomerTierID) REFERENCES Operations.CustomerTiers(TierID),
    CONSTRAINT CHK_PositiveTransaction CHECK (TransactionValue >= 0.00)
);
GO

-- 3. Deploy the native vector index directly over the constrained table structure
CREATE VECTOR INDEX idx_Interaction_Vectors
ON Operations.CustomerInteractionLogs (InteractionVector)
USING DiskANN 
WITH (
    GRAPH_DEGREE = 24,          -- Balanced connectivity for deep semantic lookups
    SEARCH_LIST_SIZE = 64       -- Optimized for high recall precision
);
GO
Proximity Execution Plan Verification
The query below confirms that the engine evaluates scalar constraint filters and vector distance queries concurrently within a single execution plan, without data duplication or external pipeline calls.
SQL
-- EXECUTING NATIVE VECTOR PROXIMITY SEARCH WITH RELATIONAL FILTERING
DECLARE @InboundQueryVector VECTOR(1536) = (SELECT TOP 1 InteractionVector FROM Operations.CustomerInteractionLogs ORDER BY InteractionID DESC);

SELECT TOP 10 
    InteractionID,
    CustomerID,
    TransactionValue,
    VECTOR_DISTANCE('cosine', InteractionVector, @InboundQueryVector) AS SemanticProximityDistance
FROM Operations.CustomerInteractionLogs WITH (FORCESEEK)
WHERE CustomerTierID = 1 -- Scalar constraint filter applied at the data layer
  AND TransactionValue > 500.00 -- Range criteria evaluation
ORDER BY SemanticProximityDistance ASC;
GO
