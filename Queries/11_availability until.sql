SELECT 
    Facility,
    ArenaRink,
    FacilityID,
    RinkID,
    COUNT(*) AS TotalListings,
    MAX([Happening Date]) AS LastHappeningDate,
    CASE 
        WHEN COUNT(CASE WHEN [Happening Date] > '2025-07-16' THEN 1 END) > 0 
            THEN CAST(1 AS BIT)
        ELSE CAST(0 AS BIT)
    END AS HasFutureData
FROM [powerBI].[VW_Listings]
WHERE [Status] NOT IN ('Archived', 'Expired', 'Timeblock')
GROUP BY Facility, ArenaRink, FacilityID, RinkID
order by FacilityID, RinkID
