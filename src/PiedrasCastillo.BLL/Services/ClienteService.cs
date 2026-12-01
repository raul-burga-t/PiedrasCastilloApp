using PiedrasCastillo.DAL.Repositories;
using PiedrasCastillo.Entities;

namespace PiedrasCastillo.BLL.Services
{
    public class ClienteService
    {
        private readonly ClienteRepository _repo = new();

        public List<Cliente> Buscar(string filtro = "", string tipoCliente = "TODOS")
        {
            return _repo.BuscarClientes(filtro, tipoCliente);
        }

        public int Registrar(Cliente cliente)
        {
            if (cliente.TipoCliente == "JURIDICO")
            {
                if (string.IsNullOrWhiteSpace(cliente.Documento) || cliente.Documento.Length != 11 ||
                    !cliente.Documento.All(char.IsDigit) || (cliente.Documento[0] != '1' && cliente.Documento[0] != '2'))
                {
                    throw new ArgumentException("El RUC debe tener 11 dígitos numéricos y empezar con 1 o 2.");
                }
                if (string.IsNullOrWhiteSpace(cliente.RazonSocial))
                {
                    throw new ArgumentException("La Razón Social es obligatoria para un cliente jurídico.");
                }
            }
            else
            {
                if (!string.IsNullOrWhiteSpace(cliente.Documento) &&
                    (cliente.Documento.Length != 8 || !cliente.Documento.All(char.IsDigit)))
                {
                    throw new ArgumentException("El DNI debe tener exactamente 8 dígitos numéricos.");
                }
                if (string.IsNullOrWhiteSpace(cliente.Nombres) || string.IsNullOrWhiteSpace(cliente.Apellidos))
                {
                    throw new ArgumentException("Los nombres y apellidos son obligatorios.");
                }
            }

            return _repo.InsertarCliente(cliente);
        }
    }
}