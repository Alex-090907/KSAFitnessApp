using KSAFitnessApp.Models;
using KSAFitnessApp.Services;

namespace KSAFitnessApp;

public partial class FrmClases : Form
{
    private readonly IClaseService _servicio;
    private readonly IAuthorizationService _autorizacion;

    private int _idSeleccionado;   // 0 = clase nueva
    private bool _cargando;

    public FrmClases(IClaseService servicio, IAuthorizationService autorizacion)
    {
        InitializeComponent();
        _servicio = servicio;
        _autorizacion = autorizacion;
    }

    private void FrmClases_Load(object? sender, EventArgs e)
    {
        _autorizacion.AplicarFiltro(this);   // deshabilita lo que el rol no puede usar
        CargarClases(null);
        LimpiarCampos();
    }

    // ---------- Carga y búsqueda ----------

    private void CargarClases(string? filtro)
    {
        try
        {
            _cargando = true;
            dgvClases.DataSource = _servicio.Listar(filtro);
            ConfigurarColumnas();
            dgvClases.ClearSelection();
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
        Encabezado("IdClase", "ID", false);
        Encabezado("Nombre", "Clase");
        Encabezado("Instructor", "Instructor");
        Encabezado("Horario", "Fecha y hora");
        Encabezado("Cupo", "Cupo");

        if (dgvClases.Columns["Horario"] is DataGridViewColumn horario)
            horario.DefaultCellStyle.Format = "dd/MM/yyyy HH:mm";
    }

    private void Encabezado(string columna, string texto, bool visible = true)
    {
        if (dgvClases.Columns[columna] is DataGridViewColumn c)
        {
            c.HeaderText = texto;
            c.Visible = visible;
        }
    }

    private void btnBuscar_Click(object? sender, EventArgs e)
    {
        CargarClases(txtBuscar.Text);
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

    private void dgvClases_SelectionChanged(object? sender, EventArgs e)
    {
        if (_cargando || dgvClases.SelectedRows.Count == 0) return;

        if (dgvClases.SelectedRows[0].DataBoundItem is Clase c)
        {
            _idSeleccionado = c.IdClase;
            txtNombre.Text = c.Nombre;
            txtInstructor.Text = c.Instructor ?? "";
            dtpHorario.Value = c.Horario;
            nudCupo.Value = Math.Clamp(c.Cupo, (int)nudCupo.Minimum, (int)nudCupo.Maximum);
            Mensaje("", false);
        }
    }

    // ---------- Botones ----------

    private void btnNuevo_Click(object? sender, EventArgs e)
    {
        dgvClases.ClearSelection();
        LimpiarCampos();
        Mensaje("", false);
        txtNombre.Focus();
    }

    private void btnGuardar_Click(object? sender, EventArgs e)
    {
        DateTime v = dtpHorario.Value;
        var clase = new Clase
        {
            IdClase = _idSeleccionado,
            Nombre = txtNombre.Text,
            Instructor = txtInstructor.Text,
            Horario = new DateTime(v.Year, v.Month, v.Day, v.Hour, v.Minute, 0),
            Cupo = (int)nudCupo.Value
        };

        bool esNueva = _idSeleccionado == 0;
        string? error = _servicio.Guardar(clase);
        if (error != null)
        {
            Mensaje(error, true);
            return;
        }

        CargarClases(txtBuscar.Text);
        LimpiarCampos();
        Mensaje(esNueva ? "Clase registrada correctamente." : "Clase actualizada correctamente.", false);
        txtNombre.Focus();
    }

    private void btnEliminar_Click(object? sender, EventArgs e)
    {
        if (_idSeleccionado == 0)
        {
            Mensaje("Seleccione una clase de la tabla para eliminarla.", true);
            return;
        }

        var respuesta = MessageBox.Show(
            $"¿Eliminar la clase \"{txtNombre.Text}\"?",
            "Confirmar eliminación", MessageBoxButtons.YesNo, MessageBoxIcon.Question);
        if (respuesta != DialogResult.Yes) return;

        string? error = _servicio.Eliminar(_idSeleccionado);
        if (error != null)
        {
            Mensaje(error, true);
            return;
        }

        CargarClases(txtBuscar.Text);
        LimpiarCampos();
        Mensaje("Clase eliminada correctamente.", false);
    }

    private void btnCerrar_Click(object? sender, EventArgs e) => Close();

    // ---------- Ayudas ----------

    private void LimpiarCampos()
    {
        _idSeleccionado = 0;
        txtNombre.Clear();
        txtInstructor.Clear();
        dtpHorario.Value = DateTime.Today.AddDays(1).AddHours(7);   // mañana a las 7:00
        nudCupo.Value = 10;
    }

    private void Mensaje(string texto, bool esError)
    {
        lblMensaje.ForeColor = esError ? Color.Firebrick : Color.SeaGreen;
        lblMensaje.Text = texto;
    }
}