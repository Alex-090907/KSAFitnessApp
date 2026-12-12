namespace KSAFitnessApp.Models;

public class Socio
{
    public int IdSocio { get; set; }
    public string Cedula { get; set; } = "";
    public string Nombre { get; set; } = "";
    public string Apellido { get; set; } = "";
    public string? Telefono { get; set; }
    public string? Correo { get; set; }
    public DateTime? FechaRegistro { get; set; }
}