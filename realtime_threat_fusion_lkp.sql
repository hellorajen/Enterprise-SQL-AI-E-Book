# realtime_threat_fusion_lkp.sql
# purpose: Demonstrates the creation of a real-time threat fusion schema with multi-modal vector storage

SQL
-- MULTI-MODAL SYNCHRONOUS INTEL SEARCH PATTERN
DECLARE @InboundFacialVector VECTOR(512) = (SELECT TOP 1 FacialFeatureVector FROM Intel.SuspectWatchlist ORDER BY SuspectID DESC); -- Simulating Field Video Frame Capture
DECLARE @InboundVoiceVector VECTOR(256) = (SELECT TOP 1 VoicePrintVector FROM Intel.SuspectWatchlist ORDER BY SuspectID DESC);    -- Simulating Field Audio Capture
DECLARE @InboundIncidentVector VECTOR(1536) = (SELECT TOP 1 InformantTextVector FROM Intel.SuspectWatchlist ORDER BY SuspectID DESC); -- Simulating Field Log Context
DECLARE @TargetJurisdiction VARCHAR(100) = 'Federal / Interpol';

-- The unified query execution plan checks status parameters and triple vector spaces simultaneously
SELECT TOP 5 
    SuspectID,
    WatchlistTier,
    ActiveStatus,
    VECTOR_DISTANCE('cosine', FacialFeatureVector, @InboundFacialVector) AS IdentityMatchDistance,
    VECTOR_DISTANCE('cosine', VoicePrintVector, @InboundVoiceVector) AS VoiceMatchDistance,
    VECTOR_DISTANCE('cosine', InformantTextVector, @InboundIncidentVector) AS TextContextDistance
FROM Intel.SuspectWatchlist WITH (FORCESEEK)
WHERE LastSeenJurisdiction = @TargetJurisdiction
  AND ActiveStatus = 'Active' -- Relational constraint applied directly at the data layer
ORDER BY IdentityMatchDistance ASC, VoiceMatchDistance ASC;
GO
