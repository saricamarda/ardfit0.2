using System.Data;
using Microsoft.Data.SqlClient;

namespace ArdFit;


public static class Db
{
    public static string ConnectionString { get; set; } = AppSettings.DefaultConnectionString;

    private static void EnsureProcedureName(string procedure)
    {
        if (string.IsNullOrWhiteSpace(procedure))
            throw new ArgumentException("Stored procedure adı boş olamaz.", nameof(procedure));

        foreach (var ch in procedure)
        {
            if (!(char.IsLetterOrDigit(ch) || ch == '_'))
                throw new InvalidOperationException(
                    "Güvenlik kuralı: yalnızca stored procedure çağrılabilir, serbest SQL çalıştırılamaz.");
        }
    }

    private static SqlCommand CreateCommand(SqlConnection connection, string procedure, SqlParameter[] parameters)
    {
        EnsureProcedureName(procedure);
        var cmd = new SqlCommand(procedure, connection)
        {
            CommandType = CommandType.StoredProcedure,
            CommandTimeout = 30
        };
        if (parameters.Length > 0)
            cmd.Parameters.AddRange(parameters);
        return cmd;
    }

    
    public static DataTable Query(string procedure, params SqlParameter[] parameters)
    {
        using var cn = new SqlConnection(ConnectionString);
        using var cmd = CreateCommand(cn, procedure, parameters);
        using var adapter = new SqlDataAdapter(cmd);
        var table = new DataTable();
        adapter.Fill(table);
        return table;
    }

    
    public static void Exec(string procedure, params SqlParameter[] parameters)
    {
        using var cn = new SqlConnection(ConnectionString);
        using var cmd = CreateCommand(cn, procedure, parameters);
        cn.Open();
        cmd.ExecuteNonQuery();
    }

    public static SqlParameter P(string name, object? value) =>
        new(name, value ?? DBNull.Value);
}
