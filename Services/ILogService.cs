namespace KSAFitnessApp.Services;

public interface ILogService
{
    void AccesoDenegado(string usuario, string rol, string recurso);
    void Info(string mensaje);
}