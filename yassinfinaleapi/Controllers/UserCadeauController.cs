using Microsoft.AspNetCore.Mvc;
using System.Linq;
using System.Threading.Tasks;
using yassinfinaleapi.Users.Repo;

namespace yassinfinaleapi.Controllers
{
	[ApiController]
	[Route("api/[controller]")]
	public class UserCadeauController : ControllerBase
	{
		private readonly IUserRepository _userRepository;

		public UserCadeauController(IUserRepository userRepository)
		{
			_userRepository = userRepository;
		}

		// GET: api/UserCadeau/user/{userId}
		[HttpGet("user/{userId}")]
		public async Task<IActionResult> GetByUser(int userId)
		{
			var items = await _userRepository.GetUserPurchasesAsync(userId);

			var result = items
				.OrderByDescending(x => x.PurchaseDate)
				.Select(x => new
				{
					Id = x.Id,
					UserId = x.UserId,
					CadeauId = x.CadeauId,
					CadeauTitle = x.Cadeau != null ? x.Cadeau.Titre : string.Empty,
					CadeauDescription = x.Cadeau != null ? x.Cadeau.Description : string.Empty,
					CadeauImageUrl = x.Cadeau != null ? x.Cadeau.ImageUrl : null,
					PointsSpent = x.PointsSpent,
					PurchaseDate = x.PurchaseDate
				});

			return Ok(result);
		}
	}
}
