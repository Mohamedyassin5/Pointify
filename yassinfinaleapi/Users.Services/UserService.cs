using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using yassinfinaleapi.Cadeaux.Services;
using yassinfinaleapi.Users.Data;
using yassinfinaleapi.Users.Repo;
using Microsoft.Extensions.Configuration;

namespace yassinfinaleapi.Users.Services
{
    public class UserService : IUserService
    {
        private readonly IUserRepository _userRepository;
        private readonly ICadeauService _cadeauService;
        private readonly IConfiguration _configuration;

        public UserService(IUserRepository userRepository, ICadeauService cadeauService, IConfiguration configuration)
        {
            _userRepository = userRepository;
            _cadeauService = cadeauService;
            _configuration = configuration;
        }

        public Task<User> AddUserAsync(User user)
        {
            return _userRepository.AddUserAsync(user);
        }

        public Task<bool> DeleteUserAsync(int id)
        {
            return _userRepository.DeleteUserAsync(id);
        }

        public Task<IEnumerable<User>> GetAllUsersAsync()
        {
            return _userRepository.GetAllUsersAsync();
        }

        public async Task<User> GetUserByIdAsync(int id)
        {
            var user = await _userRepository.GetUserByIdAsync(id);
            if (user == null)
                throw new ArgumentException($"User with ID {id} not found");
            return user;
        }

        public async Task<User> UpdateUserAsync(User user)
        {
            var updatedUser = await _userRepository.UpdateUserAsync(user);
            if (updatedUser == null)
                throw new ArgumentException($"User with ID {user.Id} not found");
            return updatedUser;
        }

        public async Task<IEnumerable<User>> GetUsersByRoleAsync(UserRole role)
        {
            return await _userRepository.GetUsersByRoleAsync(role);
        }

        public async Task<bool> IsUserInRoleAsync(int id, UserRole role)
        {
            var user = await _userRepository.GetUserByIdAsync(id);
            return user != null && user.Role == role;
        }

        public async Task<User> AuthenticateUserAsync(string email, string password)
        {
            var user = await _userRepository.AuthenticateUserAsync(email, password);
            if (user == null)
                throw new UnauthorizedAccessException("Invalid email or password");
            return user;
        }

        public async Task<(bool Success, string Message, UserCadeau? Purchase)> PurchaseCadeauAsync(PurchaseRequest request)
        {
            // Get the user
            var user = await _userRepository.GetUserByIdAsync(request.UserId);
            if (user == null)
            {
                return (false, "User not found", null);
            }

            // Get the cadeau
            var cadeau = await _cadeauService.GetCadeauByIdAsync(request.CadeauId);
            if (cadeau == null)
            {
                return (false, "Cadeau not found", null);
            }

            // Check if the cadeau is available
            if (!cadeau.EstDisponible)
            {
                return (false, "Cadeau is not available", null);
            }

            // Check if the user has enough points
            if (user.Points < cadeau.PrixEnPoints)
            {
                return (false, $"Not enough points. Required: {cadeau.PrixEnPoints}, Available: {user.Points}", null);
            }

            // Deduct points from the user
            var pointsDeducted = await _userRepository.DeductPointsAsync(user.Id, cadeau.PrixEnPoints);
            if (!pointsDeducted)
            {
                return (false, "Failed to deduct points", null);
            }

            // Create a new UserCadeau record
            var userCadeau = new UserCadeau
            {
                UserId = user.Id,
                CadeauId = cadeau.Id,
                PointsSpent = cadeau.PrixEnPoints
            };

            // Record the purchase
            var purchase = await _userRepository.RecordPurchaseAsync(userCadeau);

            // Optional purchase bonus from configuration
            var bonusPercent = _configuration.GetValue<int>("Points:PurchaseBonusPercent", 0);
            if (bonusPercent > 0)
            {
                var bonus = (cadeau.PrixEnPoints * bonusPercent) / 100;
                var freshUser = await _userRepository.GetUserByIdAsync(user.Id);
                if (freshUser != null)
                {
                    freshUser.Points += bonus;
                    await _userRepository.UpdateUserAsync(freshUser);
                }
            }

            return (true, "Purchase successful", purchase);
        }

        public async Task<IEnumerable<UserCadeau>> GetUserPurchasesAsync(int userId)
        {
            return await _userRepository.GetUserPurchasesAsync(userId);
        }
    }
}
