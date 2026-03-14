using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using System.Collections.Generic;
using System.IO;
using System.Threading.Tasks;
using yassinfinaleapi.Cadeaux.Data;
using yassinfinaleapi.Cadeaux.Services;
using yassinfinaleapi.Users.Data;
using yassinfinaleapi.Users.Services;

namespace yassinfinaleapi.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class CadeauController : ControllerBase
    {
        private readonly ICadeauService _cadeauService;
        private readonly IUserService _userService;

        public CadeauController(ICadeauService cadeauService, IUserService userService)
        {
            _cadeauService = cadeauService;
            _userService = userService;
        }

        // GET: api/Cadeau
        [HttpGet]
        public async Task<ActionResult<IEnumerable<Cadeau>>> GetCadeaux()
        {
            return Ok(await _cadeauService.GetAllCadeauxAsync());
        }

        // GET: api/Cadeau/5
        [HttpGet("{id}")]
        public async Task<ActionResult<Cadeau>> GetCadeau(int id)
        {
            var cadeau = await _cadeauService.GetCadeauByIdAsync(id);

            if (cadeau == null)
            {
                return NotFound();
            }

            return cadeau;
        }

        // GET: api/Cadeau/disponibles
        [HttpGet("disponibles")]
        public async Task<ActionResult<IEnumerable<Cadeau>>> GetCadeauxDisponibles()
        {
            return Ok(await _cadeauService.GetCadeauxDisponiblesAsync());
        }

        // GET: api/Cadeau/prix/{minPoints}/{maxPoints}
        [HttpGet("prix/{minPoints}/{maxPoints}")]
        public async Task<ActionResult<IEnumerable<Cadeau>>> GetCadeauxByPriceRange(int minPoints, int maxPoints)
        {
            return Ok(await _cadeauService.GetCadeauxByPriceRangeAsync(minPoints, maxPoints));
        }

        // POST: api/Cadeau
        [HttpPost]
        public async Task<ActionResult<Cadeau>> PostCadeau(Cadeau cadeau)
        {
            var createdCadeau = await _cadeauService.AddCadeauAsync(cadeau);
            return CreatedAtAction(nameof(GetCadeau), new { id = createdCadeau.Id }, createdCadeau);
        }

        // POST: api/Cadeau/upload-image
        [HttpPost("upload-image")]
        public async Task<ActionResult<object>> UploadImage(IFormFile image)
        {
            if (image == null || image.Length == 0)
            {
                return BadRequest(new { message = "Aucune image fournie" });
            }

            // Vérifier le type de fichier
            var allowedExtensions = new[] { ".jpg", ".jpeg", ".png", ".gif" };
            var fileExtension = Path.GetExtension(image.FileName).ToLowerInvariant();
            
            if (!allowedExtensions.Contains(fileExtension))
            {
                return BadRequest(new { message = "Format d'image non supporté. Utilisez JPG, PNG ou GIF." });
            }

            // Vérifier la taille (max 5MB)
            if (image.Length > 5 * 1024 * 1024)
            {
                return BadRequest(new { message = "L'image ne peut pas dépasser 5MB" });
            }

            try
            {
                // Créer le dossier uploads s'il n'existe pas
                var uploadsFolder = Path.Combine(Directory.GetCurrentDirectory(), "wwwroot", "uploads");
                if (!Directory.Exists(uploadsFolder))
                {
                    Directory.CreateDirectory(uploadsFolder);
                }

                // Générer un nom unique pour le fichier
                var uniqueFileName = Guid.NewGuid().ToString() + fileExtension;
                var filePath = Path.Combine(uploadsFolder, uniqueFileName);

                // Sauvegarder le fichier
                using (var stream = new FileStream(filePath, FileMode.Create))
                {
                    await image.CopyToAsync(stream);
                }

                var imageUrl = $"/uploads/{uniqueFileName}";
                return Ok(new { imageUrl = imageUrl });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { message = "Erreur lors de l'upload de l'image", error = ex.Message });
            }
        }

        // PUT: api/Cadeau/5
        [HttpPut("{id}")]
        public async Task<IActionResult> PutCadeau(int id, Cadeau cadeau)
        {
            if (id != cadeau.Id)
            {
                return BadRequest();
            }

            var updatedCadeau = await _cadeauService.UpdateCadeauAsync(cadeau);
            
            if (updatedCadeau == null)
            {
                return NotFound();
            }

            return NoContent();
        }

        // DELETE: api/Cadeau/5
        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteCadeau(int id)
        {
            var result = await _cadeauService.DeleteCadeauAsync(id);
            
            if (!result)
            {
                return NotFound();
            }

            return NoContent();
        }

        // POST: api/Cadeau/{id}/acheter
        [HttpPost("{id}/acheter")]
        public async Task<IActionResult> AcheterCadeau(int id, [FromBody] PurchaseRequest request)
        {
            // Validate that the cadeau ID in the URL matches the request
            if (id != request.CadeauId)
            {
                return BadRequest(new { message = "Cadeau ID mismatch" });
            }

            var result = await _userService.PurchaseCadeauAsync(request);
            
            if (!result.Success)
            {
                return BadRequest(new { message = result.Message });
            }

            return Ok(new { 
                message = result.Message, 
                purchase = result.Purchase 
            });
        }
    }
}
