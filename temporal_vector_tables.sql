# temporal_vector_tables.sql
# purpose: Demonstrates the creation of a temporal vector schema with time-series vector storage and native vector indexing for high-dimensional semantic search.

SQL
-- HIGH-FREQUENCY AML TRANSACTIONAL LEDGER TOPOLOGY
CREATE DATABASE FinancialRiskCore;
GO
USE FinancialRiskCore;
GO

-- 1. Create history-tracked ledger table for behavioral profiles
CREATE TABLE dbo.AccountBehavioralProfiles (
    AccountID INT NOT NULL,
    RiskTier VARCHAR(20) NOT NULL,
    DailyVelocityLimit MONEY NOT NULL,
    BehavioralPatternVector VECTOR(1536) NOT NULL, -- 1536-Dimensional Transaction Pattern Embedding
    SysStartTime DATETIME2 GENERATED ALWAYS AS ROW START NOT NULL,
    SysEndTime DATETIME2 GENERATED ALWAYS AS ROW END NOT NULL,
    CONSTRAINT PK_AccountBehavioralProfiles PRIMARY KEY CLUSTERED (AccountID),
    PERIOD FOR SYSTEM_TIME (SysStartTime, SysEndTime)
)
WITH (SYSTEM_VERSIONING = ON (HISTORY_TABLE = dbo.AccountBehavioralProfilesHistory));
GO

-- 2. Deploy an AVX-512 optimized vector index over the active behavioral profiles
CREATE VECTOR INDEX idx_Behavioral_Vectors
ON dbo.AccountBehavioralProfiles (BehavioralPatternVector)
USING DiskANN 
WITH (
    GRAPH_DEGREE = 24,          -- Balanced graph connectivity optimized for highly dynamic records
    SEARCH_LIST_SIZE = 80       -- Optimized to maintain low latency under concurrent high-throughput workloads
);
GO
