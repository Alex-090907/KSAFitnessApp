using KSAFitnessApp.Data;
using KSAFitnessApp.Models;
using KSAFitnessApp.Services;

namespace KSAFitnessApp;

public partial class FrmPrincipal : Form
{
    private readonly Sesion _sesion;
    private readonly IAuthorizationService _autorizacion;

    /// <summary>true si el usuario pulsó "Cerrar sesión" (vuelve al login).</summary>
    public bool CerrarSesion { get; private set; }

    public FrmPrincipal(Sesion sesion, ILogService log)
    {
        InitializeComponent();
        _sesion = sesion;
        _autorizacion = new AuthorizationService(sesion, log);
    }

    private void FrmPrincipal_Load(object? sender, EventArgs e)
    {
        lblUsuarioRol.Text = $"Usuario: {_sesion.Usuario}   |   Rol: {_sesion.Rol}";

        // Habilita o deshabilita los módulos según el rol (lee el Tag de cada control)
        _autorizacion.AplicarFiltro(this);
    }

    private void Modulo_Click(object? sender, EventArgs e)
    {
        if (sender is not Button boton) return;

        // Doble comprobación: aunque el botón esté habilitado, se vuelve a validar el permiso
        if (!_autorizacion.Autorizar(boton.Tag as string, $"Módulo {boton.Text}"))
        {
            MessageBox.Show("No tiene permiso para acceder a este módulo.",
                "Acceso denegado", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            return;
        }

        switch (boton.Name)
        {
            case nameof(btnSocios):
                var servicioSocios = new SocioService(new SocioRepository(_sesion.Rol), _autorizacion);
                using (var frm = new FrmSocios(servicioSocios, _autorizacion))
                    frm.ShowDialog(this);
                break;

            case nameof(btnClases):
                var servicioClases = new ClaseService(new ClaseRepository(_sesion.Rol), _autorizacion);
                using (var frm = new FrmClases(servicioClases, _autorizacion))
                    frm.ShowDialog(this);
                break;

            default:
                MessageBox.Show($"Módulo {boton.Text}: en desarrollo.", "KSA Fitness App");
                break;
        }
    }

    private void btnCerrarSesion_Click(object? sender, EventArgs e)
    {
        CerrarSesion = true;
        Close();
    }
}