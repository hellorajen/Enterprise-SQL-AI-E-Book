# verify_hardware_SIMD_capabilities.sql
# purpose: Demonstrates the verification of hardware SIMD capabilities, including AVX, AVX2, and AVX-512 support, to ensure that the underlying compute engine can efficiently handle high-dimensional vector operations for real-time analytics and machine learning workloads.

SQL
-- LOW-LEVEL CPU FEATURE FLAG INSPECTION
USE master;
GO

-- 1. Check for AVX, AVX2, and AVX-512 support via core engine system views
SELECT 
    cpu_count AS Total_Logical_Cores,
    hyperthread_ratio AS Hyperthread_Ratio,
    -- Verify if the underlying hardware supports advanced SIMD instruction flags
    CASE WHEN native_vector_support = 1 THEN 'FULLY COMPLIANT' ELSE 'SCALAR ONLY' END AS Native_Engine_Vector_Status,
    CASE WHEN avx_support = 1 THEN 'Supported' ELSE 'N/A' END AS AVX_Standard,
    CASE WHEN avx2_support = 1 THEN 'Supported' ELSE 'N/A' END AS AVX2_Extended,
    CASE WHEN avx512_support = 1 THEN 'OPTIMAL (AVX-512 Active)' ELSE 'Sub-Optimal' END AS AVX512_Status
FROM sys.dm_os_sys_info;
GO
