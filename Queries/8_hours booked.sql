SELECT 
    Facility,
    --FacilityId,
    Status,
    COUNT(*) AS TotalBookings,
    SUM(
        CASE 
            WHEN EndTime < StartTime THEN 
                DATEDIFF(HOUR, 
                    CAST([Happening Date] AS DATETIME) + CAST(StartTime AS DATETIME), 
                    DATEADD(DAY, 1, CAST([Happening Date] AS DATETIME)) + CAST(EndTime AS DATETIME)
                )
            ELSE 
                DATEDIFF(HOUR, 
                    CAST([Happening Date] AS DATETIME) + CAST(StartTime AS DATETIME), 
                    CAST([Happening Date] AS DATETIME) + CAST(EndTime AS DATETIME)
                )
        END
    ) AS TotalHours
FROM 
    [powerBI].[VW_Bookings]
WHERE 
    --FacilityId IN (147,208,216,235,271,311,416,417,418,419,420,421,423,424,425,426,1492,1572) AND 
	[Happening Date] >= '2025-05-26'
	AND [Happening Date] < '2025-06-25'
	AND status NOT IN ('Refunded', 'Declined', 'Cancelled Via Credit')
GROUP BY 
    Facility,
    FacilityId,
    Status
ORDER BY 
    FacilityId, Status;
