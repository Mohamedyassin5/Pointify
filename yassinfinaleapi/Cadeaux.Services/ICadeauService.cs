using System.Collections.Generic;
using System.Threading.Tasks;
using yassinfinaleapi.Cadeaux.Data;

namespace yassinfinaleapi.Cadeaux.Services
{
    public interface ICadeauService
    {
        Task<IEnumerable<Cadeau>> GetAllCadeauxAsync();
        Task<Cadeau?> GetCadeauByIdAsync(int id);
        Task<Cadeau> AddCadeauAsync(Cadeau cadeau);
        Task<Cadeau?> UpdateCadeauAsync(Cadeau cadeau);
        Task<bool> DeleteCadeauAsync(int id);
        Task<IEnumerable<Cadeau>> GetCadeauxDisponiblesAsync();
        Task<IEnumerable<Cadeau>> GetCadeauxByPriceRangeAsync(int minPoints, int maxPoints);
        Task<bool> UpdateCadeauDisponibiliteAsync(int cadeauId, bool estDisponible);
    }
}
