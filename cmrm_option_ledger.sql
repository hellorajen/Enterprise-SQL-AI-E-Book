# cmrm_option_ledger.sql
# purpose: Demonstrates the creation of a capital markets options ledger schema with native vector indexing for high-dimensional semantic search, alongside columnstore indexing for high-velocity streaming aggregation.

SQL
-- ENTERPRISE CAPITAL MARKETS OPTIONS & PORTFOLIO INTEGRATED DATAPLANE
CREATE DATABASE CapitalMarketsCore;
GO
USE CapitalMarketsCore;
GO

CREATE SCHEMA MarketData;
CREATE SCHEMA PortfolioManagement;
GO

-- 1. Construct a high-performance options contract and risk factor table
CREATE TABLE MarketData.OptionsRiskSurfaces (
    ContractID BIGINT IDENTITY(9000001,1) NOT NULL,
    TickerSymbol VARCHAR(10) NOT NULL,
    ExpirationDate DATE NOT NULL,
    StrikePrice MONEY NOT NULL,
    OptionType CHAR(4) NOT NULL, -- CALL / PUT
    ImpliedVolatility DECIMAL(18,4) NOT NULL,
    Delta DECIMAL(18,6) NOT NULL,
    Gamma DECIMAL(18,6) NOT NULL,
    Vega DECIMAL(18,6) NOT NULL,
    Theta DECIMAL(18,6) NOT NULL,
    RiskProfileVector VECTOR(1536) NOT NULL, -- 1536-Dimensional Real-Time Greek/Volatility Surface Embedding
    
    CONSTRAINT PK_OptionsRiskSurfaces PRIMARY KEY CLUSTERED (ContractID),
    CONSTRAINT CHK_OptionType CHECK (OptionType IN ('CALL', 'PUT'))
);
GO

-- 2. Deploy a memory-optimized Columnstore index for high-velocity streaming aggregation
CREATE COLUMNSTORE INDEX idx_OptionsRisk_Columnstore
ON MarketData.OptionsRiskSurfaces (TickerSymbol, OptionType, ImpliedVolatility, Delta, Gamma);
GO

-- 3. Deploy high-precision DiskANN vector indexes over the risk surface architectures
CREATE VECTOR INDEX idx_OptionsRisk_Surface_Vectors
ON MarketData.OptionsRiskSurfaces (RiskProfileVector)
USING DiskANN WITH (GRAPH_DEGREE = 32, SEARCH_LIST_SIZE = 96); -- High connectivity for complex market states
GO
