using System.Collections.Generic;
using System.Threading.Tasks;
using yassinfinaleapi.Users.Data;

namespace yassinfinaleapi.Users.Repo
{
    public interface IUserRepository
    {
        Task<IEnumerable<User>> GetAllUsersAsync();
        Task<User?> GetUserByIdAsync(int id);
        Task<User> AddUserAsync(User user);
        Task<User?> UpdateUserAsync(User user);
        Task<bool> DeleteUserAsync(int id);
        Task<IEnumerable<User>> GetUsersByRoleAsync(UserRole role);
        Task<User?> AuthenticateUserAsync(string email, string password);
        Task<bool> DeductPointsAsync(int userId, int points);
        Task<UserCadeau> RecordPurchaseAsync(UserCadeau userCadeau);
        Task<IEnumerable<UserCadeau>> GetUserPurchasesAsync(int userId);
    }
}
