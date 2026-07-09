# spatial_vector_underwriting_schema.sql
# purpose: Demonstrates the creation of a spatial vector underwriting schema with geospatial vector storage and native vector indexing for high-dimensional semantic search.

SQL
-- GLOBAL INSURANCE RISK UNDERWRITING TOPOLOGY
CREATE DATABASE InsuranceUnderwritingCore;
GO
USE InsuranceUnderwritingCore;
GO

CREATE SCHEMA Underwriting;
GO

-- 1. Construct the Central Policy Risk Ledger Table
CREATE TABLE Underwriting.PolicyRiskProfiles (
    PolicyID INT IDENTITY(70001,1) NOT NULL,
    PolicyHolderCode VARCHAR(100) NOT NULL,
    MaxCoverageLimit MONEY NOT NULL,
    PropertyLocation GEOGRAPHY NOT NULL,           -- Spatial Coordinate Boundary (SRID 4326)
    HistoricalClaimsText VARCHAR(MAX) NOT NULL,
    StructuralHazardVector VECTOR(1536) NOT NULL,  -- 1536-Dimensional Property Risk Embedding
    ActuarialRiskTier VARCHAR(20) NOT NULL DEFAULT 'Standard',
    
    CONSTRAINT PK_PolicyRiskProfiles PRIMARY KEY CLUSTERED (PolicyID)
);
GO

-- Create a Spatial Index to support high-speed regional catastrophe fencing
CREATE SPATIAL INDEX SPIX_Policy_SpatialLocation
ON Underwriting.PolicyRiskProfiles (PropertyLocation);
GO

-- 2. Build a high-precision vector index optimized for deep hazard matching
CREATE VECTOR INDEX idx_Underwriting_Hazard_Vectors
ON Underwriting.PolicyRiskProfiles (StructuralHazardVector)
USING DiskANN 
WITH (
    GRAPH_DEGREE = 24,          -- Balanced connectivity for dense hazard characteristics
    SEARCH_LIST_SIZE = 64       -- Optimized to maintain precision during spatial filtering passes
);
GO
