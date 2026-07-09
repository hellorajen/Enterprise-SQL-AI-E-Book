# deidentified_patient_match.sql
# purpose: Demonstrates the creation of a de-identified patient matching schema with native vector indexing for high-dimensional semantic search, alongside dynamic data masking (DDM) to protect patient health information (PHI).

SQL
-- PRODUCTION-GRADE CLINICAL TRIAL PROXIMITY SEARCH
DECLARE @TrialCriteriaVector VECTOR(1536) = (SELECT TOP 1 ClinicalPhenotypeVector FROM Clinical.PatientProfiles WHERE PatientID = 100001);

-- Execute match query as a restricted researcher account
EXECUTE AS USER = 'ClinicalResearcherAppInstance';

SELECT TOP 10 
    PatientID,
    PatientName,                  -- Will return masked values (e.g., JXXXXXX)
    DateOfBirth,                  -- Will return default masked date (e.g., 1900-01-01)
    VECTOR_DISTANCE('cosine', ClinicalPhenotypeVector, @TrialCriteriaVector) AS PhenotypicDistance
FROM Clinical.PatientProfiles WITH (FORCESEEK)
WHERE VECTOR_DISTANCE('cosine', ClinicalPhenotypeVector, @TrialCriteriaVector) < 0.22 -- High precision match threshold
ORDER BY PhenotypicDistance ASC;

REVERT;
GO
