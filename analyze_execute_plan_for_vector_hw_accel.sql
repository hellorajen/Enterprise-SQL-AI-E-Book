#analyze_execute_plan_for_vector_hw_accel.sql
# purpose: Demonstrates the analysis of execution plans for high-dimensional vector operations, including hardware acceleration capabilities, SIMD instruction utilization, and performance metrics to ensure optimal query execution in real-time analytics and machine learning workloads.


SQL
-- EXECUTE HIGH-VELOCITY MATRIX SEARCH WITH INLINE PLAN VALIDATION
USE EnterpriseCoreDB;
GO

-- Enable execution statistics to capture hardware and processing metrics
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO

DECLARE @TargetVector VECTOR(1536) = (SELECT TOP 1 CustomerVector FROM Operations.VectorProfiles);

-- Execute the similarity lookup while forcing an index seek to evaluate plan execution
SELECT TOP 5 
    ProfileID,
    VECTOR_DISTANCE('cosine', CustomerVector, @TargetVector) AS VectorDistance
FROM Operations.VectorProfiles WITH (FORCESEEK)
ORDER BY VectorDistance ASC;
GO

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO
