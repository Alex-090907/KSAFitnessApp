using KSAFitnessApp.Models;
using MySqlConnector;

namespace KSAFitnessApp.Data;

/// <summary>Único lugar que ejecuta SQL sobre la tabla clases. Usa la conexión del rol actual.</summary>
public class ClaseRepository : IClaseRepository
{
    private readonly Rol _rol;

    public ClaseRepository(Rol rol)
    {
        _rol = rol;
    }

    public List<Clase> Listar(string? filtro)
    {
        var lista = new List<Clase>();
        string? f = string.IsNullOrWhiteSpace(filtro) ? null : filtro.Trim();

        using var cn = Conexion.ParaRol(_rol);
        cn.Open();

        const string sql = @"SELECT id_clase, nombre, instructor, horario, cupo
                             FROM clases
                             WHERE @f IS NULL OR nombre LIKE @like OR instructor LIKE @like
                             ORDER BY horario DESC";

        using var cmd = new MySqlCommand(sql, cn);
        cmd.Parameters.AddWithValue("@f", (object?)f ?? DBNull.Value);
        cmd.Parameters.AddWithValue("@like", "%" + f + "%");

        using var rd = cmd.ExecuteReader();
        int oId = rd.GetOrdinal("id_clase");
        int oNom = rd.GetOrdinal("nombre");
        int oIns = rd.GetOrdinal("instructor");
        int oHor = rd.GetOrdinal("horario");
        int oCup = rd.GetOrdinal("cupo");

        while (rd.Read())
        {
            lista.Add(new Clase
            {
                IdClase = rd.GetInt32(oId),
                Nombre = rd.GetString(oNom),
                Instructor = rd.IsDBNull(oIns) ? null : rd.GetString(oIns),
                Horario = rd.GetDateTime(oHor),
                Cupo = rd.GetInt32(oCup)
            });
        }
        return lista;
    }

    public void Insertar(Clase c)
    {
        using var cn = Conexion.ParaRol(_rol);
        cn.Open();

        const string sql = @"INSERT INTO clases (nombre, instructor, horario, cupo)
                             VALUES (@nom, @ins, @hor, @cupo)";

        using var cmd = new MySqlCommand(sql, cn);
        Parametros(cmd, c);
        cmd.ExecuteNonQuery();
    }

    public void Actualizar(Clase c)
    {
        using var cn = Conexion.ParaRol(_rol);
        cn.Open();

        const string sql = @"UPDATE clases
                             SET nombre = @nom, instructor = @ins, horario = @hor, cupo = @cupo
                             WHERE id_clase = @id";

        using var cmd = new MySqlCommand(sql, cn);
        Parametros(cmd, c);
        cmd.Parameters.AddWithValue("@id", c.IdClase);
        cmd.ExecuteNonQuery();
    }

    public void Eliminar(int idClase)
    {
        using var cn = Conexion.ParaRol(_rol);
        cn.Open();

        using var cmd = new MySqlCommand("DELETE FROM clases WHERE id_clase = @id", cn);
        cmd.Parameters.AddWithValue("@id", idClase);
        cmd.ExecuteNonQuery();
    }

    private static void Parametros(MySqlCommand cmd, Clase c)
    {
        cmd.Parameters.AddWithValue("@nom", c.Nombre);
        cmd.Parameters.AddWithValue("@ins", string.IsNullOrWhiteSpace(c.Instructor) ? DBNull.Value : c.Instructor.Trim());
        cmd.Parameters.AddWithValue("@hor", c.Horario);
        cmd.Parameters.AddWithValue("@cupo", c.Cupo);
    }
}