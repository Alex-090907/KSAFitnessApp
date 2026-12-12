using KSAFitnessApp.Models;

namespace KSAFitnessApp.Data;

public interface IAuthRepository
{
    /// <summary>Devuelve el rol si las credenciales son correctas; si no, null.</summary>
    Rol? ObtenerRol(string usuario, string clave);
}