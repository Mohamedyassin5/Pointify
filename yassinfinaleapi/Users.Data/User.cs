using System;
using System.ComponentModel.DataAnnotations;

namespace yassinfinaleapi.Users.Data
{
    public class User
    {
        public int Id { get; set; }
        
        [Required]
        [StringLength(50)]
        public string Name { get; set; } = string.Empty;
        
        [Required]
        [StringLength(50)]
        public string LastName { get; set; } = string.Empty;
        
        [Required]
        [EmailAddress]
        public string Email { get; set; } = string.Empty;
        
        [Required]
        [StringLength(100, MinimumLength = 6)]
        [DataType(DataType.Password)]
        public string Password { get; set; } = string.Empty;
        
        [Phone]
        public string? Phone { get; set; }
        
        public DateTime DateOfBirth { get; set; }
        
        public UserRole Role { get; set; } = UserRole.User;
        
        public int Points { get; set; } = 300;
        
        public string? ImageUrl { get; set; }
    }
}
