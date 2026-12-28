using Amberline.Scripting.BuildingBlocks;
using static Amberline.Tests.BbM3;

namespace Amberline.Tests;

/// <summary>NOT RETAIL. The 3.12 rows (BbScriptOverrides.Line312.cs): each one finds its table or literal in the loaded script.</summary>
public static class Rows312Checks
{
    /// <summary>A 1.0.0.150 row whose table a 3.12 row replaces: the script holds the 3.12 value.</summary>
    internal static bool Replaced(BbScriptOverrides.Row row) => BbScriptOverridesLine.Rows312.Any(later =>
        later.Script == row.Script && later.Table == row.Table && (later.DestVar is null || later.DestVar == row.DestVar) &&
        later.Shipped.SequenceEqual(row.Shipped));

    private static bool Holds(BbValue? value, double[] numbers) => value switch
    {
        BbValue.Table table => table.Items.Count == numbers.Length &&
                               table.Items.Select((item, i) => item is BbValue.Number n && Math.Abs(n.Value - numbers[i]) < 1e-9).All(x => x),
        BbValue.Number number => numbers.Length == 1 && Math.Abs(number.Value - numbers[0]) < 1e-9,
        _ => false,
    };

    [Check("authored312.rows-replace-the-132-numbers")]
    public static void RowsReplaceThe132Numbers()
    {
        var rows = BbScriptOverridesLine.Rows312;
        TestAssert.True(rows.Length > 0, "the 3.12 rows");
        var missing = new List<string>();
        foreach (var row in rows)
        {
            var script = row.Script.StartsWith("CharScript", StringComparison.Ordinal) ? CharScript(row.Script["CharScript".Length..]) : Script(row.Script);
            var blocks = script.Walk().Select(item => item.Block).Where(block => row.DestVar is null || block.Text("DestVar") == row.DestVar);
            if (!blocks.Any(block => Holds(block.Param(row.Table), row.Wiki)))
                missing.Add($"{row.Script} {row.Table} {row.DestVar} {string.Join("/", row.Wiki)}");
        }
        TestAssert.True(missing.Count == 0, "rows without their value in the script: " + string.Join(" | ", missing));
    }
}
