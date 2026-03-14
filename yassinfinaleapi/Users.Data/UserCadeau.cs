using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using yassinfinaleapi.Cadeaux.Data;

namespace yassinfinaleapi.Users.Data
{
    public class UserCadeau
    {
        public int Id { get; set; }
        
        [Required]
        public int UserId { get; set; }
        public User? User { get; set; }
        
        [Required]
        public int CadeauId { get; set; }
        public Cadeau? Cadeau { get; set; }
        
        public DateTime PurchaseDate { get; set; } = DateTime.Now;
        
        public int PointsSpent { get; set; }
    }
}