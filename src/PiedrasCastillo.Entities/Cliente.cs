namespace PiedrasCastillo.Entities
{
    public class Cliente
    {
        public int IdCliente { get; set; }
        public string TipoCliente { get; set; } = "NATURAL"; // NATURAL o JURIDICO
        public string Documento { get; set; } = string.Empty; // DNI (8) o RUC (11)
        public string NombreCompletoORazonSocial { get; set; } = string.Empty;
        public string? Tratamiento { get; set; }
        public string? Nombres { get; set; }
        public string? Apellidos { get; set; }
        public string? RazonSocial { get; set; }
        public string? RepresentanteLegal { get; set; }
        public string? Direccion { get; set; }
        public string? Email { get; set; }
        public string? Telefono { get; set; }
    }
}