using System.ComponentModel.DataAnnotations;

namespace yassinfinaleapi.Users.Data
{
    public class PurchaseRequest
    {
        [Required]
        public int UserId { get; set; }
        
        [Required]
        public int CadeauId { get; set; }
    }
}