# relationalvector_core_pharma_schema.sql
# purpose: Demonstrates the creation of a relational vector schema for clinical pharmaceutical research with native vector indexing for high-dimensional semantic search.

SQL
-- CLINICAL PHARMA CORE REPOSITORY TOPOLOGY
CREATE DATABASE PharmaResearchCore;
GO
USE PharmaResearchCore;
GO

CREATE SCHEMA Research;
CREATE SCHEMA Compliance;
GO

-- 1. Construct the Central Regulatory Artifact Table
CREATE TABLE Research.ClinicalTrialDocuments (
    DocumentID INT IDENTITY(90001,1) NOT NULL,
    CompoundRegistryID VARCHAR(50) NOT NULL,
    ClinicalTrialPhase VARCHAR(20) NOT NULL,
    IsRegulatoryApproved BIT NOT NULL DEFAULT 0,
    RawStudyNarrative VARCHAR(MAX) NOT NULL,
    ScientificContextVector VECTOR(1536) NOT NULL,  -- 1536-Dimensional Medical Document Embedding
    CONSTRAINT PK_ClinicalTrialDocuments PRIMARY KEY CLUSTERED (DocumentID)
);
GO

-- 2. Construct an immutable database-level audit log table for RAG lineage tracking
CREATE TABLE Compliance.VectorSearchAuditTrail (
    AuditID BIGINT IDENTITY(1,1) NOT NULL,
    ExecutionTime DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    ExecutingUser VARCHAR(100) NOT NULL DEFAULT SUSER_SNAME(),
    TargetCompound VARCHAR(50) NOT NULL,
    MatchedDocumentID INT NOT NULL,
    ComputedDistance FLOAT NOT NULL,
    CONSTRAINT PK_VectorSearchAuditTrail PRIMARY KEY CLUSTERED (AuditID)
);
GO

-- 3. Deploy a high-precision DiskANN index over the scientific vector space
CREATE VECTOR INDEX idx_PharmaScience_Vectors
ON Research.ClinicalTrialDocuments (ScientificContextVector)
USING DiskANN 
WITH (
    GRAPH_DEGREE = 32,          -- High connectivity for deep scientific and nomenclature mapping
    SEARCH_LIST_SIZE = 128      -- Large candidate lookup size to maximize precision for RAG context
);
GO
