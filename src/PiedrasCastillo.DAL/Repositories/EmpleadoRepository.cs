using System.Data;
using Microsoft.Data.SqlClient;
using PiedrasCastillo.DAL.DbContext;
using PiedrasCastillo.Entities;

namespace PiedrasCastillo.DAL.Repositories
{
    public class EmpleadoRepository
    {
        public List<Empleado> ListarPersonal(string filtro = "")
        {
            var lista = new List<Empleado>();
            const string sql = @"
                SELECT 
                    v.id_vendedor AS id,
                    ISNULL(v.dni, 'S/D') AS num_doc,
                    v.nombres,
                    v.apellidos,
                    NULL AS fecha_ingreso,
                    NULL AS telefono,
                    NULL AS email,
                    'VENDEDOR' AS rol,
                    'Asesor Comercial' AS cargo,
                    NULL AS sueldo,
                    NULL AS especialidad,
                    NULL AS tarifa_ml
                FROM dbo.Vendedor v
                WHERE @filtro = '' OR v.nombres LIKE '%' + @filtro + '%' OR v.apellidos LIKE '%' + @filtro + '%' OR v.dni LIKE '%' + @filtro + '%'

                UNION ALL

                SELECT 
                    t.id_trabajador AS id,
                    t.num_doc,
                    t.nombres,
                    t.apellidos,
                    t.fecha_ingreso,
                    t.telefono,
                    t.email,
                    CASE WHEN o.id_trabajador IS NOT NULL THEN 'OPERARIO' ELSE 'EMPLEADO' END AS rol,
                    e.cargo,
                    e.sueldo_mensual,
                    o.especialidad,
                    o.tarifa_ml
                FROM dbo.Trabajador t
                LEFT JOIN dbo.Empleado e ON e.id_trabajador = t.id_trabajador
                LEFT JOIN dbo.Operario o ON o.id_trabajador = t.id_trabajador
                WHERE @filtro = '' OR t.nombres LIKE '%' + @filtro + '%' OR t.apellidos LIKE '%' + @filtro + '%' OR t.num_doc LIKE '%' + @filtro + '%';";

            using var conn = ConexionDB.ObtenerConexion();
            using var cmd = new SqlCommand(sql, conn);
            cmd.Parameters.Add("@filtro", SqlDbType.NVarChar, 100).Value = filtro.Trim();

            conn.Open();
            using var reader = cmd.ExecuteReader();
            while (reader.Read())
            {
                lista.Add(new Empleado
                {
                    IdTrabajador = reader.GetInt32(0),
                    NumDoc = reader.GetString(1),
                    Nombres = reader.GetString(2),
                    Apellidos = reader.GetString(3),
                    FechaIngreso = reader.IsDBNull(4) ? null : reader.GetDateTime(4),
                    Telefono = reader.IsDBNull(5) ? null : reader.GetString(5),
                    Email = reader.IsDBNull(6) ? null : reader.GetString(6),
                    Rol = reader.GetString(7),
                    Cargo = reader.IsDBNull(8) ? null : reader.GetString(8),
                    SueldoMensual = reader.IsDBNull(9) ? null : reader.GetDecimal(9),
                    Especialidad = reader.IsDBNull(10) ? null : reader.GetString(10),
                    TarifaMl = reader.IsDBNull(11) ? null : reader.GetDecimal(11)
                });
            }
            return lista;
        }
    }
}