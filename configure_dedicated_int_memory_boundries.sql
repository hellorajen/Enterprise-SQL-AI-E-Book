# configure_dedicated_int_memory_boundries.sql
# purpose: Demonstrates the configuration of dedicated integer memory boundaries and resource governor settings to ensure that high-dimensional vector operations, including AVX512-optimized workloads, do not exceed allocated memory limits, while maintaining system stability and performance for concurrent transactional workloads.

SQL
-- ENTERPRISE ENGINE MEMORY GOVERNANCE CONFIGURATION
USE master;
GO

-- 1. Configure global instance-level memory baselines
EXEC sp_configure 'show advanced options', 1;
RECONFIGURE;
GO

-- Establish explicit bounds to prevent host system memory exhaustion
EXEC sp_configure 'max server memory (MB)', 122880; -- 120 GB Dedicated Baseline Allocation
RECONFIGURE;
GO

-- 2. Tune global query allocation bounds to limit individual query scan limits
-- This prevents single columnstore queries from capturing the entire memory grant pool
EXEC sp_configure 'query wait (s)', 15;
EXEC sp_configure 'min memory per query (KB)', 2048;
RECONFIGURE;
GO

-- 3. Modify Resource Governor parameters to allocate dedicated memory zones for vector operations
ALTER RESOURCE POOL pool_AVX512_FencedZone
WITH (
    MIN_MEMORY_PERCENT = 25,       -- Guarantee 25% of instance memory is reserved for vector graphs
    MAX_MEMORY_PERCENT = 40,       -- Cap vector memory at 40% to protect the core buffer pool
    REQUEST_MAX_MEMORY_GRANT_PERCENT = 30 -- Limit individual vector updates to 30% of this pool
);
GO

ALTER RESOURCE GOVERNOR RECONFIGURE;
GO
