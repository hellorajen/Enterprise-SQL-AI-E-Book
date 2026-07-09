# cjis_compliant_tables_with_imm_vector.sql
# purpose: Demonstrates the creation of a CJIS-compliant schema with in-memory vector storage

SQL
-- NATIONAL SECURITY MULTI-MODAL THREAT FUSION TOPOLOGY
CREATE DATABASE NationalSecurityCore;
GO
USE NationalSecurityCore;
GO

CREATE SCHEMA Intel;
CREATE SCHEMA Security;
GO

-- 1. Construct the Central Watchlist Ledger Table with Multi-Modal Vectors
CREATE TABLE Intel.SuspectWatchlist (
    SuspectID BIGINT IDENTITY(5000001,1) NOT NULL,
    NationalIDCode VARCHAR(50) NOT NULL,
    WatchlistTier VARCHAR(20) NOT NULL,
    ActiveStatus VARCHAR(20) NOT NULL,
    LastSeenJurisdiction VARCHAR(100) NOT NULL,
    InformantTextSummary VARCHAR(MAX) NOT NULL,
    InformantTextVector VECTOR(1536) NOT NULL,  -- 1536-Dimensional Context Embedding (RAG)
    FacialFeatureVector VECTOR(512) NOT NULL,    -- 512-Dimensional Visual Identity Embedding
    VoicePrintVector VECTOR(256) NOT NULL,       -- 256-Dimensional Acoustic Biometric Embedding
    
    CONSTRAINT PK_SuspectWatchlist PRIMARY KEY CLUSTERED (SuspectID),
    CONSTRAINT CHK_ActiveStatus CHECK (ActiveStatus IN ('Active', 'Monitored', 'Inactive'))
);
GO

-- 2. Build specialized vector indexes optimized for distinct biometric and text spaces
CREATE VECTOR INDEX idx_Watchlist_Text_Vectors
ON Intel.SuspectWatchlist (InformantTextVector)
USING DiskANN WITH (GRAPH_DEGREE = 24, SEARCH_LIST_SIZE = 64);

CREATE VECTOR INDEX idx_Watchlist_Facial_Vectors
ON Intel.SuspectWatchlist (FacialFeatureVector)
USING DiskANN WITH (GRAPH_DEGREE = 32, SEARCH_LIST_SIZE = 96); -- High connectivity for visual structures

CREATE VECTOR INDEX idx_Watchlist_Voice_Vectors
ON Intel.SuspectWatchlist (VoicePrintVector)
USING DiskANN WITH (GRAPH_DEGREE = 16, SEARCH_LIST_SIZE = 48); -- Leaner connectivity for acoustics
GO
