# clustered_col_storetbl_with_vector_dim.sql
# purpose: Demonstrates the creation of a clustered columnstore table with high-dimensional vector storage and native vector indexing for high-dimensional semantic search, alongside columnstore indexing for high-velocity streaming aggregation.

SQL
-- REAL-TIME E-COMMERCE RECOMMENDATION ENGINE TOPOLOGY
CREATE DATABASE ECommerceDataHub;
GO
USE ECommerceDataHub;
GO

-- 1. Create a high-performance product inventory table
CREATE TABLE dbo.ProductCatalog (
    ProductID INT IDENTITY(1,1) NOT NULL,
    SKU VARCHAR(50) NOT NULL,
    ProductName VARCHAR(250) NOT NULL,
    Category VARCHAR(100) NOT NULL,
    Price MONEY NOT NULL,
    UnitsInStock INT NOT NULL,
    IsActive BIT NOT NULL,
    ProductStyleVector VECTOR(1536) NOT NULL, -- 1536-Dimensional Aesthetic/Feature Embedding
    CONSTRAINT PK_ProductCatalog PRIMARY KEY NONCLUSTERED (ProductID)
);
GO

-- 2. Deploy a Clustered Columnstore Index to optimize real-time inventory aggregation
CREATE CLUSTERED COLUMNSTORE INDEX CCI_ProductCatalog 
ON dbo.ProductCatalog;
GO

-- 3. Build an AVX-512 accelerated vector index over the product dimensions
CREATE VECTOR INDEX idx_ProductStyle_Vectors
ON dbo.ProductCatalog (ProductStyleVector)
USING DiskANN 
WITH (
    GRAPH_DEGREE = 16,          -- Lean graph degree optimized for highly dynamic product inventories
    SEARCH_LIST_SIZE = 48       -- Tuned to deliver ultra-low latencies for live user sessions
);
GO
