using KSAFitnessApp.Models;
using MySqlConnector;

namespace KSAFitnessApp.Data;

public class AuthRepository : IAuthRepository
{
    public Rol? ObtenerRol(string usuario, string clave)
    {
        using var cn = Conexion.ParaLogin();
        cn.Open();

        using var cmd = new MySqlCommand("SELECT fn_rol_login(@u, @p)", cn);
        cmd.Parameters.AddWithValue("@u", usuario);
        cmd.Parameters.AddWithValue("@p", clave);

        object? r = cmd.ExecuteScalar();
        if (r == null || r == DBNull.Value) return null;

        return Enum.TryParse<Rol>(r.ToString(), out var rol) ? rol : null;
    }
}