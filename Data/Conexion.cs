using KSAFitnessApp.Models;
using MySqlConnector;

namespace KSAFitnessApp.Data;

/// <summary>
/// Cada rol de la aplicación usa su propio usuario de MySQL con permisos distintos.
/// Si el servidor está en otra computadora, cambie "localhost" por su IP.
/// </summary>
public static class Conexion
{
    private const string Servidor = "localhost";
    private const string Base = "ksa_gym";

    // Solo para el proyecto académico; en un sistema real irían en un archivo de configuración cifrado.
    private static string Cadena(string usuario, string clave) =>
        $"Server={Servidor};Port=3306;Database={Base};User ID={usuario};Password={clave};";

    /// <summary>Conexión para validar el inicio de sesión (cuenta de menor privilegio).</summary>
    public static MySqlConnection ParaLogin() =>
        new(Cadena("ksa_recepcion", "KsaRecep#2026"));

    /// <summary>Conexión según el rol del usuario autenticado.</summary>
    public static MySqlConnection ParaRol(Rol rol) => rol switch
    {
        Rol.Administrador => new(Cadena("ksa_admin", "KsaAdmin#2026")),
        Rol.Encargado => new(Cadena("ksa_recepcion", "KsaRecep#2026")),
        _ => new(Cadena("ksa_consulta", "KsaConsulta#2026"))
    };
}