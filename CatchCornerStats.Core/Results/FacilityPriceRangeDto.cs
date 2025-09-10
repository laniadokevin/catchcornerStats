namespace CatchCornerStats.Core.Results
{
    public class FacilityPriceRangeDto
    {
        public string Facility { get; set; }
        public string TimeRange { get; set; }
        public string Resource { get; set; }
        public string Sport { get; set; }
        public decimal PricePerHourWithoutTax { get; set; }
        public string Days { get; set; }
        public string Since { get; set; }
        public string Until { get; set; }
    }
} 