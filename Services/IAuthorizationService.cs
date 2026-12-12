namespace KSAFitnessApp.Services;

public interface IAuthorizationService
{
    /// <summary>true si el rol actual está incluido en la lista (ej. "Administrador,Encargado").</summary>
    bool EstaPermitido(string? rolesPermitidos);

    /// <summary>Comprueba el permiso y, si se deniega, lo registra en el log.</summary>
    bool Autorizar(string? rolesPermitidos, string recurso);

    /// <summary>Recorre los controles del contenedor y habilita o deshabilita cada uno según su Tag.</summary>
    void AplicarFiltro(Control contenedor);
}