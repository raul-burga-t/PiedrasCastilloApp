using System.Drawing;
using PiedrasCastillo.BLL.Services;
using PiedrasCastillo.Entities;
using PiedrasCastillo.UI.Controls;

namespace PiedrasCastillo.UI.Forms
{
    public class FrmConsultas : Form
    {
        private readonly ConsultaService _consultaService = new();
        private List<ConsultaReporte> _catalogo = new();

        private ComboBox cboCategoria = null!;
        private ComboBox cboConsulta = null!;
        private ComboBox cboEstado = null!;
        private DateTimePicker dtpDesde = null!;
        private DateTimePicker dtpHasta = null!;
        private Label lblDescripcion = null!;
        private Label lblFilas = null!;
        private TextBox txtSqlPreview = null!;
        private DataGridView dgvResultados = null!;

        public FrmConsultas()
        {
            InicializarComponentes();
            IconoHelper.AplicarIcono(this);
            _catalogo = _consultaService.ObtenerCatalogoConsultas();
            cboCategoria.SelectedIndex = 0;
        }

        private void InicializarComponentes()
        {
            Text = "Piedras Castillo - Explorador de Consultas SQL (Básicas y Avanzadas)";
            Size = new Size(1150, 680);
            StartPosition = FormStartPosition.CenterParent;
            BackColor = Color.FromArgb(245, 247, 250);
            Font = new Font("Segoe UI", 9.5F);

            var pnlTop = new Panel
            {
                Dock = DockStyle.Top,
                Height = 145,
                BackColor = Color.White,
                Padding = new Padding(20, 12, 20, 12)
            };

            var lblCat = new Label { Text = "Categoría:", Location = new Point(20, 16), AutoSize = true, Font = new Font("Segoe UI", 9.5F, FontStyle.Bold) };
            cboCategoria = new ComboBox { Location = new Point(100, 13), Width = 140, DropDownStyle = ComboBoxStyle.DropDownList };
            cboCategoria.Items.AddRange(new object[] { "TODAS", "Básica", "Avanzada" });
            cboCategoria.SelectedIndexChanged += FiltrarComboConsultas;

            var lblCon = new Label { Text = "Consulta:", Location = new Point(260, 16), AutoSize = true, Font = new Font("Segoe UI", 9.5F, FontStyle.Bold) };
            cboConsulta = new ComboBox { Location = new Point(335, 13), Width = 620, DropDownStyle = ComboBoxStyle.DropDownList };
            cboConsulta.DisplayMember = "Titulo";
            cboConsulta.SelectedIndexChanged += CboConsulta_SelectedIndexChanged;

            var btnEjecutar = new Button
            {
                Text = "Ejecutar",
                Location = new Point(975, 11),
                Size = new Size(130, 32),
                BackColor = Color.FromArgb(20, 45, 110),
                ForeColor = Color.White,
                Font = new Font("Segoe UI", 9.5F, FontStyle.Bold),
                FlatStyle = FlatStyle.Flat,
                Cursor = Cursors.Hand
            };
            btnEjecutar.FlatAppearance.BorderSize = 0;
            btnEjecutar.Click += (s, e) => EjecutarConsultaActual();

            lblDescripcion = new Label
            {
                Text = "Seleccione una consulta para ver su descripción y resultados.",
                Location = new Point(20, 52),
                Size = new Size(1080, 24),
                ForeColor = Color.FromArgb(70, 80, 95)
            };

            var lblEst = new Label { Text = "Estado:", Location = new Point(20, 92), AutoSize = true };
            cboEstado = new ComboBox { Location = new Point(78, 89), Width = 140, DropDownStyle = ComboBoxStyle.DropDownList };
            cboEstado.Items.AddRange(new object[] { "TODOS", "APROBADA", "PENDIENTE", "RECHAZADA", "VENCIDA" });
            cboEstado.SelectedIndex = 0;

            var lblD = new Label { Text = "Desde:", Location = new Point(240, 92), AutoSize = true };
            dtpDesde = new DateTimePicker { Location = new Point(290, 89), Width = 120, Format = DateTimePickerFormat.Short, Value = new DateTime(2025, 1, 1) };

            var lblH = new Label { Text = "Hasta:", Location = new Point(430, 92), AutoSize = true };
            dtpHasta = new DateTimePicker { Location = new Point(478, 89), Width = 120, Format = DateTimePickerFormat.Short, Value = new DateTime(2026, 12, 31) };

            lblFilas = new Label
            {
                Text = "Filas: 0",
                Location = new Point(975, 92),
                AutoSize = true,
                Font = new Font("Segoe UI", 9.5F, FontStyle.Bold),
                ForeColor = Color.FromArgb(20, 45, 110)
            };

            pnlTop.Controls.AddRange(new Control[]
            {
                lblCat, cboCategoria, lblCon, cboConsulta, btnEjecutar,
                lblDescripcion, lblEst, cboEstado, lblD, dtpDesde, lblH, dtpHasta, lblFilas
            });

            txtSqlPreview = new TextBox
            {
                Dock = DockStyle.Bottom,
                Height = 115,
                Multiline = true,
                ReadOnly = true,
                ScrollBars = ScrollBars.Vertical,
                BackColor = Color.FromArgb(28, 33, 45),
                ForeColor = Color.FromArgb(180, 230, 180),
                Font = new Font("Consolas", 9.5F)
            };

            dgvResultados = new DataGridView
            {
                Dock = DockStyle.Fill,
                ReadOnly = true,
                AllowUserToAddRows = false,
                AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill,
                BackgroundColor = Color.White,
                RowHeadersVisible = false
            };

            Controls.Add(dgvResultados);
            Controls.Add(txtSqlPreview);
            Controls.Add(pnlTop);
        }

        private void FiltrarComboConsultas(object? sender, EventArgs e)
        {
            string cat = cboCategoria.SelectedItem?.ToString() ?? "TODAS";
            var filtradas = cat == "TODAS"
                ? _catalogo
                : _catalogo.Where(c => c.Categoria.Equals(cat, StringComparison.OrdinalIgnoreCase)).ToList();

            cboConsulta.DataSource = null;
            cboConsulta.DataSource = filtradas;
            cboConsulta.DisplayMember = "Titulo";
        }

        private void CboConsulta_SelectedIndexChanged(object? sender, EventArgs e)
        {
            if (cboConsulta.SelectedItem is not ConsultaReporte c) return;
            lblDescripcion.Text = $"[{c.Categoria.ToUpper()}] {c.Descripcion}";
            txtSqlPreview.Text = c.SqlQuery.Trim();
            cboEstado.Enabled = c.RequiereParametroEstado;
            dtpDesde.Enabled = c.RequiereParametroFecha;
            dtpHasta.Enabled = c.RequiereParametroFecha;
            if (!string.IsNullOrEmpty(c.EstadoPorDefecto))
                cboEstado.SelectedItem = c.EstadoPorDefecto;

            EjecutarConsultaActual();
        }

        private void EjecutarConsultaActual()
        {
            if (cboConsulta.SelectedItem is not ConsultaReporte c) return;
            try
            {
                var dt = _consultaService.EjecutarReporte(c, cboEstado.SelectedItem?.ToString(), dtpDesde.Value, dtpHasta.Value);
                dgvResultados.DataSource = dt;
                lblFilas.Text = $"Filas: {dt.Rows.Count}";
            }
            catch (Exception ex)
            {
                MessageBox.Show($"Error al ejecutar consulta:\n{ex.Message}", "Error SQL", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }
    }
}