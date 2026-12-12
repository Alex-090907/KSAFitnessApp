using KSAFitnessApp.Models;

namespace KSAFitnessApp.Services;

public interface IAuthService
{
    /// <summary>Valida las credenciales. Devuelve la sesión o null, con el motivo en "mensaje".</summary>
    Sesion? IniciarSesion(string usuario, string clave, out string mensaje);
}