using System.Drawing;
using PiedrasCastillo.BLL.Services;
using PiedrasCastillo.DAL.DbContext;
using PiedrasCastillo.UI.Controls;

namespace PiedrasCastillo.UI.Forms
{
    public class FrmPrincipal : Form
    {
        private readonly ConsultaService _consultaService = new();
        private Label lblEstadoConexion = null!;

        public FrmPrincipal()
        {
            InicializarComponentes();
            IconoHelper.AplicarIcono(this);
            VerificarConexionInicial();
        }

        private void InicializarComponentes()
        {
            Text = "Piedras Castillo - Sistema de Consultas";
            Size = new Size(980, 815); // Altura ampliada para 6 filas de botones sin cortes
            StartPosition = FormStartPosition.CenterScreen;
            BackColor = Color.FromArgb(242, 245, 250);
            FormBorderStyle = FormBorderStyle.FixedSingle;
            MaximizeBox = false;
            Font = new Font("Segoe UI", 9.5F);

            // Cabecera blanca con el logo de la empresa
            var pnlHeader = new Panel
            {
                Dock = DockStyle.Top,
                Height = 120,
                BackColor = Color.White,
                Padding = new Padding(25, 10, 25, 10)
            };

            var picLogo = new PictureBox
            {
                Location = new Point(25, 8),
                Size = new Size(210, 102),
                SizeMode = PictureBoxSizeMode.Zoom,
                Image = IconoHelper.ObtenerLogo()
            };

            var lblTituloPrincipal = new Label
            {
                Text = "CONSULTAS",
                Font = new Font("Segoe UI", 26F, FontStyle.Bold),
                ForeColor = Color.FromArgb(24, 52, 130), // Azul corporativo Piedras Castillo
                AutoSize = true,
                Location = new Point(265, 20)
            };

            var lblSubtitulo = new Label
            {
                Text = "Panel de Inteligencia Comercial • Cuarzos, Granitos, Mármoles y Lajas",
                Font = new Font("Segoe UI", 10.5F),
                ForeColor = Color.FromArgb(95, 105, 120),
                AutoSize = true,
                Location = new Point(268, 70)
            };

            pnlHeader.Controls.AddRange(new Control[] { picLogo, lblTituloPrincipal, lblSubtitulo });

            // Barra separadora azul
            var pnlDivider = new Panel
            {
                Dock = DockStyle.Top,
                Height = 4,
                BackColor = Color.FromArgb(24, 52, 130)
            };

            // Contenedor central de tarjetas / botones de consultas
            var pnlCentro = new Panel
            {
                Dock = DockStyle.Fill,
                Padding = new Padding(35, 18, 35, 15)
            };

            var lblSeccion = new Label
            {
                Text = "Seleccione la consulta o módulo que desea visualizar:",
                Font = new Font("Segoe UI", 11F, FontStyle.Bold),
                ForeColor = Color.FromArgb(40, 50, 70),
                Location = new Point(35, 14),
                AutoSize = true
            };
            pnlCentro.Controls.Add(lblSeccion);

            // 8 botones originales + 4 consultas adicionales (cuadrícula 2x6)
            var botones = new[]
            {
                // --- 8 BOTONES ORIGINALES INTACTOS ---
                new { Titulo = "1. Tipos de Piedras Más Cotizadas", Sub = "Ranking por tipo de piedra (Cuarzo, Granito, Sinterizada)", Color = Color.FromArgb(24, 52, 130), Accion = (Action)(() => AbrirConsultaPorCodigo("BAS-04")) },
                new { Titulo = "2. Directorio e Historial de Clientes", Sub = "Buscar entre los 162 clientes y ver sus proyectos", Color = Color.FromArgb(29, 78, 175), Accion = (Action)(() => new FrmClientes().ShowDialog(this)) },
                new { Titulo = "3. Clientes Recurrentes (EXISTS)", Sub = "Clientes con múltiples preproyectos y solicitudes", Color = Color.FromArgb(24, 52, 130), Accion = (Action)(() => AbrirConsultaPorCodigo("ADV-07")) },
                new { Titulo = "4. Clientes VIP (> S/ 10,000 Pagados)", Sub = "Clientes naturales con mayor volumen de pagos", Color = Color.FromArgb(29, 78, 175), Accion = (Action)(() => AbrirConsultaPorCodigo("ADV-06")) },
                new { Titulo = "5. Recaudación por Proyecto (Trimestre)", Sub = "Ingresos convertidos a PEN de los últimos 3 meses", Color = Color.FromArgb(18, 110, 130), Accion = (Action)(() => AbrirConsultaPorCodigo("ADV-02")) },
                new { Titulo = "6. Pagos por Método y Moneda", Sub = "Estadísticas de Transferencia, Efectivo, Yape y Tarjeta", Color = Color.FromArgb(18, 110, 130), Accion = (Action)(() => AbrirConsultaPorCodigo("BAS-05")) },
                new { Titulo = "7. Ranking y Cuota de Vendedores", Sub = "Ventas y participación porcentual por asesor", Color = Color.FromArgb(30, 115, 90), Accion = (Action)(() => AbrirConsultaPorCodigo("ADV-08")) },
                new { Titulo = "8. Catálogo Completo (20 Consultas SQL)", Sub = "Todas las consultas básicas y avanzadas con código SQL", Color = Color.FromArgb(190, 95, 20), Accion = (Action)(() => new FrmConsultas().ShowDialog(this)) },

                // --- 4 CONSULTAS NUEVAS AGREGADAS ---
                new { Titulo = "9. Saldos Pendientes por Cobrar", Sub = "Cotizaciones aprobadas con deuda activa y saldo restante", Color = Color.FromArgb(165, 42, 65), Accion = (Action)(() => AbrirConsultaPorCodigo("ADV-01")) },
                new { Titulo = "10. Planificación de Proyectos Activos", Sub = "Proyectos en ejecución o planificados y su presupuesto", Color = Color.FromArgb(55, 75, 145), Accion = (Action)(() => AbrirConsultaPorCodigo("BAS-07")) },
                new { Titulo = "11. Cotizaciones Sobre el Promedio", Sub = "Cotizaciones cuyo monto supera el promedio general", Color = Color.FromArgb(95, 65, 150), Accion = (Action)(() => AbrirConsultaPorCodigo("ADV-05")) },
                new { Titulo = "12. Materiales Nunca Cotizados", Sub = "Piedras del catálogo sin cotizaciones registradas", Color = Color.FromArgb(75, 95, 115), Accion = (Action)(() => AbrirConsultaPorCodigo("ADV-04")) }
            };

            int colWidth = 435;
            int rowHeight = 76;
            int startX = 35;
            int startY = 48;
            int gapX = 25;
            int gapY = 14;

            for (int i = 0; i < botones.Length; i++)
            {
                int col = i % 2;
                int row = i / 2;
                var item = botones[i];

                var btn = new Button
                {
                    Location = new Point(startX + col * (colWidth + gapX), startY + row * (rowHeight + gapY)),
                    Size = new Size(colWidth, rowHeight),
                    BackColor = item.Color,
                    ForeColor = Color.White,
                    FlatStyle = FlatStyle.Flat,
                    TextAlign = ContentAlignment.MiddleLeft,
                    Padding = new Padding(16, 6, 12, 6),
                    Cursor = Cursors.Hand,
                    Text = $"{item.Titulo}\n{item.Sub}",
                    Font = new Font("Segoe UI", 9.8F, FontStyle.Bold)
                };
                btn.FlatAppearance.BorderSize = 0;
                btn.Click += (s, e) => item.Accion();
                pnlCentro.Controls.Add(btn);
            }

            // Barra inferior de estado y configuración de servidor SQL
            var pnlFooter = new Panel
            {
                Dock = DockStyle.Bottom,
                Height = 44,
                BackColor = Color.White,
                Padding = new Padding(25, 8, 25, 8)
            };

            lblEstadoConexion = new Label
            {
                Text = "Verificando conexión a SQL Server...",
                Location = new Point(25, 12),
                AutoSize = true,
                Font = new Font("Segoe UI", 9F, FontStyle.Bold)
            };

            var btnConfigServidor = new Button
            {
                Text = "Cambiar Servidor SQL",
                Location = new Point(780, 7),
                Size = new Size(165, 28),
                BackColor = Color.FromArgb(235, 240, 248),
                ForeColor = Color.FromArgb(20, 45, 110),
                FlatStyle = FlatStyle.Flat,
                Cursor = Cursors.Hand
            };
            btnConfigServidor.FlatAppearance.BorderSize = 1;
            btnConfigServidor.Click += BtnConfigServidor_Click;

            pnlFooter.Controls.AddRange(new Control[] { lblEstadoConexion, btnConfigServidor });

            Controls.Add(pnlCentro);
            Controls.Add(pnlDivider);
            Controls.Add(pnlHeader);
            Controls.Add(pnlFooter);
        }

        private void AbrirConsultaPorCodigo(string codigo)
        {
            var consulta = _consultaService.ObtenerCatalogoConsultas().FirstOrDefault(c => c.Codigo == codigo);
            if (consulta != null)
            {
                using var frm = new FrmConsultaRapida(consulta);
                frm.ShowDialog(this);
            }
        }

        private void VerificarConexionInicial()
        {
            try
            {
                using var conn = ConexionDB.ObtenerConexion();
                conn.Open();
                lblEstadoConexion.Text = $"● Conectado a BD: {conn.Database} ({conn.DataSource})";
                lblEstadoConexion.ForeColor = Color.FromArgb(25, 135, 84);
            }
            catch (Exception ex)
            {
                lblEstadoConexion.Text = $"● Error SQL: {ex.Message}";
                lblEstadoConexion.ForeColor = Color.FromArgb(220, 53, 69);
            }
        }

        private void BtnConfigServidor_Click(object? sender, EventArgs e)
        {
            string actual = new Microsoft.Data.SqlClient.SqlConnectionStringBuilder(ConexionDB.ConnectionString).DataSource;
            string nuevoServidor = Microsoft.VisualBasic.Interaction.InputBox(
                "Escribe el nombre de tu servidor SQL Server (ejemplo: localhost, ., .\\SQLEXPRESS o DESKTOP-XXXX):",
                "Configurar Servidor SQL Server",
                actual);

            if (!string.IsNullOrWhiteSpace(nuevoServidor))
            {
                ConexionDB.ConnectionString = $"Server={nuevoServidor.Trim()};Database=PiedrasCastillo;Integrated Security=True;TrustServerCertificate=True;";
                VerificarConexionInicial();
            }
        }
    }
}