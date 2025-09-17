WITH Base AS (
    SELECT
        Facility,
        FacilityId,
        DATENAME(WEEKDAY, [Happening Date]) AS DayOfWeek,
        CAST([Happening Date] AS DATE) AS Dia,
        DATEPART(HOUR, StartTime) AS Hora,
        PricePerHourWithoutTax,
        ROW_NUMBER() OVER (PARTITION BY Facility, CAST([Happening Date] AS DATE) ORDER BY StartTime) -
        ROW_NUMBER() OVER (PARTITION BY Facility, CAST([Happening Date] AS DATE), PricePerHourWithoutTax ORDER BY StartTime) AS Grupo
    FROM [powerBI].[VW_Listings]
    WHERE 
        [Happening Date] >= CAST(GETDATE() AS DATE)
        --AND [Happening Date] < DATEADD(DAY, 14, GETDATE())  -- 💡 optimización de volumen
        AND FacilityId IN (1046)--, , 851, , , 1046)
        AND Status NOT IN ('Archieved', 'Expired', 'Timeblock')
),
FranjaHoraria AS (
    SELECT
        Facility,
        DayOfWeek,
        PricePerHourWithoutTax,
        MIN(Hora) AS HoraDesde,
        MAX(Hora) + 1 AS HoraHasta,
        COUNT(*) AS Cantidad,
        Grupo,
        Dia
    FROM Base
    GROUP BY Facility, DayOfWeek, Dia, PricePerHourWithoutTax, Grupo
),
AgrupadoPorFranja AS (
    SELECT 
        F1.Facility,
        F1.HoraDesde,
        F1.HoraHasta,
        F1.PricePerHourWithoutTax,
        STUFF((
            SELECT DISTINCT ', ' + F2.DayOfWeek
            FROM FranjaHoraria F2
            WHERE F2.Facility = F1.Facility
              AND F2.HoraDesde = F1.HoraDesde
              AND F2.HoraHasta = F1.HoraHasta
              AND F2.PricePerHourWithoutTax = F1.PricePerHourWithoutTax
            FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 2, ''
        ) AS Dias
    FROM FranjaHoraria F1
    GROUP BY F1.Facility, F1.HoraDesde, F1.HoraHasta, F1.PricePerHourWithoutTax
)
SELECT 
    Facility,
    Dias as weekdays,
	FORMAT(DATEADD(HOUR, HoraDesde, 0), 'hh tt') + ' - ' + FORMAT(DATEADD(HOUR, HoraHasta, 0), 'hh tt') AS time,
    PricePerHourWithoutTax
FROM AgrupadoPorFranja
ORDER BY Facility, HoraDesde;
