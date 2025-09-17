DECLARE @StartDate DATE = '2010-01-01'; 

SELECT 
    [Facility], 
    COUNT(*) AS [Number of Booking Requests], 
    SUM(CASE WHEN [Status] = 'Declined' THEN 1 ELSE 0 END) AS [Number of Declined Bookings], 
    SUM(CASE WHEN [Status] = 'Accepted' THEN 1 ELSE 0 END) AS [Number of Accepted Bookings], 
    SUM(CASE WHEN [Status] IN ('Cancelled Via Credit', 'Refunded') THEN 1 ELSE 0 END) AS [Number of Cancelled Bookings], 
    CAST(
        ROUND(
            (SUM(CASE WHEN [Status] IN ('Declined', 'Cancelled Via Credit', 'Refunded') THEN 1 ELSE 0 END) * 1.0 / 
             NULLIF(COUNT(*), 0)) * 100, 
            1
        ) AS DECIMAL(10, 1)
    ) AS [Percentage of bookings declined/cancelled] 
FROM 
    [powerBI].[VW_Bookings]
WHERE 
    [Happening Date] >= @StartDate 
GROUP BY 
    [Facility]
ORDER BY 
    [Facility];
