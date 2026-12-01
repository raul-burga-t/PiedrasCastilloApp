using System.Data;
using System.Drawing;
using PiedrasCastillo.BLL.Services;
using PiedrasCastillo.Entities;
using PiedrasCastillo.UI.Controls;

namespace PiedrasCastillo.UI.Forms
{
    public class FrmConsultaRapida : Form
    {
        private readonly ConsultaReporte _consulta;
        private readonly string _tituloMostrado;
        private readonly ConsultaService _consultaService = new();

        private DataGridView dgvResultados = null!;
        private Label lblTitulo = null!;
        private Label lblDescripcion = null!;
        private Label lblConteo = null!;
        private ComboBox cboEstado = null!;
        private DateTimePicker dtpDesde = null!;
        private DateTimePicker dtpHasta = null!;
        private Panel pnlFiltros = null!;

        public FrmConsultaRapida(ConsultaReporte consulta, string? tituloPersonalizado = null)
        {
            _consulta = consulta;
            _tituloMostrado = string.IsNullOrWhiteSpace(tituloPersonalizado) ? consulta.Titulo : tituloPersonalizado;
            InicializarComponentes();
            IconoHelper.AplicarIcono(this);
            Ejecutar();
        }

        private void InicializarComponentes()
        {
            Text = $"Piedras Castillo - {_tituloMostrado}";
            Size = new Size(1050, 620);
            StartPosition = FormStartPosition.CenterParent;
            BackColor = Color.FromArgb(245, 247, 250);
            Font = new Font("Segoe UI", 9.5F);

            var pnlHeader = new Panel
            {
                Dock = DockStyle.Top,
                Height = 85,
                BackColor = Color.FromArgb(20, 45, 110),
                Padding = new Padding(20, 12, 20, 12)
            };

            lblTitulo = new Label
            {
                Text = _tituloMostrado,
                ForeColor = Color.White,
                Font = new Font("Segoe UI", 14F, FontStyle.Bold),
                AutoSize = true,
                Location = new Point(20, 12)
            };

            lblDescripcion = new Label
            {
                Text = _consulta.Descripcion,
                ForeColor = Color.FromArgb(215, 225, 245),
                Font = new Font("Segoe UI", 9.5F),
                AutoSize = true,
                Location = new Point(22, 46)
            };

            pnlHeader.Controls.AddRange(new Control[] { lblTitulo, lblDescripcion });

            pnlFiltros = new Panel
            {
                Dock = DockStyle.Top,
                Height = 52,
                BackColor = Color.White,
                Padding = new Padding(20, 10, 20, 10),
                Visible = _consulta.RequiereParametroEstado || _consulta.RequiereParametroFecha
            };

            int x = 20;
            if (_consulta.RequiereParametroEstado)
            {
                var lblEst = new Label { Text = "Estado:", Location = new Point(x, 15), AutoSize = true, Font = new Font("Segoe UI", 9.5F, FontStyle.Bold) };
                x += 60;
                cboEstado = new ComboBox
                {
                    Location = new Point(x, 11),
                    Width = 150,
                    DropDownStyle = ComboBoxStyle.DropDownList
                };
                cboEstado.Items.AddRange(new object[] { "TODOS", "APROBADA", "PENDIENTE", "RECHAZADA", "VENCIDA" });
                cboEstado.SelectedItem = _consulta.EstadoPorDefecto ?? "TODOS";
                x += 170;
                pnlFiltros.Controls.AddRange(new Control[] { lblEst, cboEstado });
            }

            if (_consulta.RequiereParametroFecha)
            {
                var lblD = new Label { Text = "Desde:", Location = new Point(x, 15), AutoSize = true, Font = new Font("Segoe UI", 9.5F, FontStyle.Bold) };
                x += 55;
                dtpDesde = new DateTimePicker { Location = new Point(x, 11), Width = 125, Format = DateTimePickerFormat.Short, Value = new DateTime(2025, 1, 1) };
                x += 140;

                var lblH = new Label { Text = "Hasta:", Location = new Point(x, 15), AutoSize = true, Font = new Font("Segoe UI", 9.5F, FontStyle.Bold) };
                x += 50;
                dtpHasta = new DateTimePicker { Location = new Point(x, 11), Width = 125, Format = DateTimePickerFormat.Short, Value = new DateTime(2026, 12, 31) };
                x += 140;

                pnlFiltros.Controls.AddRange(new Control[] { lblD, dtpDesde, lblH, dtpHasta });
            }

            var btnFiltrar = new Button
            {
                Text = "Actualizar Consulta",
                Location = new Point(x, 9),
                Size = new Size(160, 32),
                BackColor = Color.FromArgb(24, 65, 155),
                ForeColor = Color.White,
                FlatStyle = FlatStyle.Flat,
                Cursor = Cursors.Hand
            };
            btnFiltrar.FlatAppearance.BorderSize = 0;
            btnFiltrar.Click += (s, e) => Ejecutar();
            pnlFiltros.Controls.Add(btnFiltrar);

            var pnlFooter = new Panel
            {
                Dock = DockStyle.Bottom,
                Height = 45,
                BackColor = Color.White,
                Padding = new Padding(20, 8, 20, 8)
            };

            lblConteo = new Label
            {
                Text = "Registros: 0",
                AutoSize = true,
                Location = new Point(20, 12),
                Font = new Font("Segoe UI", 9.5F, FontStyle.Bold),
                ForeColor = Color.FromArgb(20, 45, 110)
            };

            var btnCerrar = new Button
            {
                Text = "Volver al Menú Principal",
                Size = new Size(180, 30),
                Anchor = AnchorStyles.Right | AnchorStyles.Top,
                Location = new Point(840, 7),
                BackColor = Color.FromArgb(220, 53, 69),
                ForeColor = Color.White,
                FlatStyle = FlatStyle.Flat,
                Cursor = Cursors.Hand
            };
            btnCerrar.FlatAppearance.BorderSize = 0;
            btnCerrar.Click += (s, e) => Close();

            pnlFooter.Controls.AddRange(new Control[] { lblConteo, btnCerrar });

            dgvResultados = new DataGridView
            {
                Dock = DockStyle.Fill,
                ReadOnly = true,
                AllowUserToAddRows = false,
                AllowUserToDeleteRows = false,
                AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill,
                SelectionMode = DataGridViewSelectionMode.FullRowSelect,
                BackgroundColor = Color.White,
                BorderStyle = BorderStyle.None,
                RowHeadersVisible = false,
                EnableHeadersVisualStyles = false,
                ColumnHeadersHeight = 36
            };
            dgvResultados.ColumnHeadersDefaultCellStyle.BackColor = Color.FromArgb(235, 240, 250);
            dgvResultados.ColumnHeadersDefaultCellStyle.ForeColor = Color.FromArgb(20, 45, 110);
            dgvResultados.ColumnHeadersDefaultCellStyle.Font = new Font("Segoe UI", 9.5F, FontStyle.Bold);
            dgvResultados.AlternatingRowsDefaultCellStyle.BackColor = Color.FromArgb(248, 250, 253);

            Controls.Add(dgvResultados);
            Controls.Add(pnlFiltros);
            Controls.Add(pnlHeader);
            Controls.Add(pnlFooter);
        }

        private void Ejecutar()
        {
            try
            {
                string? est = _consulta.RequiereParametroEstado ? cboEstado?.SelectedItem?.ToString() : null;
                DateTime? desde = _consulta.RequiereParametroFecha ? dtpDesde?.Value : null;
                DateTime? hasta = _consulta.RequiereParametroFecha ? dtpHasta?.Value : null;

                DataTable dt = _consultaService.EjecutarReporte(_consulta, est, desde, hasta);
                dgvResultados.DataSource = dt;
                lblConteo.Text = $"Total de filas encontradas: {dt.Rows.Count}";
            }
            catch (Exception ex)
            {
                MessageBox.Show($"Error al consultar SQL Server:\n{ex.Message}", "Error de Base de Datos", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }
    }
}