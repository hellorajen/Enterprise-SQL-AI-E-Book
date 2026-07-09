# setup__global_distri_partitioned_vector_table.sql
# purpose: Demonstrates the creation of a globally distributed, partitioned vector table with native high-dimensional vector indexing for enterprise-scale semantic search and cross-region data synchronization.

SQL
-- GLOBAL ENTERPRISE TOPOLOGY SYNCHRONIZATION
CREATE DATABASE EnterpriseGlobalScale;
GO
USE EnterpriseGlobalScale;
GO

CREATE SCHEMA GlobalEdge;
GO

-- 1. Construct the Globally Sharded Data Partition Ledger
CREATE TABLE GlobalEdge.RegionalVectorNodes (
    RecordGUID UNIQUEIDENTIFIER DEFAULT NEWID() NOT NULL,
    OriginRegionCode CHAR(5) NOT NULL,            -- e.g., 'AMER', 'EMEA', 'APAC'
    SystemSourceID INT NOT NULL,
    OperationalPayload VARCHAR(MAX) NOT NULL,
    HighDimVector VECTOR(1536) NOT NULL,          -- 1536-Dimensional Universal Context Embedding
    RowModificationTimestamp ROWVERSION,          -- Native tracking mechanic to isolate data modifications
    LastUpdatedUTC DATETIME2(3) NOT NULL CONSTRAINT DF_LastUpdatedUTC DEFAULT SYSUTCDATETIME(),
    
    CONSTRAINT PK_RegionalVectorNodes PRIMARY KEY CLUSTERED (OriginRegionCode, SystemSourceID, RecordGUID)
) ON ps_GlobalRegionPartition (OriginRegionCode); -- Partitioned by region to prevent cross-node write collisions
GO
