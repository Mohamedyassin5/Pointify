using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using Microsoft.EntityFrameworkCore;
using yassinfinaleapi.Users.Data;
using yassinfinaleapi.Data;

namespace yassinfinaleapi.Users.Repo
{
    public class UserRepository : IUserRepository
    {
        private readonly AppDbContext _dbContext;

        public UserRepository(AppDbContext dbContext)
        {
            _dbContext = dbContext;
        }

        public async Task<User> AddUserAsync(User user)
        {
            await _dbContext.Users.AddAsync(user);
            await _dbContext.SaveChangesAsync();
            return user;
        }

        public async Task<bool> DeleteUserAsync(int id)
        {
            var user = await _dbContext.Users.FindAsync(id);
            if (user != null)
            {
                _dbContext.Users.Remove(user);
                await _dbContext.SaveChangesAsync();
                return true;
            }
            return false;
        }

        public async Task<IEnumerable<User>> GetAllUsersAsync()
        {
            return await _dbContext.Users.AsNoTracking().ToListAsync();
        }

        public async Task<User?> GetUserByIdAsync(int id)
        {
            var user = await _dbContext.Users.AsNoTracking().FirstOrDefaultAsync(s => s.Id == id);
            return user;
        }

        public async Task<User?> UpdateUserAsync(User user)
        {
            var existingUser = await _dbContext.Users.FirstOrDefaultAsync(s => s.Id == user.Id);
            if (existingUser != null)
            {
                existingUser.Name = user.Name;
                existingUser.LastName = user.LastName;
                existingUser.Email = user.Email;
                existingUser.Password = user.Password;
                existingUser.Phone = user.Phone;
                existingUser.DateOfBirth = user.DateOfBirth;
                existingUser.Role = user.Role;
                existingUser.Points = user.Points;
                existingUser.ImageUrl = user.ImageUrl;
                await _dbContext.SaveChangesAsync();
                return existingUser;
            }
            return null;
        }

        public async Task<IEnumerable<User>> GetUsersByRoleAsync(UserRole role)
        {
            var usersByRole = await _dbContext.Users.AsNoTracking().Where(u => u.Role == role).ToListAsync();
            return usersByRole;
        }

        public async Task<User?> AuthenticateUserAsync(string email, string password)
        {
            var user = await _dbContext.Users.AsNoTracking()
                .FirstOrDefaultAsync(u => u.Email.ToLower() == email.ToLower() && u.Password == password);
            return user;
        }

        public async Task<bool> DeductPointsAsync(int userId, int points)
        {
            var user = await _dbContext.Users.FirstOrDefaultAsync(u => u.Id == userId);
            if (user == null || user.Points < points)
            {
                return false;
            }

            user.Points -= points;
            await _dbContext.SaveChangesAsync();
            return true;
        }

        public async Task<UserCadeau> RecordPurchaseAsync(UserCadeau userCadeau)
        {
            userCadeau.PurchaseDate = DateTime.Now;
            await _dbContext.UserCadeaux.AddAsync(userCadeau);
            await _dbContext.SaveChangesAsync();
            return userCadeau;
        }

        public async Task<IEnumerable<UserCadeau>> GetUserPurchasesAsync(int userId)
        {
            var purchases = await _dbContext.UserCadeaux.AsNoTracking()
                .Where(uc => uc.UserId == userId)
                .Include(uc => uc.Cadeau)
                .ToListAsync();
            return purchases;
        }
    }
}