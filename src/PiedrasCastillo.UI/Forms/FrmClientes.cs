using System.Drawing;
using PiedrasCastillo.BLL.Services;
using PiedrasCastillo.Entities;
using PiedrasCastillo.UI.Controls;

namespace PiedrasCastillo.UI.Forms
{
    public class FrmClientes : Form
    {
        private readonly ClienteService _clienteService = new();
        private readonly ConsultaService _consultaService = new();

        private TextBox txtBuscar = null!;
        private ComboBox cboTipoFiltro = null!;
        private DataGridView dgvClientes = null!;
        private DataGridView dgvHistorial = null!;
        private Label lblClienteSeleccionado = null!;

        // Controles de registro rápido
        private ComboBox cboTipoNuevo = null!;
        private TextBox txtDocNuevo = null!;
        private TextBox txtNombresNuevo = null!;
        private TextBox txtApellidosNuevo = null!;
        private TextBox txtTelefonoNuevo = null!;
        private TextBox txtDireccionNuevo = null!;

        public FrmClientes()
        {
            InicializarComponentes();
            IconoHelper.AplicarIcono(this);
            CargarClientes();
        }

        private void InicializarComponentes()
        {
            Text = "Piedras Castillo - Consulta y Gestión de Clientes";
            Size = new Size(1180, 690);
            StartPosition = FormStartPosition.CenterParent;
            BackColor = Color.FromArgb(245, 247, 250);
            Font = new Font("Segoe UI", 9.5F);

            var pnlTop = new Panel
            {
                Dock = DockStyle.Top,
                Height = 65,
                BackColor = Color.FromArgb(20, 45, 110),
                Padding = new Padding(20, 15, 20, 10)
            };

            var lblHeader = new Label
            {
                Text = "DIRECTORIO DE CLIENTES E HISTORIAL DE PROYECTOS",
                ForeColor = Color.White,
                Font = new Font("Segoe UI", 13F, FontStyle.Bold),
                AutoSize = true,
                Location = new Point(20, 18)
            };
            pnlTop.Controls.Add(lblHeader);

            var pnlBusqueda = new Panel
            {
                Dock = DockStyle.Top,
                Height = 55,
                BackColor = Color.White,
                Padding = new Padding(15, 10, 15, 10)
            };

            var lblB = new Label { Text = "Buscar (Nombre, DNI/RUC, Teléfono, Dirección):", Location = new Point(15, 16), AutoSize = true, Font = new Font("Segoe UI", 9F, FontStyle.Bold) };
            txtBuscar = new TextBox { Location = new Point(315, 13), Width = 280 };
            txtBuscar.TextChanged += (s, e) => CargarClientes();

            var lblT = new Label { Text = "Tipo:", Location = new Point(615, 16), AutoSize = true, Font = new Font("Segoe UI", 9F, FontStyle.Bold) };
            cboTipoFiltro = new ComboBox { Location = new Point(655, 13), Width = 130, DropDownStyle = ComboBoxStyle.DropDownList };
            cboTipoFiltro.Items.AddRange(new object[] { "TODOS", "NATURAL", "JURIDICO" });
            cboTipoFiltro.SelectedIndex = 0;
            cboTipoFiltro.SelectedIndexChanged += (s, e) => CargarClientes();

            var btnRefrescar = new Button
            {
                Text = "Mostrar Todos",
                Location = new Point(805, 11),
                Size = new Size(125, 30),
                BackColor = Color.FromArgb(24, 65, 155),
                ForeColor = Color.White,
                FlatStyle = FlatStyle.Flat
            };
            btnRefrescar.FlatAppearance.BorderSize = 0;
            btnRefrescar.Click += (s, e) => { txtBuscar.Clear(); cboTipoFiltro.SelectedIndex = 0; CargarClientes(); };

            pnlBusqueda.Controls.AddRange(new Control[] { lblB, txtBuscar, lblT, cboTipoFiltro, btnRefrescar });

            // Panel derecho para registrar cliente
            var pnlRegistro = new Panel
            {
                Dock = DockStyle.Right,
                Width = 310,
                BackColor = Color.White,
                Padding = new Padding(15)
            };

            var lblRegTitle = new Label
            {
                Text = "Registrar Nuevo Cliente",
                Font = new Font("Segoe UI", 11F, FontStyle.Bold),
                ForeColor = Color.FromArgb(20, 45, 110),
                Location = new Point(15, 15),
                AutoSize = true
            };

            var lblTipoN = new Label { Text = "Tipo de Cliente:", Location = new Point(15, 50), AutoSize = true };
            cboTipoNuevo = new ComboBox { Location = new Point(15, 72), Width = 270, DropDownStyle = ComboBoxStyle.DropDownList };
            cboTipoNuevo.Items.AddRange(new object[] { "NATURAL", "JURIDICO" });
            cboTipoNuevo.SelectedIndex = 0;

            var lblDocN = new Label { Text = "DNI (8 dígitos) o RUC (11 dígitos):", Location = new Point(15, 108), AutoSize = true };
            txtDocNuevo = new TextBox { Location = new Point(15, 130), Width = 270 };

            var lblNomN = new Label { Text = "Nombres / Razón Social:", Location = new Point(15, 166), AutoSize = true };
            txtNombresNuevo = new TextBox { Location = new Point(15, 188), Width = 270 };

            var lblApeN = new Label { Text = "Apellidos / Representante Legal:", Location = new Point(15, 224), AutoSize = true };
            txtApellidosNuevo = new TextBox { Location = new Point(15, 246), Width = 270 };

            var lblTelN = new Label { Text = "Teléfono:", Location = new Point(15, 282), AutoSize = true };
            txtTelefonoNuevo = new TextBox { Location = new Point(15, 304), Width = 270 };

            var lblDirN = new Label { Text = "Dirección:", Location = new Point(15, 340), AutoSize = true };
            txtDireccionNuevo = new TextBox { Location = new Point(15, 362), Width = 270 };

            var btnGuardar = new Button
            {
                Text = "Guardar Cliente en BD",
                Location = new Point(15, 410),
                Size = new Size(270, 38),
                BackColor = Color.FromArgb(25, 135, 84),
                ForeColor = Color.White,
                Font = new Font("Segoe UI", 9.5F, FontStyle.Bold),
                FlatStyle = FlatStyle.Flat,
                Cursor = Cursors.Hand
            };
            btnGuardar.FlatAppearance.BorderSize = 0;
            btnGuardar.Click += BtnGuardar_Click;

            pnlRegistro.Controls.AddRange(new Control[]
            {
                lblRegTitle, lblTipoN, cboTipoNuevo, lblDocN, txtDocNuevo,
                lblNomN, txtNombresNuevo, lblApeN, txtApellidosNuevo,
                lblTelN, txtTelefonoNuevo, lblDirN, txtDireccionNuevo, btnGuardar
            });

            // Panel inferior para historial del cliente seleccionado
            var pnlHistorial = new Panel
            {
                Dock = DockStyle.Bottom,
                Height = 200,
                BackColor = Color.FromArgb(240, 244, 250),
                Padding = new Padding(10)
            };

            lblClienteSeleccionado = new Label
            {
                Text = "Seleccione un cliente de la tabla superior para ver sus cotizaciones, proyectos y pagos:",
                Dock = DockStyle.Top,
                Height = 28,
                Font = new Font("Segoe UI", 9.5F, FontStyle.Bold),
                ForeColor = Color.FromArgb(20, 45, 110)
            };

            dgvHistorial = new DataGridView
            {
                Dock = DockStyle.Fill,
                ReadOnly = true,
                AllowUserToAddRows = false,
                AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill,
                BackgroundColor = Color.White,
                RowHeadersVisible = false
            };

            pnlHistorial.Controls.Add(dgvHistorial);
            pnlHistorial.Controls.Add(lblClienteSeleccionado);

            // Grilla principal de clientes
            dgvClientes = new DataGridView
            {
                Dock = DockStyle.Fill,
                ReadOnly = true,
                AllowUserToAddRows = false,
                AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill,
                SelectionMode = DataGridViewSelectionMode.FullRowSelect,
                BackgroundColor = Color.White,
                RowHeadersVisible = false
            };
            dgvClientes.SelectionChanged += DgvClientes_SelectionChanged;

            Controls.Add(dgvClientes);
            Controls.Add(pnlHistorial);
            Controls.Add(pnlRegistro);
            Controls.Add(pnlBusqueda);
            Controls.Add(pnlTop);
        }

        private void CargarClientes()
        {
            try
            {
                var lista = _clienteService.Buscar(txtBuscar.Text, cboTipoFiltro.SelectedItem?.ToString() ?? "TODOS");
                dgvClientes.DataSource = lista.Select(c => new
                {
                    ID = c.IdCliente,
                    Tipo = c.TipoCliente,
                    Documento = c.Documento,
                    Cliente = c.NombreCompletoORazonSocial,
                    Telefono = c.Telefono ?? "-",
                    Direccion = c.Direccion ?? "-"
                }).ToList();
            }
            catch (Exception ex)
            {
                MessageBox.Show($"Error al cargar clientes:\n{ex.Message}", "Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void DgvClientes_SelectionChanged(object? sender, EventArgs e)
        {
            if (dgvClientes.CurrentRow == null) return;
            int idCliente = Convert.ToInt32(dgvClientes.CurrentRow.Cells["ID"].Value);
            string nombre = dgvClientes.CurrentRow.Cells["Cliente"].Value?.ToString() ?? "";
            lblClienteSeleccionado.Text = $"Historial comercial de: {nombre} (ID #{idCliente})";

            try
            {
                dgvHistorial.DataSource = _consultaService.ObtenerHistorialCliente(idCliente);
            }
            catch { }
        }

        private void BtnGuardar_Click(object? sender, EventArgs e)
        {
            try
            {
                string tipo = cboTipoNuevo.SelectedItem?.ToString() ?? "NATURAL";
                var nuevo = new Cliente
                {
                    TipoCliente = tipo,
                    Documento = txtDocNuevo.Text.Trim(),
                    Nombres = tipo == "NATURAL" ? txtNombresNuevo.Text.Trim().ToUpper() : null,
                    Apellidos = tipo == "NATURAL" ? txtApellidosNuevo.Text.Trim().ToUpper() : null,
                    RazonSocial = tipo == "JURIDICO" ? txtNombresNuevo.Text.Trim().ToUpper() : null,
                    RepresentanteLegal = tipo == "JURIDICO" ? txtApellidosNuevo.Text.Trim().ToUpper() : null,
                    Telefono = string.IsNullOrWhiteSpace(txtTelefonoNuevo.Text) ? null : txtTelefonoNuevo.Text.Trim(),
                    Direccion = string.IsNullOrWhiteSpace(txtDireccionNuevo.Text) ? null : txtDireccionNuevo.Text.Trim().ToUpper()
                };

                int id = _clienteService.Registrar(nuevo);
                MessageBox.Show($"Cliente registrado correctamente con ID #{id}.", "Éxito", MessageBoxButtons.OK, MessageBoxIcon.Information);

                txtDocNuevo.Clear();
                txtNombresNuevo.Clear();
                txtApellidosNuevo.Clear();
                txtTelefonoNuevo.Clear();
                txtDireccionNuevo.Clear();
                CargarClientes();
            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message, "Validación", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            }
        }
    }
}