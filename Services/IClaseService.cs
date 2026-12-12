using KSAFitnessApp.Models;

namespace KSAFitnessApp.Services;

public interface IClaseService
{
    List<Clase> Listar(string? filtro);

    /// <summary>Inserta o actualiza según IdClase. Devuelve null si salió bien, o el mensaje de error.</summary>
    string? Guardar(Clase clase);

    /// <summary>Devuelve null si salió bien, o el mensaje de error.</summary>
    string? Eliminar(int idClase);
}