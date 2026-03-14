using System.ComponentModel;

namespace yassinfinaleapi.Users.Data
{
    public enum UserRole
    {
        [Description("User")]
        User = 0,
        
        [Description("Admin")]
        Admin = 1
    }
}