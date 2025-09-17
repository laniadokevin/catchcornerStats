DECLARE @Month INT = 11;  -- Variable para el mes (e.g., 10 para October)
DECLARE @Year INT = 2024; -- Variable para el año (e.g., 2024)

SELECT 
    FacilityId,
    RinkId,
    Facility,
	ArenaRink,
    COUNT(*) AS Qblocks,
    SUM(CASE 
        WHEN DATEDIFF(MINUTE, StartTime, EndTime) > 0 THEN DATEDIFF(MINUTE, StartTime, EndTime) / 60
        ELSE 0 
    END) AS totalHs 
FROM 
    [powerBI].[VW_Listings]
WHERE 
    status LIKE 'Timeblock'
    AND MONTH([Happening Date]) > @Month
    AND YEAR([Happening Date]) = @Year
    AND StartTime < EndTime 
GROUP BY 
    FacilityId, RinkId, Facility, ArenaRink
ORDER BY 
    FacilityId, RinkId;
