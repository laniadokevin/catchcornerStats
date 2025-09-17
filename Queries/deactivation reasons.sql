
with DistinctDeactivationReasons AS (
    SELECT 
        FacilityId, 
        RinkId, 
        STRING_AGG(CONVERT(VARCHAR(MAX), [Deactivation Reason]), ', ') AS Blocks
    FROM (
        SELECT DISTINCT FacilityId, RinkId, [Deactivation Reason]
        FROM [powerBI].[VW_Listings]
        WHERE [Deactivation Reason] IS NOT NULL
		--and FacilityId = 147
    ) AS DistinctReasons
    GROUP BY FacilityId, RinkId
) 
select * from DistinctDeactivationReasons