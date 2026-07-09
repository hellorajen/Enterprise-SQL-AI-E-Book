# vendor_capability_schema.sql
# purpose: Demonstrates the creation of a relational vector schema for ERP procurement and supply chain management with native vector indexing for high-dimensional semantic search.

SQL
-- ERP PROCUREMENT SUPPLY CHAIN TOPOLOGY
CREATE DATABASE ERPProcurementCore;
GO
USE ERPProcurementCore;
GO

CREATE SCHEMA SupplyChain;
GO

-- 1. Construct the Central Supplier Capability and Inventory Ledger Table
CREATE TABLE SupplyChain.VendorCapabilities (
    VendorPartID INT IDENTITY(800001,1) NOT NULL,
    VendorCode VARCHAR(50) NOT NULL,
    TargetSKUCode VARCHAR(100) NOT NULL,
    CurrentOnHandInventory INT NOT NULL,
    ContractedLeadTimeDays INT NOT NULL,
    IsSupplierSuspended BIT NOT NULL DEFAULT 0,
    CapabilityTextSummary VARCHAR(MAX) NOT NULL,
    MaterialSpecificationVector VECTOR(1536) NOT NULL, -- 1536-Dimensional Material Composition Embedding
    
    CONSTRAINT PK_VendorCapabilities PRIMARY KEY CLUSTERED (VendorPartID),
    CONSTRAINT CHK_PositiveInventory CHECK (CurrentOnHandInventory >= 0)
);
GO

-- 2. Deploy an enterprise DiskANN index over the material specification vector space
CREATE VECTOR INDEX idx_MaterialSpec_Vectors
ON SupplyChain.VendorCapabilities (MaterialSpecificationVector)
USING DiskANN 
WITH (
    GRAPH_DEGREE = 24,          -- Balanced graph connectivity for raw technical materials
    SEARCH_LIST_SIZE = 64       -- Optimized to maintain low latencies during real-time filtering passes
);
GO
