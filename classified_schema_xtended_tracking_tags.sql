# classified_schema_xtended_tracking_tags.sql
# purpose: Demonstrates the creation of a classified schema with Microsoft Purview extended properties for data governance and auditing, alongside native vector indexing for high-dimensional semantic search.

SQL
-- ENTERPRISE DATA GOVERNANCE & PURVIEW AUDITING TOPOLOGY
CREATE DATABASE GovernanceTrustHub;
GO
USE GovernanceTrustHub;
GO

CREATE SCHEMA Compliance;
GO

-- 1. Construct the Central Enterprise Repository
CREATE TABLE Compliance.CorporateIntellectualProperty (
    AssetID INT IDENTITY(10001,1) NOT NULL,
    ProjectCode VARCHAR(150) NOT NULL,
    CoreCustodian VARCHAR(250) NOT NULL,
    UnstructuredResearchText VARCHAR(MAX) NOT NULL,
    SemanticResearchVector VECTOR(1536) NOT NULL, -- 1536-Dimensional R&D Embedding
    CONSTRAINT PK_CorporateIntellectualProperty PRIMARY KEY CLUSTERED (AssetID)
);
GO

-- 2. Deploy a high-precision vector index over the classified asset space
CREATE VECTOR INDEX idx_Purview_Governed_Vectors
ON Compliance.CorporateIntellectualProperty (SemanticResearchVector)
USING DiskANN 
WITH (
    GRAPH_DEGREE = 24,
    SEARCH_LIST_SIZE = 64
);
GO

-- 3. Apply Microsoft Purview Data Classification Tags via Extended Properties
-- These metadata definitions are scanned by the Purview engine to map asset sensitivity levels
EXEC sys.sp_addextendedproperty 
    @name = N'Purview_DataClassification', 
    @value = N'Highly_Confidential_EU_GDPR_PII', 
    @level0type = N'SCHEMA', @level0name = 'Compliance', 
    @level1type = N'TABLE', @level1name = 'CorporateIntellectualProperty', 
    @level2type = N'COLUMN', @level2name = 'SemanticResearchVector';
GO

EXEC sys.sp_addextendedproperty 
    @name = N'Purview_DataLineageSource', 
    @value = N'SQLServer_Native_DiskANN_Vector_Engine', 
    @level0type = N'SCHEMA', @level0name = 'Compliance', 
    @level1type = N'TABLE', @level1name = 'CorporateIntellectualProperty';
GO
