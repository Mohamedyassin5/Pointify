using System.Collections.Generic;
using System.Threading.Tasks;
using yassinfinaleapi.Users.Data;

namespace yassinfinaleapi.Users.Services
{
    public interface IUserService
    {
        Task<IEnumerable<User>> GetAllUsersAsync();
        Task<User> GetUserByIdAsync(int id);
        Task<User> AddUserAsync(User user);
        Task<User> UpdateUserAsync(User user);
        Task<bool> DeleteUserAsync(int id);
        Task<IEnumerable<User>> GetUsersByRoleAsync(UserRole role);
        Task<bool> IsUserInRoleAsync(int id, UserRole role);
        Task<User> AuthenticateUserAsync(string email, string password);
        Task<(bool Success, string Message, UserCadeau? Purchase)> PurchaseCadeauAsync(PurchaseRequest request);
        Task<IEnumerable<UserCadeau>> GetUserPurchasesAsync(int userId);
    }
}
