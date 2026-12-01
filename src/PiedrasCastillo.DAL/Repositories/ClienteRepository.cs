using System.Data;
using Microsoft.Data.SqlClient;
using PiedrasCastillo.DAL.DbContext;
using PiedrasCastillo.Entities;

namespace PiedrasCastillo.DAL.Repositories
{
    public class ClienteRepository
    {
        public List<Cliente> BuscarClientes(string filtro = "", string tipoCliente = "TODOS")
        {
            var lista = new List<Cliente>();

            const string sql = @"
                SELECT 
                    c.id_cliente,
                    CASE WHEN cj.id_cliente IS NOT NULL THEN 'JURIDICO' ELSE 'NATURAL' END AS tipo_cliente,
                    COALESCE(cj.ruc, cn.dni, 'S/D') AS documento,
                    COALESCE(cj.razon_social, LTRIM(RTRIM(CONCAT(ISNULL(cn.tratamiento + ' ', ''), cn.nombres, ' ', cn.apellidos)))) AS nombre_display,
                    cn.tratamiento,
                    cn.nombres,
                    cn.apellidos,
                    cj.razon_social,
                    cj.representante_legal,
                    c.direccion,
                    c.email,
                    c.telefono
                FROM dbo.Cliente c
                LEFT JOIN dbo.ClienteNatural cn ON cn.id_cliente = c.id_cliente
                LEFT JOIN dbo.ClienteJuridico cj ON cj.id_cliente = c.id_cliente
                WHERE (@tipo = 'TODOS'
                       OR (@tipo = 'NATURAL' AND cn.id_cliente IS NOT NULL)
                       OR (@tipo = 'JURIDICO' AND cj.id_cliente IS NOT NULL))
                  AND (@filtro = ''
                       OR cn.nombres LIKE '%' + @filtro + '%'
                       OR cn.apellidos LIKE '%' + @filtro + '%'
                       OR CONCAT(cn.nombres, ' ', cn.apellidos) LIKE '%' + @filtro + '%'
                       OR cn.dni LIKE '%' + @filtro + '%'
                       OR cj.razon_social LIKE '%' + @filtro + '%'
                       OR cj.ruc LIKE '%' + @filtro + '%'
                       OR c.telefono LIKE '%' + @filtro + '%'
                       OR c.direccion LIKE '%' + @filtro + '%')
                ORDER BY c.id_cliente DESC;";

            using var conn = ConexionDB.ObtenerConexion();
            using var cmd = new SqlCommand(sql, conn);
            cmd.Parameters.Add("@tipo", SqlDbType.VarChar, 15).Value = tipoCliente;
            cmd.Parameters.Add("@filtro", SqlDbType.NVarChar, 150).Value = filtro.Trim();

            conn.Open();
            using var reader = cmd.ExecuteReader();
            while (reader.Read())
            {
                lista.Add(new Cliente
                {
                    IdCliente = reader.GetInt32(0),
                    TipoCliente = reader.GetString(1),
                    Documento = reader.GetString(2),
                    NombreCompletoORazonSocial = reader.GetString(3),
                    Tratamiento = reader.IsDBNull(4) ? null : reader.GetString(4),
                    Nombres = reader.IsDBNull(5) ? null : reader.GetString(5),
                    Apellidos = reader.IsDBNull(6) ? null : reader.GetString(6),
                    RazonSocial = reader.IsDBNull(7) ? null : reader.GetString(7),
                    RepresentanteLegal = reader.IsDBNull(8) ? null : reader.GetString(8),
                    Direccion = reader.IsDBNull(9) ? null : reader.GetString(9),
                    Email = reader.IsDBNull(10) ? null : reader.GetString(10),
                    Telefono = reader.IsDBNull(11) ? null : reader.GetString(11)
                });
            }

            return lista;
        }

        public int InsertarCliente(Cliente cliente)
        {
            using var conn = ConexionDB.ObtenerConexion();
            conn.Open();
            using var tx = conn.BeginTransaction();

            try
            {
                const string sqlBase = @"
                    INSERT INTO dbo.Cliente (direccion, email, telefono)
                    OUTPUT INSERTED.id_cliente
                    VALUES (@direccion, @email, @telefono);";

                int nuevoId;
                using (var cmdBase = new SqlCommand(sqlBase, conn, tx))
                {
                    cmdBase.Parameters.AddWithValue("@direccion", (object?)cliente.Direccion ?? DBNull.Value);
                    cmdBase.Parameters.AddWithValue("@email", (object?)cliente.Email ?? DBNull.Value);
                    cmdBase.Parameters.AddWithValue("@telefono", (object?)cliente.Telefono ?? DBNull.Value);
                    nuevoId = (int)cmdBase.ExecuteScalar();
                }

                if (cliente.TipoCliente == "JURIDICO")
                {
                    const string sqlJur = @"
                        INSERT INTO dbo.ClienteJuridico (id_cliente, ruc, razon_social, representante_legal)
                        VALUES (@id, @ruc, @razon, @rep);";
                    using var cmdJur = new SqlCommand(sqlJur, conn, tx);
                    cmdJur.Parameters.AddWithValue("@id", nuevoId);
                    cmdJur.Parameters.AddWithValue("@ruc", cliente.Documento);
                    cmdJur.Parameters.AddWithValue("@razon", cliente.RazonSocial ?? string.Empty);
                    cmdJur.Parameters.AddWithValue("@rep", (object?)cliente.RepresentanteLegal ?? DBNull.Value);
                    cmdJur.ExecuteNonQuery();
                }
                else
                {
                    const string sqlNat = @"
                        INSERT INTO dbo.ClienteNatural (id_cliente, dni, tratamiento, nombres, apellidos)
                        VALUES (@id, @dni, @trat, @nombres, @apellidos);";
                    using var cmdNat = new SqlCommand(sqlNat, conn, tx);
                    cmdNat.Parameters.AddWithValue("@id", nuevoId);
                    cmdNat.Parameters.AddWithValue("@dni", string.IsNullOrWhiteSpace(cliente.Documento) ? DBNull.Value : cliente.Documento);
                    cmdNat.Parameters.AddWithValue("@trat", (object?)cliente.Tratamiento ?? DBNull.Value);
                    cmdNat.Parameters.AddWithValue("@nombres", cliente.Nombres ?? string.Empty);
                    cmdNat.Parameters.AddWithValue("@apellidos", cliente.Apellidos ?? string.Empty);
                    cmdNat.ExecuteNonQuery();
                }

                tx.Commit();
                return nuevoId;
            }
            catch
            {
                tx.Rollback();
                throw;
            }
        }
    }
}