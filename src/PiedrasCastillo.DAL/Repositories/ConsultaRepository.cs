using System.Data;
using Microsoft.Data.SqlClient;
using PiedrasCastillo.DAL.DbContext;

namespace PiedrasCastillo.DAL.Repositories
{
    public class ConsultaRepository
    {
        public DataTable EjecutarConsulta(string sql, Dictionary<string, object?>? parametros = null)
        {
            var tabla = new DataTable();
            using var conn = ConexionDB.ObtenerConexion();
            using var cmd = new SqlCommand(sql, conn);

            if (parametros != null)
            {
                foreach (var p in parametros)
                {
                    cmd.Parameters.AddWithValue(p.Key, p.Value ?? DBNull.Value);
                }
            }

            using var adapter = new SqlDataAdapter(cmd);
            adapter.Fill(tabla);
            return tabla;
        }

        public DataTable ObtenerHistorialPorCliente(int idCliente)
        {
            const string sql = @"
                SELECT 
                    pp.codigo AS preproyecto,
                    c.codigo AS cotizacion,
                    c.fecha_cotizacion,
                    c.estado AS estado_cotizacion,
                    p.codigo AS proyecto,
                    p.direccion_obra,
                    ov.estado AS estado_orden,
                    ISNULL(SUM(CASE WHEN pg.moneda = 'USD' THEN pg.monto * ISNULL(c.tipo_cambio, 3.45) ELSE pg.monto END), 0) AS total_pagado_pen
                FROM dbo.Preproyecto pp
                LEFT JOIN dbo.Cotizacion c ON c.id_preproyecto = pp.id_preproyecto
                LEFT JOIN dbo.Proyecto p ON p.id_cotizacion = c.id_cotizacion
                LEFT JOIN dbo.OrdenVenta ov ON ov.id_proyecto = p.id_proyecto
                LEFT JOIN dbo.PagoVenta pg ON pg.id_ordenventa = ov.id_ordenventa
                WHERE pp.id_cliente = @id_cliente
                GROUP BY pp.codigo, c.codigo, c.fecha_cotizacion, c.estado, p.codigo, p.direccion_obra, ov.estado
                ORDER BY c.fecha_cotizacion DESC;";

            return EjecutarConsulta(sql, new Dictionary<string, object?>
            {
                ["@id_cliente"] = idCliente
            });
        }
    }
}