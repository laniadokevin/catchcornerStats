/****** Script for SelectTopNRows command from SSMS  ******/
SELECT TOP (100990) [Facility]
      ,[Arena Rink]
      ,[Size]
      ,[Sport]
      ,[IsAvailable]
  FROM [powerBI].[VW_Arena]
  where [Arena Rink] is not null