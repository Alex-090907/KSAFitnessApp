namespace KSAFitnessApp.Models;

/// <summary>Usuario autenticado. Se crea al iniciar sesión y se pasa a los formularios.</summary>
public class Sesion
{
    public string Usuario { get; }
    public Rol Rol { get; }

    public Sesion(string usuario, Rol rol)
    {
        Usuario = usuario;
        Rol = rol;
    }
}