using Microsoft.Data.SqlClient;

namespace PiedrasCastillo.DAL.DbContext
{
    public class ConexionDB
    {
        // Ajusta "Server=localhost" a "Server=.\\SQLEXPRESS" si usas SQL Express
        private static string _connectionString =
            "Server=localhost;Database=PiedrasCastillo;Integrated Security=True;TrustServerCertificate=True;";

        public static string ConnectionString
        {
            get => _connectionString;
            set => _connectionString = value;
        }

        public static SqlConnection ObtenerConexion()
        {
            return new SqlConnection(_connectionString);
        }
    }
}