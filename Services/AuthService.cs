using KSAFitnessApp.Data;
using KSAFitnessApp.Models;

namespace KSAFitnessApp.Services;

public class AuthService : IAuthService
{
    private readonly IAuthRepository _repo;
    private readonly ILogService _log;

    public AuthService(IAuthRepository repo, ILogService log)
    {
        _repo = repo;
        _log = log;
    }

    public Sesion? IniciarSesion(string usuario, string clave, out string mensaje)
    {
        mensaje = "";

        if (string.IsNullOrWhiteSpace(usuario) || string.IsNullOrWhiteSpace(clave))
        {
            mensaje = "Ingrese usuario y contraseña.";
            return null;
        }

        try
        {
            Rol? rol = _repo.ObtenerRol(usuario.Trim(), clave);
            if (rol == null)
            {
                _log.AccesoDenegado(usuario.Trim(), "-", "Inicio de sesión: credenciales incorrectas");
                mensaje = "Usuario o contraseña incorrectos.";
                return null;
            }

            _log.Info($"Inicio de sesión correcto | usuario={usuario.Trim()} | rol={rol}");
            return new Sesion(usuario.Trim(), rol.Value);
        }
        catch (Exception ex)
        {
            mensaje = "No se pudo conectar con la base de datos: " + ex.Message;
            return null;
        }
    }
}