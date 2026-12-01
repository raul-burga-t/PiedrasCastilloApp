using System.Text.RegularExpressions;
using Microsoft.Data.SqlClient;

namespace PiedrasCastillo.DAL.DbContext
{
    public class ConexionDB
    {
        private static readonly string ArchivoConfig = Path.Combine(AppContext.BaseDirectory, "servidor.cfg");
        private static string _servidorActual = CargarServidorGuardado();

        public static string ConnectionString
        {
            get => ConstruirCadena(_servidorActual, "PiedrasCastillo");
            set
            {
                var builder = new SqlConnectionStringBuilder(value);
                _servidorActual = builder.DataSource;
                GuardarServidor(_servidorActual);
            }
        }

        public static SqlConnection ObtenerConexion() => new SqlConnection(ConnectionString);

        private static string ConstruirCadena(string servidor, string baseDatos) =>
            $"Server={servidor};Database={baseDatos};Integrated Security=True;TrustServerCertificate=True;Connect Timeout=4;";

        private static string CargarServidorGuardado()
        {
            if (File.Exists(ArchivoConfig))
            {
                string s = File.ReadAllText(ArchivoConfig).Trim();
                if (!string.IsNullOrEmpty(s)) return s;
            }
            return "localhost";
        }

        private static void GuardarServidor(string servidor)
        {
            try { File.WriteAllText(ArchivoConfig, servidor); } catch { }
        }

        /// <summary>
        /// Detecta una instancia SQL disponible y crea/puebla PiedrasCastillo si no existe.
        /// </summary>
        public static (bool ok, string mensaje) InicializarBaseDatosAutomatica()
        {
            string[] candidatos = new[] { _servidorActual, "localhost", @".\SQLEXPRESS", @"(localdb)\MSSQLLocalDB" }
                .Distinct(StringComparer.OrdinalIgnoreCase)
                .ToArray();

            string? servidorValido = null;
            string ultimoError = "";

            foreach (string srv in candidatos)
            {
                try
                {
                    using var connMaster = new SqlConnection(ConstruirCadena(srv, "master"));
                    connMaster.Open();
                    servidorValido = srv;
                    break;
                }
                catch (Exception ex)
                {
                    ultimoError = ex.Message;
                }
            }

            if (servidorValido == null)
                return (false, $"No se encontró SQL Server activo. Detalle: {ultimoError}");

            _servidorActual = servidorValido;
            GuardarServidor(servidorValido);

            try
            {
                using var connMaster = new SqlConnection(ConstruirCadena(servidorValido, "master"));
                connMaster.Open();
                using var cmdCheck = new SqlCommand("SELECT DB_ID('PiedrasCastillo')", connMaster);
                bool existeBD = cmdCheck.ExecuteScalar() != DBNull.Value;

                if (!existeBD)
                {
                    string? carpetaScripts = BuscarCarpetaScripts();
                    if (carpetaScripts == null)
                        return (false, $"Conectado a {servidorValido}, pero no existe la BD 'PiedrasCastillo' ni la carpeta 'scripts'.");

                    string[] archivosSql = Directory.GetFiles(carpetaScripts, "*.sql").OrderBy(f => f).ToArray();
                    foreach (string archivo in archivosSql)
                    {
                        EjecutarScriptConGo(connMaster, File.ReadAllText(archivo));
                    }
                }

                using var connBd = ObtenerConexion();
                connBd.Open();
                return (true, $"Conectado a BD: PiedrasCastillo ({servidorValido})");
            }
            catch (Exception ex)
            {
                return (false, $"Error inicializando BD en {servidorValido}: {ex.Message}");
            }
        }

        private static string? BuscarCarpetaScripts()
        {
            DirectoryInfo? dir = new DirectoryInfo(AppContext.BaseDirectory);
            while (dir != null)
            {
                string ruta = Path.Combine(dir.FullName, "scripts");
                if (Directory.Exists(ruta) && Directory.GetFiles(ruta, "*.sql").Length > 0)
                    return ruta;
                dir = dir.Parent;
            }
            return null;
        }

        private static void EjecutarScriptConGo(SqlConnection conn, string sqlCompleto)
        {
            var lotes = Regex.Split(sqlCompleto, @"^\s*GO\s*$", RegexOptions.Multiline | RegexOptions.IgnoreCase);
            foreach (string lote in lotes)
            {
                if (string.IsNullOrWhiteSpace(lote)) continue;
                using var cmd = new SqlCommand(lote, conn) { CommandTimeout = 120 };
                cmd.ExecuteNonQuery();
            }
        }
    }
}