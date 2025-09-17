DECLARE @StartDate DATE = '2010-01-01'; 

WITH WeeklyStats AS (
    SELECT 
        [Facility],
        COUNT(*) AS [TotalBookings],
        COUNT(DISTINCT [Purchased By]) AS [TotalClients],
        CASE 
            WHEN DATEDIFF(WEEK, MIN([Happening Date]), MAX([Happening Date])) = 0 THEN NULL
            ELSE CAST(ROUND(COUNT(*) * 1.0 / NULLIF(DATEDIFF(WEEK, MIN([Happening Date]), MAX([Happening Date])), 0), 2) AS DECIMAL(10, 2))
        END AS [AverageBookingsPerWeek],
        CASE 
            WHEN DATEDIFF(WEEK, MIN([Happening Date]), MAX([Happening Date])) = 0 THEN NULL
            ELSE CAST(ROUND(COUNT(DISTINCT [Purchased By]) * 1.0 / NULLIF(DATEDIFF(WEEK, MIN([Happening Date]), MAX([Happening Date])), 0), 2) AS DECIMAL(10, 2))
        END AS [AverageUniqueClientsPerWeek],
        CAST(
            ROUND(
                SUM(
                    CASE 
                        WHEN DATEDIFF(SECOND, 
                                      CAST([Happening Date] AS DATETIME) + CAST([StartTime] AS DATETIME), 
                                      CAST([Happening Date] AS DATETIME) + CAST([EndTime] AS DATETIME)) >= 0 
                        THEN DATEDIFF(SECOND, 
                                      CAST([Happening Date] AS DATETIME) + CAST([StartTime] AS DATETIME), 
                                      CAST([Happening Date] AS DATETIME) + CAST([EndTime] AS DATETIME)) / 3600.0
                        ELSE DATEDIFF(SECOND, 
                                      CAST([Happening Date] AS DATETIME) + CAST([StartTime] AS DATETIME), 
                                      DATEADD(DAY, 1, CAST([Happening Date] AS DATETIME) + CAST([EndTime] AS DATETIME))) / 3600.0
                    END
                ) * 2, 
                0 
            ) / 2 AS NUMERIC(10, 1)
        ) AS TotalHsBooked
    FROM [powerBI].[VW_Bookings]
    WHERE  [Happening Date] >= @StartDate 
    GROUP BY [Facility]
),
Last8Weeks AS (
    SELECT 
        [Facility],
        COUNT(*) AS [BookingsInLast8Weeks],
        COUNT(DISTINCT [Purchased By]) AS [UniqueClientsInLast8Weeks],
        CAST(ROUND(COUNT(*) * 1.0 / 8, 2) AS DECIMAL(10, 2)) AS [AverageBookingsPerWeekInLast8Weeks],
        CAST(ROUND(COUNT(DISTINCT [Purchased By]) * 1.0 / 8, 2) AS DECIMAL(10, 2)) AS [AverageUniqueClientsPerWeekInLast8Weeks],
        CAST(
            ROUND(
                SUM(
                    CASE 
                        WHEN DATEDIFF(SECOND, 
                                      CAST([Happening Date] AS DATETIME) + CAST([StartTime] AS DATETIME), 
                                      CAST([Happening Date] AS DATETIME) + CAST([EndTime] AS DATETIME)) >= 0 
                        THEN DATEDIFF(SECOND, 
                                      CAST([Happening Date] AS DATETIME) + CAST([StartTime] AS DATETIME), 
                                      CAST([Happening Date] AS DATETIME) + CAST([EndTime] AS DATETIME)) / 3600.0
                        ELSE DATEDIFF(SECOND, 
                                      CAST([Happening Date] AS DATETIME) + CAST([StartTime] AS DATETIME), 
                                      DATEADD(DAY, 1, CAST([Happening Date] AS DATETIME) + CAST([EndTime] AS DATETIME))) / 3600.0
                    END
                ) * 1.0 / 8, 
                2
            ) AS NUMERIC(10, 2)
        ) AS [AverageHoursPerWeekInLast8Weeks]
    FROM [powerBI].[VW_Bookings]
    WHERE [Facility] IS NOT NULL 
      AND [Happening Date] >= DATEADD(WEEK, -8, GETDATE())
    GROUP BY [Facility]
),
NewUsers AS (
    SELECT 
        [Facility],
        COUNT(DISTINCT [Purchased By]) AS [NewUsersGenerated]
    FROM [powerBI].[VW_Bookings] b
    WHERE [Facility] IS NOT NULL 
      AND NOT EXISTS (
        SELECT 1
        FROM [powerBI].[VW_Bookings] b2
        WHERE b.[Purchased By] = b2.[Purchased By]
        --AND b2.[Happening Date] < DATEADD(WEEK, -8, GETDATE())
      )
    GROUP BY [Facility]
)
SELECT 
    ws.[Facility],
    ws.[TotalBookings],
    ws.[TotalHsBooked],
    ws.[TotalClients],
    ISNULL(ws.[AverageBookingsPerWeek], 0) AS [AverageBookingsPerWeek],
    ISNULL(ws.[AverageUniqueClientsPerWeek], 0) AS [AverageUniqueClientsPerWeek],
    ISNULL(l8w.[AverageBookingsPerWeekInLast8Weeks], 0) AS [AverageBookingsPerWeekInLast8Weeks],
    ISNULL(l8w.[AverageUniqueClientsPerWeekInLast8Weeks], 0) AS [AverageUniqueClientsPerWeekInLast8Weeks],
    ISNULL(l8w.[AverageHoursPerWeekInLast8Weeks], 0) AS [AverageHoursPerWeekInLast8Weeks],
    ISNULL(nu.[NewUsersGenerated], 0) AS [NewUsersGenerated]
FROM WeeklyStats ws
LEFT JOIN Last8Weeks l8w ON ws.[Facility] = l8w.[Facility]
LEFT JOIN NewUsers nu ON ws.[Facility] = nu.[Facility]
ORDER BY Facility;
