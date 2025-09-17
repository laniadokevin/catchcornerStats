DECLARE @Facility NVARCHAR(150) = 'Cunningham Tennis'; 

-- 1. Total Bookings
SELECT 
    COUNT(*) AS TotalBookings
FROM [powerBI].[VW_Bookings]
WHERE [Facility] = @Facility;

-- 2. Total Hours Booked
SELECT 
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
    ) AS TotalHsBooked
FROM [powerBI].[VW_Bookings]
WHERE [Facility] = @Facility;

-- 3. Total Clients
SELECT 
    COUNT(DISTINCT [Purchased By]) AS TotalClients
FROM [powerBI].[VW_Bookings]
WHERE [Facility] = @Facility;

-- 4. Average Bookings Per Week
SELECT 
    ROUND(COUNT(*) * 1.0 / NULLIF(DATEDIFF(WEEK, MIN([Happening Date]), MAX([Happening Date])), 0), 2) AS AverageBookingsPerWeek
FROM [powerBI].[VW_Bookings]
WHERE [Facility] = @Facility;

-- 5. Average Unique Clients Per Week
SELECT 
    ROUND(COUNT(DISTINCT [Purchased By]) * 1.0 / NULLIF(DATEDIFF(WEEK, MIN([Happening Date]), MAX([Happening Date])), 0), 2) AS AverageUniqueClientsPerWeek
FROM [powerBI].[VW_Bookings]
WHERE [Facility] = @Facility;

-- 6. Average Bookings Per Week in Last 8 Weeks
SELECT 
    ROUND(COUNT(*) * 1.0 / 8, 2) AS AverageBookingsPerWeekInLast8Weeks
FROM [powerBI].[VW_Bookings]
WHERE [Facility] = @Facility
  AND [Happening Date] >= DATEADD(WEEK, -8, GETDATE());

-- 7. Average Unique Clients Per Week in Last 8 Weeks
SELECT 
    ROUND(COUNT(DISTINCT [Purchased By]) * 1.0 / 8, 2) AS AverageUniqueClientsPerWeekInLast8Weeks
FROM [powerBI].[VW_Bookings]
WHERE [Facility] = @Facility
  AND [Happening Date] >= DATEADD(WEEK, -8, GETDATE());

-- 8. New Users Generated
SELECT 
    COUNT(DISTINCT [Purchased By]) AS NewUsersGenerated
FROM [powerBI].[VW_Bookings] b
WHERE [Facility] = @Facility
  AND NOT EXISTS (
      SELECT 1
      FROM [powerBI].[VW_Bookings] b2
      WHERE b.[Purchased By] = b2.[Purchased By]
        AND b2.[Happening Date] < DATEADD(WEEK, -8, GETDATE())
  );
