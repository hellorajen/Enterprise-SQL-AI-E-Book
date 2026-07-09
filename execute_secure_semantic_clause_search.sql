# execute_secure_semantic_clause_search.sql
# purpose: Demonstrates the execution of a secure semantic clause search query over a high-dimensional vector index, with row-level security (RLS) policies for multi-tenant access control and native vector distance calculations for semantic similarity.

SQL
-- SECURE, ACCESS-CONTROLLED SEMANTIC CLAUSE DISCOVERY
DECLARE @QueryClauseVector VECTOR(1536) = (SELECT TOP 1 ClauseVector FROM Corpus.Contracts ORDER BY ContractID ASC); -- Simulating an Inbound Search Vector

-- Test query execution as a restricted litigation analyst account
EXECUTE AS USER = 'LitigationAnalystRole';

SELECT TOP 5 
    ContractID,
    ClientID,
    Jurisdiction,
    ExecutionDate,
    VECTOR_DISTANCE('cosine', ClauseVector, @QueryClauseVector) AS SemanticDistance
FROM Corpus.Contracts WITH (FORCESEEK)
WHERE Jurisdiction = 'Delaware' -- Structural Metadata Filter
ORDER BY SemanticDistance ASC;

REVERT;
GO
