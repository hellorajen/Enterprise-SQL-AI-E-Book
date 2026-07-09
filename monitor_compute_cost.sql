# monitor_compute_cost.sql
# purpose: Demonstrates the monitoring of compute cost and resource utilization for high-dimensional vector operations, including CPU time, memory grants, and workload group assignments, to ensure efficient resource allocation and performance optimization in a multi-tenant environment.

SQL
-- DIAGNOSTIC VECTOR RUNTIME INSIGHTS
SELECT 
    r.session_id,
    r.status,
    r.cpu_time AS Total_CPU_Time_MS,
    r.total_elapsed_time AS Total_Duration_MS,
    w.requested_memory_kb,
    w.granted_memory_kb,
    g.name AS Target_Workload_Group
FROM sys.dm_exec_requests r
JOIN sys.dm_resource_governor_workload_groups g ON r.group_id = g.group_id
LEFT JOIN sys.dm_exec_query_memory_grants w ON r.session_id = w.session_id
WHERE g.name = 'group_VectorBuilds';
GO
