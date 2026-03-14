using Microsoft.AspNetCore.Mvc;
using System.Collections.Generic;
using System.Threading.Tasks;
using yassinfinaleapi.Users.Data;
using yassinfinaleapi.Users.Services;

namespace yassinfinaleapi.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class UserController : ControllerBase
    {
        private readonly IUserService _userService;

        public UserController(IUserService userService)
        {
            _userService = userService;
        }

        // GET: api/User
        [HttpGet]
        public async Task<ActionResult<IEnumerable<User>>> GetUsers()
        {
            return Ok(await _userService.GetAllUsersAsync());
        }

        // GET: api/User/5
        [HttpGet("{id}")]
        public async Task<ActionResult<User>> GetUser(int id)
        {
            var user = await _userService.GetUserByIdAsync(id);

            if (user == null)
            {
                return NotFound();
            }

            return user;
        }

        // POST: api/User
        [HttpPost]
        public async Task<ActionResult<User>> PostUser(User user)
        {
            var createdUser = await _userService.AddUserAsync(user);
            return CreatedAtAction(nameof(GetUser), new { id = createdUser.Id }, createdUser);
        }

        // PUT: api/User/5
        [HttpPut("{id}")]
        public async Task<IActionResult> PutUser(int id, User user)
        {
            if (id != user.Id)
            {
                return BadRequest();
            }

            var updatedUser = await _userService.UpdateUserAsync(user);
            
            if (updatedUser == null)
            {
                return NotFound();
            }

            return NoContent();
        }

        // DELETE: api/User/5
        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteUser(int id)
        {
            var result = await _userService.DeleteUserAsync(id);
            
            if (!result)
            {
                return NotFound();
            }

            return NoContent();
        }

        // GET: api/User/role/{role}
        [HttpGet("role/{role}")]
        public async Task<ActionResult<IEnumerable<User>>> GetUsersByRole(UserRole role)
        {
            return Ok(await _userService.GetUsersByRoleAsync(role));
        }

        // GET: api/User/{id}/role
        [HttpGet("{id}/role")]
        public async Task<ActionResult<bool>> IsUserInRole(int id, [FromQuery] UserRole role)
        {
            return Ok(await _userService.IsUserInRoleAsync(id, role));
        }

        // PUT: api/User/{id}/role
        [HttpPut("{id}/role")]
        public async Task<IActionResult> UpdateUserRole(int id, [FromBody] UserRole role)
        {
            var user = await _userService.GetUserByIdAsync(id);
            if (user == null)
            {
                return NotFound();
            }

            user.Role = role;
            await _userService.UpdateUserAsync(user);
            
            return NoContent();
        }

        // GET: api/User/{id}/rolevalue
        [HttpGet("{id}/rolevalue")]
        public async Task<ActionResult<int>> GetUserRoleValue(int id)
        {
            var user = await _userService.GetUserByIdAsync(id);
            if (user == null)
            {
                return NotFound();
            }

            // Return 0 for User, 1 for Admin
            return Ok((int)user.Role);
        }

        // POST: api/User/authenticate
        [HttpPost("authenticate")]
        public async Task<ActionResult<object>> AuthenticateUser([FromBody] AuthenticateRequest request)
        {
            var user = await _userService.AuthenticateUserAsync(request.Email, request.Password);
            if (user == null)
            {
                return Unauthorized(new { message = "Invalid email or password" });
            }

            return Ok(new 
            { 
                userId = user.Id,
                email = user.Email,
                name = user.Name,
                lastName = user.LastName,
                roleValue = (int)user.Role, // 0 for User, 1 for Admin
                roleName = user.Role.ToString(),
                points = user.Points,
                imageUrl = user.ImageUrl
            });
        }

        // POST: api/User/purchase
        [HttpPost("purchase")]
        public async Task<ActionResult<object>> PurchaseCadeau([FromBody] PurchaseRequest request)
        {
            var result = await _userService.PurchaseCadeauAsync(request);
            
            if (!result.Success)
            {
                return BadRequest(new { message = result.Message });
            }

            return Ok(new
            {
                message = result.Message,
                purchase = result.Purchase
            });
        }

        // GET: api/User/{id}/purchases
        [HttpGet("{id}/purchases")]
        public async Task<ActionResult<IEnumerable<UserCadeau>>> GetUserPurchases(int id)
        {
            var purchases = await _userService.GetUserPurchasesAsync(id);
            return Ok(purchases);
        }

        // PUT: api/User/{id}/image
        [HttpPut("{id}/image")]
        public async Task<IActionResult> UpdateUserImage(int id, [FromBody] UpdateImageRequest request)
        {
            var user = await _userService.GetUserByIdAsync(id);
            if (user == null)
            {
                return NotFound();
            }

            user.ImageUrl = request.ImageUrl;
            await _userService.UpdateUserAsync(user);
            
            return Ok(new { message = "User image updated successfully", imageUrl = user.ImageUrl });
        }
    }

    public class AuthenticateRequest
    {
        public string Email { get; set; } = string.Empty;
        public string Password { get; set; } = string.Empty;
    }

    public class UpdateImageRequest
    {
        public string ImageUrl { get; set; } = string.Empty;
    }
}
