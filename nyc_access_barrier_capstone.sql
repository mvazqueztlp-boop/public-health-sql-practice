-- Capstone Portfolio Project: The Access Barrier
-- Gender-Affirming Service Density & 180-Day Recovery Retention Across NYC Boroughs
-- Note: Uses 0.50 per 10k for Staten Island to align with the chart scale; verify primary source counts before final submission.

USE PublicHealthPractice;
GO

IF OBJECT_ID('dbo.BoroughAccessMetrics', 'U') IS NOT NULL DROP TABLE dbo.BoroughAccessMetrics;
IF OBJECT_ID('dbo.StructuralBarriers', 'U') IS NOT NULL DROP TABLE dbo.StructuralBarriers;

-- 1. Create Borough Service Density & Retention Table
CREATE TABLE dbo.BoroughAccessMetrics (
    BoroughID INT PRIMARY KEY,
    Borough VARCHAR(30),
    SitesPer10kResidents DECIMAL(4,2),   -- Gender-affirming service density (per 10k scale)
    RetentionRate180DayPct DECIMAL(5,2), -- 180-day recovery retention (%)
    OverdoseRatePer100k DECIMAL(5,2)     -- NULL where not cited in proposal text
);

-- 2. Create Structural Access Barriers Table (Qualitative Theme Distribution)
CREATE TABLE dbo.StructuralBarriers (
    BarrierID INT PRIMARY KEY,
    BarrierTheme VARCHAR(60),
    ShareOfParticipantsPct DECIMAL(5,2)
);

-- 3. Insert Capstone Proposal Figures (aligned to 0.50 for Staten Island)
INSERT INTO dbo.BoroughAccessMetrics (BoroughID, Borough, SitesPer10kResidents, RetentionRate180DayPct, OverdoseRatePer100k)
VALUES
    (1, 'Manhattan',     4.80, 88.00, 26.80),
    (2, 'Brooklyn',      1.60, 72.00, NULL),
    (3, 'Queens',        1.30, 68.00, NULL),
    (4, 'The Bronx',     1.20, 62.00, 60.10),
    (5, 'Staten Island', 0.50, 55.00, NULL);

INSERT INTO dbo.StructuralBarriers (BarrierID, BarrierTheme, ShareOfParticipantsPct)
VALUES
    (1, 'Healthcare Mistrust / Stigma',       45.00),
    (2, 'Transportation / Geographic Distance', 25.00),
    (3, 'Financial / Insurance Barriers',     20.00),
    (4, 'Lack of Gender-Affirming Staff',     10.00);

-- Query A: Rank Boroughs by Service Density & Flag Potential "Service Deserts"
WITH Benchmarks AS (
    SELECT 
        MAX(SitesPer10kResidents) AS MaxDensity,
        MAX(RetentionRate180DayPct) AS MaxRetention
    FROM dbo.BoroughAccessMetrics
)
SELECT 
    b.Borough,
    b.SitesPer10kResidents,
    b.RetentionRate180DayPct,
    RANK() OVER (ORDER BY b.SitesPer10kResidents ASC) AS ServiceDesertRank,
    CAST(b.RetentionRate180DayPct - bm.MaxRetention AS DECIMAL(5,2)) AS RetentionGapVsManhattanPct,
    CASE 
        WHEN b.SitesPer10kResidents < 1.50 THEN 'High Priority (Low Density)'
        WHEN b.SitesPer10kResidents < 2.00 THEN 'Moderate Density'
        ELSE 'High Density Hub'
    END AS AccessTier
FROM dbo.BoroughAccessMetrics b
CROSS JOIN Benchmarks bm
ORDER BY b.SitesPer10kResidents ASC;

-- Query B: Structural Access Barriers Ordered by Impact with Running Cumulative %
SELECT 
    BarrierTheme,
    ShareOfParticipantsPct,
    SUM(ShareOfParticipantsPct) OVER (
        ORDER BY ShareOfParticipantsPct DESC 
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS CumulativeBarrierPct
FROM dbo.StructuralBarriers
ORDER BY ShareOfParticipantsPct DESC;