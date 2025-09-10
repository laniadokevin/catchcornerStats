using CatchCornerStats.Core.Interfaces;
using CatchCornerStats.Core.Entities;
using CatchCornerStats.Data;
using Microsoft.EntityFrameworkCore;
using CatchCornerStats.Core.Results;

namespace CatchCornerStats.Data.Repositories
{
    public class ListingRepository : IListingRepository
    {
        private readonly AppDbContext _context;

        public ListingRepository(AppDbContext context)
        {
            _context = context;
        }

        public async Task<IEnumerable<Listing>> GetAllAsync()
        {
            return await _context.Listings.ToListAsync();
        }

        public async Task<Listing?> GetByFacilityIdAsync(int facilityId)
        {
            return await _context.Listings.FirstOrDefaultAsync(l => l.FacilityId == facilityId);
        }

        public async Task<IEnumerable<FacilityPriceRangeDto>> GetFacilityPriceRangesAsync(int facilityId)
        {
            var sql = @"WITH Base AS (
    SELECT
        Facility,
        ArenaRink,
        sport,
        CAST([Happening Date] AS DATE) AS Dia,
        DATEPART(HOUR, StartTime) AS Hora,
        PricePerHourWithoutTax,
        CASE DATENAME(WEEKDAY, [Happening Date])
            WHEN 'Monday' THEN 1
            WHEN 'Tuesday' THEN 2
            WHEN 'Wednesday' THEN 3
            WHEN 'Thursday' THEN 4
            WHEN 'Friday' THEN 5
            WHEN 'Saturday' THEN 6
            WHEN 'Sunday' THEN 7
        END AS DayNum,
        DATENAME(WEEKDAY, [Happening Date]) AS DayName
    FROM [powerBI].[VW_Listings]
    WHERE [Happening Date] >= CAST(GETDATE() AS DATE)
      AND Status NOT IN ('deactivated','archieved')
      AND FacilityId = {0}
),
SinDup AS (
    SELECT DISTINCT
        Facility, ArenaRink, Hora, PricePerHourWithoutTax, DayNum, DayName, Dia, sport
    FROM Base
),
RangoFechas AS (
    SELECT
        Facility, ArenaRink, Hora, sport, PricePerHourWithoutTax,
        MIN(Dia) AS FechaDesde,
        MAX(Dia) AS FechaHasta
    FROM SinDup
    GROUP BY Facility, ArenaRink, Hora, PricePerHourWithoutTax, sport
),
DiasUnicos AS (
    SELECT DISTINCT
        Facility, ArenaRink, sport, Hora, PricePerHourWithoutTax, DayNum, DayName
    FROM SinDup
),
PorHora AS (
    SELECT
        d.Facility,
        d.ArenaRink,
        d.Hora,
        d.sport,
        d.PricePerHourWithoutTax,
        SUM(POWER(CAST(2 AS BIGINT), d.DayNum - 1)) AS DaysMask,
        STRING_AGG(d.DayName, ', ') WITHIN GROUP (ORDER BY d.DayNum) AS DiasList,
        rf.FechaDesde,
        rf.FechaHasta
    FROM DiasUnicos d
    JOIN RangoFechas rf
      ON rf.Facility = d.Facility
     AND rf.ArenaRink = d.ArenaRink
     AND rf.Hora = d.Hora
     AND rf.PricePerHourWithoutTax = d.PricePerHourWithoutTax
    GROUP BY d.Facility, d.ArenaRink, d.Hora, d.PricePerHourWithoutTax, rf.FechaDesde, rf.FechaHasta, d.Sport
),
PorHoraClasif AS (
    SELECT
        Facility,
        ArenaRink,
        Hora,
        sport,
        PricePerHourWithoutTax,
        DaysMask,
        FechaDesde,
        FechaHasta,
        CASE
            WHEN DaysMask = (POWER(CAST(2 AS BIGINT), 7) - 1) THEN 'All week'
            WHEN DaysMask = (POWER(CAST(2 AS BIGINT), 5) - 1) THEN 'Weekdays'
            WHEN DaysMask = (POWER(CAST(2 AS BIGINT), 7) - 1) - (POWER(CAST(2 AS BIGINT), 5) - 1) THEN 'Weekend'
            ELSE DiasList
        END AS DiasFormateado
    FROM PorHora
),
Islas AS (
    SELECT
        Facility,
        ArenaRink,
        PricePerHourWithoutTax,
        DiasFormateado,
        Hora,
        sport,
        FechaDesde,
        FechaHasta,
        (Hora - ROW_NUMBER() OVER (
            PARTITION BY Facility, ArenaRink, PricePerHourWithoutTax, DiasFormateado
            ORDER BY Hora
        )) AS Grupo
    FROM PorHoraClasif
),
RangosPorRink AS (
    SELECT
        Facility,
        ArenaRink,
        sport,
        PricePerHourWithoutTax,
        DiasFormateado,
        MIN(Hora) AS HoraDesde,
        MAX(Hora) + 1 AS HoraHasta,
        MIN(FechaDesde) AS FechaDesde,
        MAX(FechaHasta) AS FechaHasta
    FROM Islas
    GROUP BY Facility, ArenaRink, PricePerHourWithoutTax, DiasFormateado, Grupo, Sport
),
RangosAgrupados AS (
    SELECT
        Facility,
        ArenaRink,
        PricePerHourWithoutTax,
        DiasFormateado,
        sport,
        HoraDesde,
        HoraHasta,
        MIN(FechaDesde) AS FechaDesde,
        MAX(FechaHasta) AS FechaHasta
    FROM RangosPorRink
    GROUP BY Facility, ArenaRink, PricePerHourWithoutTax, DiasFormateado, HoraDesde, HoraHasta, Sport
)
SELECT
    Facility,
    FORMAT(DATEADD(HOUR, HoraDesde, 0), 'hh tt') + ' - ' +
    FORMAT(DATEADD(HOUR, HoraHasta, 0), 'hh tt') AS TimeRange,
    ArenaRink as Resource,
    sport,
    PricePerHourWithoutTax,
    DiasFormateado AS Days,
    CONVERT(VARCHAR(10), FechaDesde, 103) AS Since,
    CONVERT(VARCHAR(10), FechaHasta, 103) AS Until
FROM RangosAgrupados
ORDER BY Facility, ArenaRink, HoraDesde, PricePerHourWithoutTax, Days;";

            return await _context.Set<FacilityPriceRangeDto>().FromSqlRaw(sql, facilityId).ToListAsync();
        }
    }
}
