using KSAFitnessApp.Data;
using KSAFitnessApp.Models;
using KSAFitnessApp.Services;

namespace KSAFitnessApp;

public partial class FrmLogin : Form
{
    private readonly IAuthService _auth;
    private readonly ILogService _log;

    public FrmLogin()
    {
        InitializeComponent();
        _log = new FileLogService();
        _auth = new AuthService(new AuthRepository(), _log);
    }

    private void btnIngresar_Click(object sender, EventArgs e)
    {
        lblMensaje.Text = "";

        Sesion? sesion = _auth.IniciarSesion(txtUsuario.Text, txtClave.Text, out string mensaje);
        if (sesion == null)
        {
            lblMensaje.Text = mensaje;
            txtClave.Clear();
            txtClave.Focus();
            return;
        }

        var principal = new FrmPrincipal(sesion, _log);
        principal.FormClosed += (s, args) =>
        {
            if (principal.CerrarSesion)
            {
                // Volver al login para otro usuario
                txtUsuario.Clear();
                txtClave.Clear();
                lblMensaje.Text = "";
                Show();
                txtUsuario.Focus();
            }
            else
            {
                Close();   // cerró con la X: termina la aplicación
            }
        };

        Hide();
        principal.Show();
    }
}