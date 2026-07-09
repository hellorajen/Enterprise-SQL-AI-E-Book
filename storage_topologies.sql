# storage_topologies.sql
# purpose: Demonstrates the creation of a storage topology schema with partitioned time-series vector storage

SQL
-- HIGH-VELOCITY TIME-SERIES VECTOR STORAGE LAYOUT
CREATE DATABASE LogisticsTelemetry;
GO
USE LogisticsTelemetry;
GO

-- 1. Define Partition Function based on hourly logging intervals
CREATE PARTITION FUNCTION pf_LogisticsHourly (DATETIME2)
AS RANGE RIGHT VALUES (
    '2026-06-20 20:00:00', 
    '2026-06-20 21:00:00', 
    '2026-06-20 22:00:00'
);
GO

-- 2. Define Partition Scheme mapping to primary filegroups
CREATE PARTITION SCHEME ps_LogisticsTelemetry
AS PARTITION pf_LogisticsHourly
ALL TO ([PRIMARY]);
GO

-- 3. Construct the Partitioned Ingestion Ledger Table
CREATE TABLE dbo.FleetTelemetryLogs (
    TrackingID INT IDENTITY(1,1) NOT NULL,
    LogTimestamp DATETIME2 NOT NULL,
    VehicleID VARCHAR(50) NOT NULL,
    RouteAnomalySummary VARCHAR(MAX) NOT NULL,
    TelemetryVector VECTOR(1536) NOT NULL, -- 1536-Dimensional Route Embedding
    CONSTRAINT PK_FleetTelemetryLogs PRIMARY KEY CLUSTERED (LogTimestamp, TrackingID)
) ON ps_LogisticsTelemetry(LogTimestamp);
GO

-- 4. Deploy a focused non-clustered vector index over the partitioned structure
CREATE VECTOR INDEX idx_FleetTelemetry_Vectors
ON dbo.FleetTelemetryLogs (TelemetryVector)
USING DiskANN 
WITH (
    GRAPH_DEGREE = 16,          -- Lean graph degree optimized for fast time-series compilation
    SEARCH_LIST_SIZE = 64
);
GO
Deconstructing the Bounded Ingestion Query Plan
To prevent the query engine from falling into a full-table index scan, proximity queries evaluating real-time fleet adjustments must include exact partition key filters within the query predicates.
SQL
-- PRODUCTION-GRADE EXTREME OPTIMIZATION FILTER PATTERN
DECLARE @LiveIncidentVector VECTOR(1536) = (SELECT TOP 1 TelemetryVector FROM dbo.FleetTelemetryLogs ORDER BY TrackingID DESC);

-- The addition of explicit time boundaries ensures a Vector Index Seek occurs exclusively within the active partition partition
SELECT TOP 5 
    TrackingID,
    VehicleID,
    RouteAnomalySummary
FROM dbo.FleetTelemetryLogs
WHERE LogTimestamp >= '2026-06-20 21:00:00' AND LogTimestamp < '2026-06-20 22:00:00' -- Strict Partition Key Filter
ORDER BY VECTOR_DISTANCE('cosine', TelemetryVector, @LiveIncidentVector) ASC;
GO
