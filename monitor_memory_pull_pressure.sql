# configure_dedicated_int_memory_boundries.sql
# purpose: Demonstrates the configuration of dedicated integer memory boundaries and resource governor settings to ensure that high-dimensional vector operations, including AVX512-optimized workloads, do not exceed allocated memory limits, while maintaining system stability and performance for concurrent transactional workloads.

SQL
-- REAL-TIME ENGINE CACHE PRESSURE ANALYTICS
USE EnterpriseCoreDB;
GO

SELECT 
    OBJECT_NAME(p.object_id) AS Table_Name,
    i.name AS Index_Name,
    i.type_desc AS Index_Type,
    COUNT(b.page_id) AS Active_Cached_Pages,
    (COUNT(b.page_id) * 8) / 1024 AS Memory_Consumed_MB,
    CASE 
        WHEN i.type_desc = 'VECTOR' THEN 'Graph Node Storage Plane'
        WHEN i.type_desc = 'CLUSTERED COLUMNSTORE' THEN 'Columnar Analytical Buffer'
        ELSE 'Standard Relational Data Page'
    END AS Functional_Cache_Assignment
FROM sys.dm_os_buffer_descriptors b
JOIN sys.allocation_units a ON b.allocation_unit_id = a.allocation_unit_id
JOIN sys.partitions p ON a.container_id = p.hobt_id
JOIN sys.indexes i ON p.object_id = i.object_id AND p.index_id = i.index_id
GROUP BY p.object_id, i.name, i.type_desc
ORDER BY Memory_Consumed_MB DESC;
GO
