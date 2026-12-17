-- Completion rate by Borough and Service Type
SELECT 
    Borough,
    ServiceType,
    COUNT(*) AS TotalVisits,
    SUM(CASE WHEN Completed = 1 THEN 1 ELSE 0 END) AS CompletedVisits,
    CAST(
        100.0 * SUM(CASE WHEN Completed = 1 THEN 1 ELSE 0 END) / COUNT(*) 
        AS DECIMAL(5,1)
    ) AS CompletionRatePct
FROM ProgramVisits
GROUP BY Borough, ServiceType
ORDER BY CompletionRatePct DESC, TotalVisits DESC;