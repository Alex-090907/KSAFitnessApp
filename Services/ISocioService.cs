using KSAFitnessApp.Models;

namespace KSAFitnessApp.Services;

public interface ISocioService
{
    List<Socio> Listar(string? filtro);

    /// <summary>Inserta o actualiza según IdSocio. Devuelve null si salió bien, o el mensaje de error.</summary>
    string? Guardar(Socio socio);

    /// <summary>Devuelve null si salió bien, o el mensaje de error.</summary>
    string? Eliminar(int idSocio);
}