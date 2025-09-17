SELECT 
    Facility,
	SUM(
    CASE 
      WHEN EndTime >= StartTime THEN 
        DATEDIFF(MINUTE, StartTime, EndTime)
      ELSE 
        DATEDIFF(MINUTE, StartTime, '23:59:59') + DATEDIFF(MINUTE, '00:00:00', EndTime) + 1
    END
  ) / 60.0 AS totalHs
    
FROM [powerBI].[VW_Bookings]
WHERE Status = 'Accepted'
  AND [Created Date UTC] BETWEEN '2025-06-26' AND '2025-07-26'
  --and Facility like 'Court 16 - Long Island %'
group by Facility