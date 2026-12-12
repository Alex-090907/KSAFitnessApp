using KSAFitnessApp.Models;

namespace KSAFitnessApp.Data;

public interface ISocioRepository
{
    List<Socio> Listar(string? filtro);
    void Insertar(Socio socio);
    void Actualizar(Socio socio);
    void Eliminar(int idSocio);
}