using KSAFitnessApp.Models;
using MySqlConnector;

namespace KSAFitnessApp.Data;

/// <summary>Único lugar que ejecuta SQL sobre la tabla socios. Usa la conexión del rol actual.</summary>
public class SocioRepository : ISocioRepository
{
    private readonly Rol _rol;

    public SocioRepository(Rol rol)
    {
        _rol = rol;
    }

    public List<Socio> Listar(string? filtro)
    {
        var lista = new List<Socio>();
        string? f = string.IsNullOrWhiteSpace(filtro) ? null : filtro.Trim();

        using var cn = Conexion.ParaRol(_rol);
        cn.Open();

        const string sql = @"SELECT id_socio, cedula, nombre, apellido, telefono, correo, fecha_registro
                             FROM socios
                             WHERE @f IS NULL OR cedula LIKE @like OR nombre LIKE @like OR apellido LIKE @like
                             ORDER BY apellido, nombre";

        using var cmd = new MySqlCommand(sql, cn);
        cmd.Parameters.AddWithValue("@f", (object?)f ?? DBNull.Value);
        cmd.Parameters.AddWithValue("@like", "%" + f + "%");

        using var rd = cmd.ExecuteReader();
        int oId = rd.GetOrdinal("id_socio");
        int oCed = rd.GetOrdinal("cedula");
        int oNom = rd.GetOrdinal("nombre");
        int oApe = rd.GetOrdinal("apellido");
        int oTel = rd.GetOrdinal("telefono");
        int oCor = rd.GetOrdinal("correo");
        int oFec = rd.GetOrdinal("fecha_registro");

        while (rd.Read())
        {
            lista.Add(new Socio
            {
                IdSocio = rd.GetInt32(oId),
                Cedula = rd.GetString(oCed),
                Nombre = rd.GetString(oNom),
                Apellido = rd.GetString(oApe),
                Telefono = rd.IsDBNull(oTel) ? null : rd.GetString(oTel),
                Correo = rd.IsDBNull(oCor) ? null : rd.GetString(oCor),
                FechaRegistro = rd.IsDBNull(oFec) ? null : rd.GetDateTime(oFec)
            });
        }
        return lista;
    }

    public void Insertar(Socio s)
    {
        using var cn = Conexion.ParaRol(_rol);
        cn.Open();

        const string sql = @"INSERT INTO socios (cedula, nombre, apellido, telefono, correo, fecha_registro)
                             VALUES (@ced, @nom, @ape, @tel, @cor, CURDATE())";

        using var cmd = new MySqlCommand(sql, cn);
        Parametros(cmd, s);
        cmd.ExecuteNonQuery();
    }

    public void Actualizar(Socio s)
    {
        using var cn = Conexion.ParaRol(_rol);
        cn.Open();

        const string sql = @"UPDATE socios
                             SET cedula = @ced, nombre = @nom, apellido = @ape, telefono = @tel, correo = @cor
                             WHERE id_socio = @id";

        using var cmd = new MySqlCommand(sql, cn);
        Parametros(cmd, s);
        cmd.Parameters.AddWithValue("@id", s.IdSocio);
        cmd.ExecuteNonQuery();
    }

    public void Eliminar(int idSocio)
    {
        using var cn = Conexion.ParaRol(_rol);
        cn.Open();

        using var cmd = new MySqlCommand("DELETE FROM socios WHERE id_socio = @id", cn);
        cmd.Parameters.AddWithValue("@id", idSocio);
        cmd.ExecuteNonQuery();
    }

    private static void Parametros(MySqlCommand cmd, Socio s)
    {
        cmd.Parameters.AddWithValue("@ced", s.Cedula);
        cmd.Parameters.AddWithValue("@nom", s.Nombre);
        cmd.Parameters.AddWithValue("@ape", s.Apellido);
        cmd.Parameters.AddWithValue("@tel", Opcional(s.Telefono));
        cmd.Parameters.AddWithValue("@cor", Opcional(s.Correo));
    }

    private static object Opcional(string? texto) =>
        string.IsNullOrWhiteSpace(texto) ? DBNull.Value : texto.Trim();
}