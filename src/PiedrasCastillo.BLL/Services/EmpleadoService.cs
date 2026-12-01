using PiedrasCastillo.DAL.Repositories;
using PiedrasCastillo.Entities;

namespace PiedrasCastillo.BLL.Services
{
    public class EmpleadoService
    {
        private readonly EmpleadoRepository _repo = new();

        public List<Empleado> Listar(string filtro = "")
        {
            return _repo.ListarPersonal(filtro);
        }
    }
}