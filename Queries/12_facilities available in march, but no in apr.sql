SELECT DISTINCT Facility, FacilityID
FROM [powerBI].[VW_Listings]
WHERE [Status] NOT IN ('Archieved', 'Timeblock','Expired','Deactivated')
  AND [FacilityID] IN (
      SELECT FacilityID
      FROM [powerBI].[VW_Listings]
      WHERE [Status] NOT IN ('Archieved', 'Timeblock','Expired','Deactivated')
        AND [Happening Date] BETWEEN '2025-08-21' AND '2025-10-31'
  )
  AND [FacilityID] NOT IN (
      SELECT FacilityID
      FROM [powerBI].[VW_Listings]
      WHERE [Status] NOT IN ('Archieved', 'Timeblock','Expired','Deactivated')
        AND [Happening Date] >= '2026-01-01'
  );
