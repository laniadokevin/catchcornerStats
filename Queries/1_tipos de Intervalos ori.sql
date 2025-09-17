WITH Duration AS (
    SELECT 
        FacilityId,
        RinkId,
        Facility,
        ArenaRink,
        DATEDIFF(minute, StartTime, EndTime) AS DurationInMinutes
    FROM 
        powerBI.VW_Listings
    WHERE 
        FacilityId = 147
        AND status NOT IN ('Archieved', 'timeblock')
)

SELECT 
    FacilityId,
    RinkId,
    Facility,
    ArenaRink,
    MAX(CASE WHEN DurationInMinutes = 60 THEN 1 ELSE 0 END) AS has60,
    MAX(CASE WHEN DurationInMinutes = 90 THEN 1 ELSE 0 END) AS has90,
    MAX(CASE WHEN DurationInMinutes = 120 THEN 1 ELSE 0 END) AS has120
FROM 
    Duration
GROUP BY 
    FacilityId, RinkId, Facility, ArenaRink;
