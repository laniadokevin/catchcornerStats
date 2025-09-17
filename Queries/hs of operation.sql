WITH Enero AS (
    SELECT 
        FacilityId,
        Facility,
        StartTime,
        EndTime
    FROM powerBI.VW_Listings
    WHERE [Happening Date] >= '2026-01-01'
      AND [Happening Date] <  '2026-02-01'
      AND Status NOT IN ('archieved')
)
SELECT 
    FacilityId,
    Facility,
    CONVERT(VARCHAR(20), MIN(StartTime), 100) AS StartTime,
    CONVERT(VARCHAR(20), Max(EndTime), 100) AS EndTime
FROM Enero
GROUP BY FacilityId, Facility
ORDER BY Facility;
