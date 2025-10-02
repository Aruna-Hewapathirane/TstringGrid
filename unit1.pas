unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, Grids, StdCtrls;

type

  { TForm1 }

  TForm1 = class(TForm)
    ButtonAddColumn: TButton;
    StringGrid1: TStringGrid;
    CheckBoxAutoResize: TCheckBox;
    procedure ButtonAddColumnClick(Sender: TObject);
    procedure ButtonRemoveColumnClick(Sender: TObject);
    procedure CheckBoxAutoResizeChange(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormResize(Sender: TObject);
  private
    ButtonRemoveColumn: TButton;
    FOriginalColWidths: array of Integer; // store original widths
    procedure ResizeGridColumns;
    procedure RestoreOriginalColumnWidths;
    procedure FillRandomNames(ColumnIndex: Integer);
  public

  end;

var
  Form1: TForm1;

implementation

{$R *.lfm}

uses
  Math; // for Random

{-------------------- FormCreate --------------------}
procedure TForm1.FormCreate(Sender: TObject);
var
  i: Integer;
begin
  Randomize; // initialize random generator

  // Setup grid
  StringGrid1.DefaultColWidth := 80;
  StringGrid1.RowCount := 15;   // header + 4 data rows
  StringGrid1.ColCount := 2;   // initial columns
  StringGrid1.FixedCols := 0;
  StringGrid1.Options := StringGrid1.Options + [goColSizing];

  // Set headers
  StringGrid1.Cells[0,0] := 'Column 1';
  StringGrid1.Cells[1,0] := 'Column 2';

  // Fill random names for initial columns
  FillRandomNames(0);
  FillRandomNames(1);

  // Store original widths
  SetLength(FOriginalColWidths, StringGrid1.ColCount);
  for i := 0 to StringGrid1.ColCount-1 do
    FOriginalColWidths[i] := StringGrid1.ColWidths[i];

  // Setup Remove Column button dynamically
  ButtonRemoveColumn := TButton.Create(Self);
  ButtonRemoveColumn.Parent := Self;
  ButtonRemoveColumn.Caption := 'Remove Column';
  ButtonRemoveColumn.Left := ButtonAddColumn.Left + ButtonAddColumn.Width + 10;
  ButtonRemoveColumn.Top := ButtonAddColumn.Top;
  ButtonRemoveColumn.Width := ButtonAddColumn.Width;
  ButtonRemoveColumn.Height := ButtonAddColumn.Height;
  ButtonRemoveColumn.OnClick := @ButtonRemoveColumnClick;

  // Setup checkbox for auto-resize
  CheckBoxAutoResize := TCheckBox.Create(Self);
  CheckBoxAutoResize.Parent := Self;
  CheckBoxAutoResize.Caption := 'Auto Resize Columns';
  CheckBoxAutoResize.Left := ButtonRemoveColumn.Left + ButtonRemoveColumn.Width + 10;
  CheckBoxAutoResize.Top := ButtonRemoveColumn.Top;
  CheckBoxAutoResize.OnChange := @CheckBoxAutoResizeChange;
end;

{-------------------- Add Column --------------------}
procedure TForm1.ButtonAddColumnClick(Sender: TObject);
var
  NewCol: Integer;
begin
  NewCol := StringGrid1.ColCount;
  StringGrid1.ColCount := NewCol + 1;

  // Set header
  StringGrid1.Cells[NewCol,0] := 'Column ' + IntToStr(NewCol + 1);

  // Fill random names
  FillRandomNames(NewCol);

  // Add default original width for new column
  SetLength(FOriginalColWidths, StringGrid1.ColCount);
  FOriginalColWidths[NewCol] := 100;

  if CheckBoxAutoResize.Checked then
    ResizeGridColumns;
end;

{-------------------- Remove Column --------------------}
procedure TForm1.ButtonRemoveColumnClick(Sender: TObject);
begin
  if StringGrid1.ColCount > 1 then
  begin
    StringGrid1.ColCount := StringGrid1.ColCount -1;
    SetLength(FOriginalColWidths, StringGrid1.ColCount); // remove last width
    if CheckBoxAutoResize.Checked then
      ResizeGridColumns;
  end
  else
    ShowMessage('Cannot remove all columns.');
end;

{-------------------- Auto Resize Checkbox --------------------}
procedure TForm1.CheckBoxAutoResizeChange(Sender: TObject);
begin
  if CheckBoxAutoResize.Checked then
    ResizeGridColumns
  else
    RestoreOriginalColumnWidths;
end;

{-------------------- Form Resize --------------------}
procedure TForm1.FormResize(Sender: TObject);
begin
  if CheckBoxAutoResize.Checked then
    ResizeGridColumns;
end;

{-------------------- Resize Columns to Fit Grid --------------------}
procedure TForm1.ResizeGridColumns;
var
  i, ColWidth: Integer;
begin
  if StringGrid1.ColCount = 0 then Exit;

  ColWidth := StringGrid1.ClientWidth div StringGrid1.ColCount;
  for i := 0 to StringGrid1.ColCount-1 do
    StringGrid1.ColWidths[i] := ColWidth;
end;

{-------------------- Restore Original Column Widths --------------------}
procedure TForm1.RestoreOriginalColumnWidths;
var
  i, n: Integer;
begin
  n := Length(FOriginalColWidths);
  for i := 0 to n-1 do
    if i < StringGrid1.ColCount then
      StringGrid1.ColWidths[i] := FOriginalColWidths[i];
end;

{-------------------- Fill Column With Random Names --------------------}
procedure TForm1.FillRandomNames(ColumnIndex: Integer);
const
  Names: array[0..70] of string = (
  'Joanna From IRC ', 'Lazarus IDE', 'Aruna Hewapathirane', 'Stanrifkin', 'Comrad', 'Moody', 'fpk',
  'nedko', 'Isabella', 'Jonathan', 'EdFletcher', 'hinst', 'bbrtj', 'comrad', 'Solak_', 'nielsAD',
  'kruk', 'TonyStone', 'neoncortex', 'HyperKoos', 'nedko', 'paule32', 'genera', 'myrkraverk_', 'Afterglow',
  'leonardus', 'gerard42', 'psydroid', 'JanC', 'chromas', 'hygo', 'vancz', 'pmobot', 'joast',
  'pabs3', 'JulaDDR', 'The_Blode', 'tetsuo-cpp', 'cp-', 'rosseaux', 'GreaseMonkey', 'M-M_Exp_in_Low_O', 'artmdl',
  'koo5', 'nickysn', 'luca0N', 'beastie', 'bedah', 'fifr', '[Batch]', 'aruns', 'JimBuntu', '[PasLogBot]',
  'Guest6455', 'skrzyp2', 'sugarbee1', 'buddhist', 'Moody', 'eloy_', 'KOTP', 'jns', 'void09_', 'inky', 'pinaraf',
  'prg', 'JohnnyD', 'julienxx', '[PasBotTesting]', 'rushfan', 'henesy', 'fpk'
);
var
  i, row: Integer;
  NameLength: Integer;
  LongName: string;
begin
  for row := 1 to StringGrid1.RowCount-1 do
  begin
    // pick random name
    LongName := Names[Random(Length(Names))];

    // sometimes make it longer than usual
    if Random < 0.5 then
      LongName := LongName + IntToStr(Random(1000));

    StringGrid1.Cells[ColumnIndex,row] := LongName;
  end;
end;

end.

