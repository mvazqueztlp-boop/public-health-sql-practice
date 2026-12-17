-- Second Portfolio Script: Care Episodes & Follow-Up Audit (100% Synthetic Data)
USE PublicHealthPractice;
GO

IF OBJECT_ID('dbo.CareEpisodes', 'U') IS NOT NULL DROP TABLE dbo.CareEpisodes;
IF OBJECT_ID('dbo.FollowUpActions', 'U') IS NOT NULL DROP TABLE dbo.FollowUpActions;

CREATE TABLE dbo.CareEpisodes (
    EpisodeID INT PRIMARY KEY,
    ClientCode VARCHAR(20),
    Borough VARCHAR(30),
    ProgramArea VARCHAR(40),
    IntakeDate DATE,
    EpisodeStatus VARCHAR(20) -- 'Active', 'Completed', 'Discharged'
);

CREATE TABLE dbo.FollowUpActions (
    ActionID INT PRIMARY KEY,
    EpisodeID INT,
    ActionType VARCHAR(40),
    DaysFromIntake INT -- NULL if follow-up has not occurred yet
);

INSERT INTO dbo.CareEpisodes (EpisodeID, ClientCode, Borough, ProgramArea, IntakeDate, EpisodeStatus)
VALUES
    (201, 'SYN-01', 'Manhattan', 'Care Coordination', '2026-11-01', 'Completed'),
    (202, 'SYN-02', 'Bronx',     'Recovery Support',  '2026-11-02', 'Active'),
    (203, 'SYN-03', 'Brooklyn',  'Care Coordination', '2026-11-03', 'Discharged'),
    (204, 'SYN-04', 'Manhattan', 'Recovery Support',  '2026-11-04', 'Completed'),
    (205, 'SYN-05', 'Queens',    'Care Coordination', '2026-11-05', 'Active'),
    (206, 'SYN-06', 'Bronx',     'Recovery Support',  '2026-11-06', 'Discharged');

INSERT INTO dbo.FollowUpActions (ActionID, EpisodeID, ActionType, DaysFromIntake)
VALUES
    (901, 201, 'Care Plan Check-In', 4),
    (902, 202, 'Peer Outreach Call',  2),
    (903, 204, 'Warm Handoff',        9),
    (904, 205, 'Resource Linkage',    6);

-- 1. Data quality & gap check: Episodes with NO linked follow-up action
SELECT 
    e.EpisodeID,
    e.ClientCode,
    e.Borough,
    e.ProgramArea,
    e.EpisodeStatus
FROM dbo.CareEpisodes e
LEFT JOIN dbo.FollowUpActions f
    ON e.EpisodeID = f.EpisodeID
WHERE f.ActionID IS NULL;

-- 2. Follow-up coverage & speed by Borough and ProgramArea
WITH EpisodeMetrics AS (
    SELECT 
        e.Borough,
        e.ProgramArea,
        COUNT(*) AS TotalEpisodes,
        COUNT(f.ActionID) AS EpisodesWithFollowUp,
        AVG(CAST(f.DaysFromIntake AS FLOAT)) AS AvgDaysToFollowUp
    FROM dbo.CareEpisodes e
    LEFT JOIN dbo.FollowUpActions f
        ON e.EpisodeID = f.EpisodeID
    GROUP BY e.Borough, e.ProgramArea
)
SELECT 
    Borough,
    ProgramArea,
    TotalEpisodes,
    EpisodesWithFollowUp,
    CAST(100.0 * EpisodesWithFollowUp / NULLIF(TotalEpisodes, 0) AS DECIMAL(5,1)) AS FollowUpRatePct,
    CAST(AvgDaysToFollowUp AS DECIMAL(5,1)) AS AvgDaysToFollowUp
FROM EpisodeMetrics
ORDER BY FollowUpRatePct ASC, TotalEpisodes DESC;