using CatchCornerStats.Core.Entities;
using CatchCornerStats.Core.Results;

namespace CatchCornerStats.Core.Interfaces
{
    public interface IListingRepository
    {
        Task<IEnumerable<Listing>> GetAllAsync();
        Task<Listing?> GetByFacilityIdAsync(int facilityId);
        Task<IEnumerable<FacilityPriceRangeDto>> GetFacilityPriceRangesAsync(int facilityId);
    }
}
