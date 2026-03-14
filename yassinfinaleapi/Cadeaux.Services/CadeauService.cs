using System.Collections.Generic;
using System.Threading.Tasks;
using yassinfinaleapi.Cadeaux.Data;
using yassinfinaleapi.Cadeaux.Repo;

namespace yassinfinaleapi.Cadeaux.Services
{
    public class CadeauService : ICadeauService
    {
        private readonly ICadeauRepository _cadeauRepository;

        public CadeauService(ICadeauRepository cadeauRepository)
        {
            _cadeauRepository = cadeauRepository;
        }

        public Task<Cadeau> AddCadeauAsync(Cadeau cadeau)
        {
            return _cadeauRepository.AddCadeauAsync(cadeau);
        }

        public Task<bool> DeleteCadeauAsync(int id)
        {
            return _cadeauRepository.DeleteCadeauAsync(id);
        }

        public Task<IEnumerable<Cadeau>> GetAllCadeauxAsync()
        {
            return _cadeauRepository.GetAllCadeauxAsync();
        }

        public Task<Cadeau?> GetCadeauByIdAsync(int id)
        {
            return _cadeauRepository.GetCadeauByIdAsync(id);
        }

        public Task<Cadeau?> UpdateCadeauAsync(Cadeau cadeau)
        {
            return _cadeauRepository.UpdateCadeauAsync(cadeau);
        }

        public Task<IEnumerable<Cadeau>> GetCadeauxDisponiblesAsync()
        {
            return _cadeauRepository.GetCadeauxDisponiblesAsync();
        }

        public Task<IEnumerable<Cadeau>> GetCadeauxByPriceRangeAsync(int minPoints, int maxPoints)
        {
            return _cadeauRepository.GetCadeauxByPriceRangeAsync(minPoints, maxPoints);
        }

        public Task<bool> UpdateCadeauDisponibiliteAsync(int cadeauId, bool estDisponible)
        {
            return _cadeauRepository.UpdateCadeauDisponibiliteAsync(cadeauId, estDisponible);
        }
    }
}
