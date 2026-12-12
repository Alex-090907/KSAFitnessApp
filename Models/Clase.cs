namespace KSAFitnessApp.Models;

public class Clase
{
    public int IdClase { get; set; }
    public string Nombre { get; set; } = "";
    public string? Instructor { get; set; }
    public DateTime Horario { get; set; }
    public int Cupo { get; set; }
}