using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using Microsoft.EntityFrameworkCore;
using yassinfinaleapi.Cadeaux.Data;
using yassinfinaleapi.Data;

namespace yassinfinaleapi.Cadeaux.Repo
{
    public class CadeauRepository : ICadeauRepository
    {
        private readonly AppDbContext _dbContext;

        public CadeauRepository(AppDbContext dbContext)
        {
            _dbContext = dbContext;
        }

        public async Task<Cadeau> AddCadeauAsync(Cadeau cadeau)
        {
            cadeau.DateCreation = DateTime.Now;
            await _dbContext.Cadeaux.AddAsync(cadeau);
            await _dbContext.SaveChangesAsync();
            return cadeau;
        }

        public async Task<bool> DeleteCadeauAsync(int id)
        {
            var cadeau = await _dbContext.Cadeaux.FindAsync(id);
            if (cadeau != null)
            {
                _dbContext.Cadeaux.Remove(cadeau);
                await _dbContext.SaveChangesAsync();
                return true;
            }
            return false;
        }

        public async Task<IEnumerable<Cadeau>> GetAllCadeauxAsync()
        {
            return await _dbContext.Cadeaux.AsNoTracking().ToListAsync();
        }

        public async Task<Cadeau?> GetCadeauByIdAsync(int id)
        {
            return await _dbContext.Cadeaux.AsNoTracking().FirstOrDefaultAsync(c => c.Id == id);
        }

        public async Task<Cadeau?> UpdateCadeauAsync(Cadeau cadeau)
        {
            var existingCadeau = await _dbContext.Cadeaux.FirstOrDefaultAsync(c => c.Id == cadeau.Id);
            if (existingCadeau != null)
            {
                existingCadeau.Titre = cadeau.Titre;
                existingCadeau.Description = cadeau.Description;
                existingCadeau.PrixEnPoints = cadeau.PrixEnPoints;
                existingCadeau.ImageUrl = cadeau.ImageUrl;
                existingCadeau.EstDisponible = cadeau.EstDisponible;
                await _dbContext.SaveChangesAsync();
                return existingCadeau;
            }
            return null;
        }

        public async Task<IEnumerable<Cadeau>> GetCadeauxDisponiblesAsync()
        {
            var cadeauxDisponibles = await _dbContext.Cadeaux.AsNoTracking().Where(c => c.EstDisponible).ToListAsync();
            return cadeauxDisponibles;
        }

        public async Task<IEnumerable<Cadeau>> GetCadeauxByPriceRangeAsync(int minPoints, int maxPoints)
        {
            var cadeauxInRange = await _dbContext.Cadeaux.AsNoTracking().Where(c => c.PrixEnPoints >= minPoints && c.PrixEnPoints <= maxPoints).ToListAsync();
            return cadeauxInRange;
        }

        public async Task<bool> UpdateCadeauDisponibiliteAsync(int cadeauId, bool estDisponible)
        {
            var cadeau = await _dbContext.Cadeaux.FirstOrDefaultAsync(c => c.Id == cadeauId);
            if (cadeau == null)
            {
                return false;
            }

            cadeau.EstDisponible = estDisponible;
            await _dbContext.SaveChangesAsync();
            return true;
        }
    }
}
