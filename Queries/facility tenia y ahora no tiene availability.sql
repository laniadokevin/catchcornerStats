WITH LastYear AS (
    SELECT DISTINCT FacilityId, Facility, RinkId,ArenaRink,Sport
    FROM powerBI.VW_Listings
    WHERE [Happening Date] >= '2024-09-01'
      AND [Happening Date] <  '2024-09-30'
      AND Status NOT IN ('archieved','timeblock')
),
ThisYear AS (
    SELECT DISTINCT FacilityId, Facility, RinkId,ArenaRink,Sport
    FROM powerBI.VW_Listings
    WHERE [Happening Date] >= '2025-09-11'
      AND [Happening Date] <  '2025-12-31'
      AND Status NOT IN ('archieved','timeblock')
)
SELECT l.FacilityId, l.Facility, l.RinkId, l.ArenaRink,l.Sport
FROM LastYear l
LEFT JOIN ThisYear t ON l.RinkId = t.RinkId
WHERE t.FacilityId IS NULL
ORDER BY l.Facility;
