# protect_PHI_with_dynamic_masking.sql
# purpose: Demonstrates the creation of a healthcare informatics schema with dynamic data masking (DDM) to protect patient health information (PHI), alongside native vector indexing for high-dimensional semantic search.

SQL
-- CLINICAL TRIAL MATCHING STORAGE TOPOLOGY
CREATE DATABASE HealthcareInformatics;
GO
USE HealthcareInformatics;
GO

-- Create schemas to separate clinical data from administrative fields
CREATE SCHEMA Clinical;
GO

-- 1. Construct Patient Registry with integrated Dynamic Data Masking (DDM)
CREATE TABLE Clinical.PatientProfiles (
    PatientID INT IDENTITY(100001,1) NOT NULL,
    -- Masking personal identifiers to protect patient privacy
    PatientName VARCHAR(100) MASKED WITH (FUNCTION = 'partial(1, "XXXXXX", 0)') NOT NULL,
    DateOfBirth DATE MASKED WITH (FUNCTION = 'default()') NOT NULL,
    MedicalRecordNumber VARCHAR(50) MASKED WITH (FUNCTION = 'default()') NOT NULL,
    UnstructuredOncologyNotes VARCHAR(MAX) NOT NULL,
    ClinicalPhenotypeVector VECTOR(1536) NOT NULL, -- Bio-Informatics Embedding
    CONSTRAINT PK_PatientProfiles PRIMARY KEY CLUSTERED (PatientID)
);
GO

-- 2. Deploy a high-precision DiskANN Vector Index
CREATE VECTOR INDEX idx_Clinical_Phenotype_Vectors
ON Clinical.PatientProfiles (ClinicalPhenotypeVector)
USING DiskANN 
WITH (
    GRAPH_DEGREE = 32,          -- Higher degree for deeper accuracy in complex clinical profiles
    SEARCH_LIST_SIZE = 128      -- Larger search list size to maximize precision
);
GO
