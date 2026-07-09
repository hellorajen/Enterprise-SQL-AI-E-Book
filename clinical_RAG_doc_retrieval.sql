# clinical_RAG_doc_retrieval.sql
# purpose: Demonstrates the creation of a production-grade regulatory compliance search with integrated auditing for clinical pharmaceutical research.

SQL
-- PRODUCTION-GRADE REGULATORY COMPLIANCE SEARCH WITH INTEGRATED AUDITING
CREATE PROCEDURE Compliance.usp_GetAuditedRAGContext
    @InboundQueryVector VECTOR(1536),
    @TargetCompound VARCHAR(50),
    @MinTrialPhase VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Maintain an inline transactional block to capture search results and document lineage
    DECLARE @SearchResults TABLE (
        DocID INT,
        Phase VARCHAR(20),
        Distance FLOAT
    );

    -- 1. Execute the vector proximity lookup constrained by live relational trial status
    INSERT INTO @SearchResults (DocID, Phase, Distance)
    SELECT TOP 3
        DocumentID,
        ClinicalTrialPhase,
        VECTOR_DISTANCE('cosine', ScientificContextVector, @InboundQueryVector) AS Distance
    FROM Research.ClinicalTrialDocuments WITH (FORCESEEK)
    WHERE CompoundRegistryID = @TargetCompound
      AND ClinicalTrialPhase >= @MinTrialPhase -- Ensure compliance boundaries are respected at the data layer
    ORDER BY Distance ASC;

    -- 2. Write directly to the immutable compliance audit log table
    INSERT INTO Compliance.VectorSearchAuditTrail (TargetCompound, MatchedDocumentID, ComputedDistance)
    SELECT @TargetCompound, DocID, Distance FROM @SearchResults;

    -- 3. Return the clean text payload to the RAG pipeline for LLM prompt generation
    SELECT 
        d.DocumentID,
        d.CompoundRegistryID,
        d.ClinicalTrialPhase,
        d.RawStudyNarrative,
        s.Distance AS ProximityScore
    FROM @SearchResults s
    JOIN Research.ClinicalTrialDocuments d ON s.DocID = d.DocumentID;
END;
GO
