# isolate_vector_index_builds.sql
# purpose: Demonstrates the isolation of vector index build operations into a dedicated resource pool and workload group, with a routing classifier function to ensure that high-dimensional vector maintenance tasks do not interfere with transactional workloads, while maintaining native vector indexing for semantic search.

SQL
-- LOW-LEVEL RESOURCE GOVERNOR CONFIGURATION
USE master;
GO

-- 1. Create a dedicated Resource Pool for background vector maintenance
CREATE RESOURCE POOL pool_VectorMaintenance
WITH (
    MIN_CPU_PERCENT = 0,
    MAX_CPU_PERCENT = 30,          -- Cap CPU utilization at 30% to prevent transaction throttling
    CAP_CPU_PERCENT = 30,          -- Hard cap on CPU cycles
    MIN_MEMORY_PERCENT = 0,
    MAX_MEMORY_PERCENT = 20        -- Limit memory buffer consumption to 20% of total pool
);
GO

-- 2. Construct the Workload Group for Vector Operations
CREATE WORKLOAD GROUP group_VectorBuilds
USING pool_VectorMaintenance;
GO

-- 3. Build the Routing Classifier Function to map vector operations
CREATE FUNCTION dbo.fn_Classifier_VectorWorkloads()
RETURNS SYSNAME
WITH SCHEMABINDING
AS
BEGIN
    DECLARE @GroupName SYSNAME;
    
    -- Route connections based on Application Name metadata tags
    IF (APP_NAME() = 'Agentic_Vector_Build_Service')
        SET @GroupName = 'group_VectorBuilds';
    ELSE
        SET @GroupName = 'default';
        
    RETURN @GroupName;
END;
GO

-- 4. Register and activate the Classifier with the Resource Governor
ALTER RESOURCE GOVERNOR WITH (CLASSIFIER_FUNCTION = dbo.fn_Classifier_VectorWorkloads);
ALTER RESOURCE GOVERNOR RECONFIGURE;
GO
