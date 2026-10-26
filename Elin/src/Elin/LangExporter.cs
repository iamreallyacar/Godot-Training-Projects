using System.IO;
using NPOI;
using NPOI.SS.UserModel;
using NPOI.XSSF.UserModel;

public class LangExporter : EClass
{
	private static ISheet currentSheet;

	public static void Export()
	{
		//IL_0015: Unknown result type (might be due to invalid IL or missing references)
		//IL_001b: Expected Obj, but got Unknown
		string text = CorePath.packageCore + "Lang/Template/";
		string text2 = "sample.xlsx";
		XSSFWorkbook val = new XSSFWorkbook();
		currentSheet = val.CreateSheet("newSheet");
		using FileStream fileStream = new FileStream(text + text2, FileMode.Create);
		((POIXMLDocument)val).Write((Stream)fileStream);
	}

	public static ICell GetCell(int x, int y)
	{
		IRow val = currentSheet.GetRow(y) ?? currentSheet.CreateRow(y);
		return val.GetCell(x) ?? val.CreateCell(x);
	}

	public static void WriteCell(int x, int y, string value)
	{
		GetCell(x, y).SetCellValue(value);
	}

	public static void WriteCell(int x, int y, double value)
	{
		GetCell(x, y).SetCellValue(value);
	}
}
