using KSAFitnessApp.Models;
using KSAFitnessApp.Services;

namespace KSAFitnessApp;

public partial class FrmSocios : Form
{
    private readonly ISocioService _servicio;
    private readonly IAuthorizationService _autorizacion;

    private int _idSeleccionado;   // 0 = socio nuevo
    private bool _cargando;

    public FrmSocios(ISocioService servicio, IAuthorizationService autorizacion)
    {
        InitializeComponent();
        _servicio = servicio;
        _autorizacion = autorizacion;
    }

    private void FrmSocios_Load(object? sender, EventArgs e)
    {
        _autorizacion.AplicarFiltro(this);   // deshabilita lo que el rol no puede usar
        CargarSocios(null);
        LimpiarCampos();
    }

    // ---------- Carga y búsqueda ----------

    private void CargarSocios(string? filtro)
    {
        try
        {
            _cargando = true;
            dgvSocios.DataSource = _servicio.Listar(filtro);
            ConfigurarColumnas();
            dgvSocios.ClearSelection();
        }
        catch (Exception ex)
        {
            Mensaje("No se pudo cargar la lista: " + ex.Message, true);
        }
        finally
        {
            _cargando = false;
        }
    }

    private void ConfigurarColumnas()
    {
        Encabezado("IdSocio", "ID", false);
        Encabezado("Cedula", "Cédula");
        Encabezado("Nombre", "Nombre");
        Encabezado("Apellido", "Apellido");
        Encabezado("Telefono", "Teléfono");
        Encabezado("Correo", "Correo");
        Encabezado("FechaRegistro", "Registro");

        if (dgvSocios.Columns["FechaRegistro"] is DataGridViewColumn fecha)
            fecha.DefaultCellStyle.Format = "dd/MM/yyyy";
    }

    private void Encabezado(string columna, string texto, bool visible = true)
    {
        if (dgvSocios.Columns[columna] is DataGridViewColumn c)
        {
            c.HeaderText = texto;
            c.Visible = visible;
        }
    }

    private void btnBuscar_Click(object? sender, EventArgs e)
    {
        CargarSocios(txtBuscar.Text);
        LimpiarCampos();
        Mensaje("", false);
    }

    private void txtBuscar_KeyDown(object? sender, KeyEventArgs e)
    {
        if (e.KeyCode == Keys.Enter)
        {
            e.SuppressKeyPress = true;
            btnBuscar_Click(sender, EventArgs.Empty);
        }
    }

    // ---------- Selección en la tabla ----------

    private void dgvSocios_SelectionChanged(object? sender, EventArgs e)
    {
        if (_cargando || dgvSocios.SelectedRows.Count == 0) return;

        if (dgvSocios.SelectedRows[0].DataBoundItem is Socio s)
        {
            _idSeleccionado = s.IdSocio;
            txtCedula.Text = s.Cedula;
            txtNombre.Text = s.Nombre;
            txtApellido.Text = s.Apellido;
            txtTelefono.Text = s.Telefono ?? "";
            txtCorreo.Text = s.Correo ?? "";
            Mensaje("", false);
        }
    }

    // ---------- Botones ----------

    private void btnNuevo_Click(object? sender, EventArgs e)
    {
        dgvSocios.ClearSelection();
        LimpiarCampos();
        Mensaje("", false);
        txtCedula.Focus();
    }

    private void btnGuardar_Click(object? sender, EventArgs e)
    {
        var socio = new Socio
        {
            IdSocio = _idSeleccionado,
            Cedula = txtCedula.Text,
            Nombre = txtNombre.Text,
            Apellido = txtApellido.Text,
            Telefono = txtTelefono.Text,
            Correo = txtCorreo.Text
        };

        bool esNuevo = _idSeleccionado == 0;
        string? error = _servicio.Guardar(socio);
        if (error != null)
        {
            Mensaje(error, true);
            return;
        }

        CargarSocios(txtBuscar.Text);
        LimpiarCampos();
        Mensaje(esNuevo ? "Socio registrado correctamente." : "Socio actualizado correctamente.", false);
        txtCedula.Focus();
    }

    private void btnEliminar_Click(object? sender, EventArgs e)
    {
        if (_idSeleccionado == 0)
        {
            Mensaje("Seleccione un socio de la tabla para eliminarlo.", true);
            return;
        }

        var respuesta = MessageBox.Show(
            $"¿Eliminar al socio {txtNombre.Text} {txtApellido.Text}?",
            "Confirmar eliminación", MessageBoxButtons.YesNo, MessageBoxIcon.Question);
        if (respuesta != DialogResult.Yes) return;

        string? error = _servicio.Eliminar(_idSeleccionado);
        if (error != null)
        {
            Mensaje(error, true);
            return;
        }

        CargarSocios(txtBuscar.Text);
        LimpiarCampos();
        Mensaje("Socio eliminado correctamente.", false);
    }

    private void btnCerrar_Click(object? sender, EventArgs e) => Close();

    // ---------- Ayudas ----------

    private void LimpiarCampos()
    {
        _idSeleccionado = 0;
        txtCedula.Clear();
        txtNombre.Clear();
        txtApellido.Clear();
        txtTelefono.Clear();
        txtCorreo.Clear();
    }

    private void Mensaje(string texto, bool esError)
    {
        lblMensaje.ForeColor = esError ? Color.Firebrick : Color.SeaGreen;
        lblMensaje.Text = texto;
    }
}