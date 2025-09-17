WITH EndTimesCheck AS (
    SELECT 
        FacilityId,
        RinkId,
		Facility,
        MIN(StartTime) AS MinStartTime,
        MAX(EndTime) AS MaxEndTime,
        CASE 
            WHEN DATENAME(WEEKDAY, [Happening Date]) IN ('Saturday', 'Sunday') THEN 'Weekend'
            ELSE 'Weekday'
        END AS DayType 
    FROM 
        [powerBI].[VW_Listings]
    WHERE 
        [Happening Date] >= '2024-10-01' 
        AND status NOT IN ('Archieved', 'timeblock')
		--and facilityid <32
    GROUP BY 
        FacilityId, RinkId, Facility,
        CASE 
            WHEN DATENAME(WEEKDAY, [Happening Date]) IN ('Saturday', 'Sunday') THEN 'Weekend'
            ELSE 'Weekday'
        END
)
SELECT 
    FacilityId,
    RinkId,
	Facility,
    RIGHT(CONVERT(VARCHAR(20), MIN(CASE WHEN DayType = 'Weekday' THEN MinStartTime END), 100), 7) AS WDST,
    RIGHT(CONVERT(VARCHAR(20), MAX(CASE WHEN DayType = 'Weekday' THEN MaxEndTime END), 100), 7) AS WDET,
    CASE 
        WHEN MAX(CASE WHEN DayType = 'Weekday' THEN MaxEndTime END) < '23:00:00' THEN 1
        ELSE 0
    END AS WDEndBefore11PM,
    CASE 
        WHEN MAX(CASE WHEN DayType = 'Weekday' THEN MaxEndTime END) < '22:00:00' THEN 1
        ELSE 0
    END AS WDEndBefore10PM,
    RIGHT(CONVERT(VARCHAR(20), MIN(CASE WHEN DayType = 'Weekend' THEN MinStartTime END), 100), 7) AS WEST,
    RIGHT(CONVERT(VARCHAR(20), MAX(CASE WHEN DayType = 'Weekend' THEN MaxEndTime END), 100), 7) AS WEET,
    CASE 
        WHEN MAX(CASE WHEN DayType = 'Weekend' THEN MaxEndTime END) < '23:00:00' THEN 1
        ELSE 0
    END AS WEEndBefore11PM,
    CASE 
        WHEN MAX(CASE WHEN DayType = 'Weekend' THEN MaxEndTime END) < '22:00:00' THEN 1
        ELSE 0
    END AS WEEndBefore10PM
FROM 
    EndTimesCheck
GROUP BY 
    FacilityId, RinkId,Facility
ORDER BY 
    FacilityId, RinkId;
