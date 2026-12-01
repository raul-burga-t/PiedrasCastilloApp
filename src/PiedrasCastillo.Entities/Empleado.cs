namespace PiedrasCastillo.Entities
{
    public class Empleado
    {
        public int IdTrabajador { get; set; }
        public string NumDoc { get; set; } = string.Empty;
        public string Nombres { get; set; } = string.Empty;
        public string Apellidos { get; set; } = string.Empty;
        public string NombreCompleto => $"{Nombres} {Apellidos}".Trim();
        public DateTime? FechaIngreso { get; set; }
        public string? Telefono { get; set; }
        public string? Email { get; set; }
        public string Rol { get; set; } = "EMPLEADO"; // EMPLEADO, OPERARIO, VENDEDOR
        public string? Cargo { get; set; }
        public decimal? SueldoMensual { get; set; }
        public string? Especialidad { get; set; }
        public decimal? TarifaMl { get; set; }
    }
}