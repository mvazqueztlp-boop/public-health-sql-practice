-- Flagship Case Study: Synthetic Service Visits & Follow-Up / Authorization Audit
-- Safe 100% synthetic practice data (no PHI or real agency records)

IF OBJECT_ID('dbo.ServiceVisits', 'U') IS NOT NULL DROP TABLE dbo.ServiceVisits;
IF OBJECT_ID('dbo.CareReferrals', 'U') IS NOT NULL DROP TABLE dbo.CareReferrals;

CREATE TABLE dbo.ServiceVisits (
    VisitID INT PRIMARY KEY,
    ClientToken VARCHAR(20),
    Borough VARCHAR(30),
    ProgramTrack VARCHAR(40),
    VisitDate DATE,
    Status VARCHAR(20) -- 'Completed', 'No-Show', 'Cancelled'
);

CREATE TABLE dbo.CareReferrals (
    ReferralID INT PRIMARY KEY,
    VisitID INT,
    ReferralType VARCHAR(40),
    DaysToFollowUp INT -- NULL if not yet scheduled/completed
);

INSERT INTO dbo.ServiceVisits (VisitID, ClientToken, Borough, ProgramTrack, VisitDate, Status)
VALUES
    (101, 'CL-001', 'Manhattan', 'Care Coordination', '2026-11-02', 'Completed'),
    (102, 'CL-002', 'Bronx',     'Recovery Support',  '2026-11-03', 'Completed'),
    (103, 'CL-003', 'Brooklyn',  'Care Coordination', '2026-11-04', 'No-Show'),
    (104, 'CL-004', 'Manhattan', 'Recovery Support',  '2026-11-05', 'Completed'),
    (105, 'CL-005', 'Queens',    'Care Coordination', '2026-11-06', 'Completed'),
    (106, 'CL-006', 'Bronx',     'Recovery Support',  '2026-11-07', 'No-Show'),
    (107, 'CL-007', 'Brooklyn',  'Recovery Support',  '2026-11-08', 'Completed'),
    (108, 'CL-008', 'Manhattan', 'Care Coordination', '2026-11-09', 'Cancelled');

INSERT INTO dbo.CareReferrals (ReferralID, VisitID, ReferralType, DaysToFollowUp)
VALUES
    (501, 101, 'Primary Care',       5),
    (502, 102, 'Peer / Recovery',    3),
    (503, 104, 'Behavioral Health', 14),
    (504, 105, 'Social Support',     7),
    (505, 107, 'Primary Care',      21);

-- 1. Data quality check: Completed visits missing a linked follow-up referral
SELECT 
    v.VisitID,
    v.ClientToken,
    v.Borough,
    v.ProgramTrack,
    v.VisitDate,
    r.ReferralID
FROM dbo.ServiceVisits v
LEFT JOIN dbo.CareReferrals r
    ON v.VisitID = r.VisitID
WHERE v.Status = 'Completed'
  AND r.ReferralID IS NULL;

-- 2. Program performance summary by Borough & Track (CTE + conditional aggregation)
WITH VisitSummary AS (
    SELECT 
        v.Borough,
        v.ProgramTrack,
        COUNT(*) AS TotalScheduledVisits,
        SUM(CASE WHEN v.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedCount,
        SUM(CASE WHEN v.Status = 'No-Show' THEN 1 ELSE 0 END) AS NoShowCount,
        COUNT(r.ReferralID) AS LinkedReferrals,
        AVG(CAST(r.DaysToFollowUp AS FLOAT)) AS AvgDaysToFollowUp
    FROM dbo.ServiceVisits v
    LEFT JOIN dbo.CareReferrals r
        ON v.VisitID = r.VisitID
    GROUP BY v.Borough, v.ProgramTrack
)
SELECT 
    Borough,
    ProgramTrack,
    TotalScheduledVisits,
    CompletedCount,
    NoShowCount,
    CAST(100.0 * CompletedCount / NULLIF(TotalScheduledVisits, 0) AS DECIMAL(5,1)) AS CompletionPct,
    CAST(100.0 * NoShowCount / NULLIF(TotalScheduledVisits, 0) AS DECIMAL(5,1)) AS NoShowPct,
    LinkedReferrals,
    CAST(AvgDaysToFollowUp AS DECIMAL(5,1)) AS AvgDaysToFollowUp
FROM VisitSummary
ORDER BY NoShowPct DESC, TotalScheduledVisits DESC;
-- 3. Window function trend & sequence check within each Borough (100% Synthetic Data)
WITH DailyBoroughVisits AS (
    SELECT 
        v.Borough,
        v.VisitDate,
        COUNT(*) AS ScheduledVisits,
        SUM(CASE WHEN v.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedVisits,
        AVG(CAST(r.DaysToFollowUp AS FLOAT)) AS AvgDaysToFollowUp
    FROM dbo.ServiceVisits v
    LEFT JOIN dbo.CareReferrals r
        ON v.VisitID = r.VisitID
    GROUP BY v.Borough, v.VisitDate
)
SELECT 
    Borough,
    VisitDate,
    ROW_NUMBER() OVER (PARTITION BY Borough ORDER BY VisitDate ASC) AS BoroughVisitSeq,
    ScheduledVisits,
    CompletedVisits,
    LAG(CompletedVisits) OVER (PARTITION BY Borough ORDER BY VisitDate ASC) AS PrevCompletedVisits,
    CompletedVisits - LAG(CompletedVisits) OVER (PARTITION BY Borough ORDER BY VisitDate ASC) AS CompletedDeltaVsPrev,
    CAST(AvgDaysToFollowUp AS DECIMAL(5,1)) AS AvgDaysToFollowUp
FROM DailyBoroughVisits
ORDER BY Borough, VisitDate;