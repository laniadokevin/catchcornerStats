
-- CTE para la comparación entre horarios y precios de marzo y noviembre
with SummerComparison AS (
    SELECT
        FacilityId,
        RinkId,
        MAX(CASE WHEN MarchTime <> NovTime THEN 1 ELSE 0 END) AS summerDiffTime,
        STRING_AGG(CASE WHEN MarchTime <> NovTime 
                        THEN CONVERT(VARCHAR(MAX), RIGHT(CONVERT(VARCHAR(20), marchTime, 100), 7)) + ' (Mar) vs ' + CONVERT(VARCHAR(MAX),  RIGHT(CONVERT(VARCHAR(20), novTime, 100), 7))  + ' (Nov)' 
                        ELSE NULL END, ', ') AS DiffTime,
        MAX(CASE WHEN MarchPrice <> NovPrice THEN 1 ELSE 0 END) AS summerDiffPrice,
        STRING_AGG(CASE WHEN MarchPrice <> NovPrice 
                        THEN CONVERT(VARCHAR(MAX), MarchPrice) + ' (Mar) vs ' + CONVERT(VARCHAR(MAX), NovPrice) + ' (Nov)' 
                        ELSE NULL END, ', ') AS DiffPrice
    FROM (
        SELECT
            FacilityId,
            RinkId,
            MAX(CASE WHEN [Happening Date] BETWEEN '2024-03-24' AND '2024-03-30' THEN EndTime END) AS MarchTime,
            MAX(CASE WHEN [Happening Date] BETWEEN '2024-03-24' AND '2024-03-30' THEN PricePerHourWithTax END) AS MarchPrice,
            MAX(CASE WHEN [Happening Date] BETWEEN '2024-11-03' AND '2024-11-09' THEN EndTime END) AS NovTime,
            MAX(CASE WHEN [Happening Date] BETWEEN '2024-11-03' AND '2024-11-09' THEN PricePerHourWithTax END) AS NovPrice
        FROM [powerBI].[VW_Listings]
		where --FacilityId=806 AND 
        status != 'Archieved'
        AND status != 'timeblock'
        GROUP BY FacilityId, RinkId
    ) AS Comparison
    GROUP BY FacilityId, RinkId
)

select* from SummerComparison