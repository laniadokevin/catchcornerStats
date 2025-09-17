DECLARE @Month INT = 10;  -- Variable para el mes (e.g., 10 para octubre)
DECLARE @Year INT = 2024;  -- Variable para el año (e.g., 2024)

WITH Intervalos AS (
    SELECT 
        Facility,
        ArenaRink,
        FacilityID,
        RinkID,
        [Happening Date]
    FROM 
        powerBI.VW_Listings
    WHERE 
        MONTH([Happening Date]) > @Month
        AND YEAR([Happening Date]) = @Year
        --AND Facilityid = 806
        AND status != 'timeblock'
        AND status != 'archieved'
    GROUP BY 
         Facilityid, Rinkid, Facility, ArenaRink,[Happening Date]
),
IntervalosConDiferencia AS (
    SELECT 
        Facility,
        ArenaRink,
        FacilityID,
        Rinkid,
        [Happening Date],
        LAG([Happening Date]) OVER (PARTITION BY Facility, ArenaRink ORDER BY [Happening Date]) AS PreviousStartDate
    FROM 
        Intervalos
), 
Final AS (
    SELECT 
        FacilityID,
        RinkID,
        Facility,
        ArenaRink,
        CASE 
            WHEN PreviousStartDate IS NOT NULL 
                 AND DATEDIFF(MINUTE, PreviousStartDate, [Happening Date]) <= 120
            THEN DATEDIFF(MINUTE, PreviousStartDate, [Happening Date])
            ELSE NULL  
        END AS IntervaloEntreRegistrosEnMinutos
    FROM 
        IntervalosConDiferencia
    WHERE 
        CASE 
            WHEN PreviousStartDate IS NOT NULL 
                 AND DATEDIFF(MINUTE, PreviousStartDate, [Happening Date]) <= 120
            THEN DATEDIFF(MINUTE, PreviousStartDate, [Happening Date])
            ELSE NULL  
        END >0
		group by 
		FacilityId,RinkId,Facility,ArenaRink,
		CASE 
            WHEN PreviousStartDate IS NOT NULL 
                 AND DATEDIFF(MINUTE, PreviousStartDate, [Happening Date]) <= 120
            THEN DATEDIFF(MINUTE, PreviousStartDate, [Happening Date])
            ELSE NULL  
        END

)
--select*from Intervalos
SELECT 
    FacilityID,
    RinkID,
    Facility,
    ArenaRink,
    STRING_AGG(CAST(IntervaloEntreRegistrosEnMinutos AS VARCHAR), ', ') AS IntervalosConcatenados
FROM 
    Final
WHERE 
    IntervaloEntreRegistrosEnMinutos > 0
GROUP BY 
    FacilityID,
    RinkID,
    Facility,
    ArenaRink
ORDER BY 
    FacilityID,
    RinkID,
    Facility, 
    ArenaRink;
