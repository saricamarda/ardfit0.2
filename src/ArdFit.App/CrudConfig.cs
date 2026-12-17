namespace ArdFit;

public enum FieldKind
{
    Text,
    Multiline,
    Number,
    Money,
    Date,
    Time,
    Bool,
    Combo
}


public sealed class FieldDef
{
    public required string Column { get; init; }
    public required string Label { get; init; }
    public FieldKind Kind { get; init; } = FieldKind.Text;
    public bool Required { get; init; }
    public string[]? Items { get; init; }
    public string? ComboSp { get; init; }
    public string? ComboValue { get; init; }
    public string? ComboDisplay { get; init; }
    public decimal Min { get; init; }
    public decimal Max { get; init; } = 1_000_000m;
    public int Decimals { get; init; }
    public decimal Increment { get; init; } = 1m;
    public object? Default { get; init; }
    public bool DefaultToday { get; init; }
    public string? Placeholder { get; init; }
}


public sealed class CrudConfig
{
    public required string Title { get; init; }
    public required string EntityName { get; init; }
    public required string KeyColumn { get; init; }
    public required string ListSp { get; init; }
    public required string InsertSp { get; init; }
    public required string UpdateSp { get; init; }
    public required string DeleteSp { get; init; }
    public required FieldDef[] Fields { get; init; }
    public string SearchParameter { get; init; } = "@Arama";
    public string NewButtonText { get; init; } = "Yeni Kayıt";
    public string? DeletePrompt { get; init; }
    
    public string? SoftDeleteColumn { get; init; }
    public string? SoftDeleteMessage { get; init; }
    public Dictionary<string, string> Headers { get; init; } = new();
    public HashSet<string> HiddenColumns { get; init; } = new();
    
    public Dictionary<string, float> Weights { get; init; } = new();
}
