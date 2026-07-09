# deploy_RLS_over_highdim_vector_schema.sql
# purpose: Demonstrates the creation of a high-dimensional vector schema with row-level security (RLS) policies for secure multi-tenant access to sensitive vector data, alongside native vector indexing for high-dimensional semantic search.

SQL
-- LEGALTECH CONTRACT CORPS DATA REPOSITORY
CREATE DATABASE LegalDiscoveryHub;
GO
USE LegalDiscoveryHub;
GO

CREATE SCHEMA Corpus;
CREATE SCHEMA Security;
GO

-- 1. Construct the Primary Document Repository
CREATE TABLE Corpus.Contracts (
    ContractID INT IDENTITY(1,1) NOT NULL,
    ClientID INT NOT NULL,
    Jurisdiction VARCHAR(50) NOT NULL,
    ExecutionDate DATE NOT NULL,
    UnstructuredClauseText VARCHAR(MAX) NOT NULL,
    ClauseVector VECTOR(1536) NOT NULL, -- 1536-Dimensional Legal Semantic Embedding
    CONSTRAINT PK_Contracts PRIMARY KEY CLUSTERED (ContractID)
);
GO

-- 2. Build a high-precision vector index optimized for deep semantic discovery
CREATE VECTOR INDEX idx_Contract_Clause_Vectors
ON Corpus.Contracts (ClauseVector)
USING DiskANN 
WITH (
    GRAPH_DEGREE = 32,          -- High connectivity for mapping dense, complex legal terminology
    SEARCH_LIST_SIZE = 128      -- Maximizes precision to avoid missing critical clause variations
);
GO

-- 3. Construct a Security Mapping Table for User Access
CREATE TABLE Security.UserAccessRights (
    Username SYSNAME NOT NULL,
    AllowedClientID INT NOT NULL,
    CONSTRAINT PK_UserAccessRights PRIMARY KEY CLUSTERED (Username, AllowedClientID)
);
GO
