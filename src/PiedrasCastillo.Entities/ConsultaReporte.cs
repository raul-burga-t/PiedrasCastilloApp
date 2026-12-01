namespace PiedrasCastillo.Entities
{
    public class ConsultaReporte
    {
        public string Codigo { get; set; } = string.Empty;
        public string Categoria { get; set; } = string.Empty; // "Básica" o "Avanzada"
        public string Titulo { get; set; } = string.Empty;
        public string Descripcion { get; set; } = string.Empty;
        public string SqlQuery { get; set; } = string.Empty;
        public bool RequiereParametroFecha { get; set; }
        public bool RequiereParametroEstado { get; set; }
        public string? EstadoPorDefecto { get; set; }
    }
}