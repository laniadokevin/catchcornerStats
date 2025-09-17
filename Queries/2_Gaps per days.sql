WITH OrderedIntervals AS (
    SELECT 
        FacilityId,
        RinkId,
        [Happening Date],
        CAST([Happening Date] AS DATE) AS DateOnly,
        StartTime,
        CASE 
            WHEN EndTime = '00:00:00' THEN '23:59:59'
            ELSE EndTime
        END AS EndTime
    FROM 
        [powerBI].[VW_Listings]
    WHERE 
        [Happening Date] >= '2024-11-01' --AND [Happening Date] < '2025-01-03'
        --AND FacilityId =147
        --AND rinkId =34
        AND status != 'Archieved'
        AND status != 'Timeblock'
			GROUP BY FacilityId,
        RinkId,
        [Happening Date],
        CAST([Happening Date] AS DATE) ,
        StartTime,
        CASE 
            WHEN EndTime = '00:00:00' THEN '23:59:59'
            ELSE EndTime
        END 
),
LaggedIntervals AS (
    SELECT 
        FacilityId,
        RinkId,
        DateOnly,
        StartTime,
        EndTime,
        LAG(EndTime) OVER (PARTITION BY  FacilityId, RinkId, DateOnly ORDER BY  FacilityId, RinkId, DateOnly, StartTime) AS PreviousEndTime
    FROM 
        OrderedIntervals
),
GroupedIntervals AS (
    SELECT 
        FacilityId,
        RinkId,
        DateOnly,
        StartTime,
        EndTime,
        CASE 
            WHEN PreviousEndTime IS NOT NULL AND StartTime > PreviousEndTime THEN 1
            ELSE 0
        END AS IsGap,
        SUM(CASE WHEN StartTime <= ISNULL(PreviousEndTime, StartTime) THEN 0 ELSE 1 END) 
        OVER (PARTITION BY FacilityId, RinkId, DateOnly ORDER BY  FacilityId, RinkId, DateOnly, StartTime) AS GroupNum
    FROM 
        LaggedIntervals
),
FinalIntervals AS (
    SELECT 
        FacilityId,
        RinkId,
        DateOnly,
        GroupNum,
        MIN(StartTime) AS CoveredStartTime,
        MAX(EndTime) AS CoveredEndTime,
        MAX(IsGap) AS HasGap
    FROM 
        GroupedIntervals
    GROUP BY 
        FacilityId, 
        RinkId, 
        DateOnly,
        GroupNum
),
ConcatenatedIntervals AS (
    SELECT 
        FacilityId,
        RinkId,
        DateOnly,
        STRING_AGG(CONCAT(CAST(CoveredStartTime AS VARCHAR(MAX)), ' - ', CAST(CoveredEndTime AS VARCHAR(MAX))), ', ') 
            WITHIN GROUP (ORDER BY CoveredStartTime) AS TimeRanges,
        CASE 
            WHEN SUM(HasGap) > 0 THEN 'TRUE'
            ELSE 'FALSE'
        END AS Gap
    FROM 
        FinalIntervals
    GROUP BY 
        FacilityId, 
        RinkId, 
        DateOnly
)
SELECT 
    FacilityId,
    RinkId,
    STRING_AGG(CONCAT(CAST(DateOnly AS VARCHAR(MAX)), ': ', TimeRanges), '; ') 
        WITHIN GROUP (ORDER BY DateOnly) AS DateAndTimeRanges
FROM 
    ConcatenatedIntervals
WHERE 
    Gap = 'TRUE'
GROUP BY 
    FacilityId, 
    RinkId
ORDER BY 
    FacilityId, 
    RinkId;
