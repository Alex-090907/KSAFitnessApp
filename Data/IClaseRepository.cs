using KSAFitnessApp.Models;

namespace KSAFitnessApp.Data;

public interface IClaseRepository
{
    List<Clase> Listar(string? filtro);
    void Insertar(Clase clase);
    void Actualizar(Clase clase);
    void Eliminar(int idClase);
}