using System;
using System.ComponentModel.DataAnnotations;

namespace yassinfinaleapi.Cadeaux.Data
{
    public class Cadeau
    {
        public int Id { get; set; }
        
        [Required]
        [StringLength(100)]
        public string Titre { get; set; } = string.Empty;
        
        [Required]
        [StringLength(500)]
        public string Description { get; set; } = string.Empty;
        
        [Required]
        [Range(1, int.MaxValue, ErrorMessage = "Le prix doit être supérieur à 0")]
        public int PrixEnPoints { get; set; }
        
        [StringLength(255)]
        public string? ImageUrl { get; set; }
        
        public DateTime DateCreation { get; set; } = DateTime.Now;
        
        public bool EstDisponible { get; set; } = true;
    }
}
