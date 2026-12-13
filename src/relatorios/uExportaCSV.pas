unit uExportaCSV;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Grids;

procedure ExportarCSV(const SQL, Arquivo: string);
procedure ExportarGradeCSV(Grade: TStringGrid; const Arquivo: string);

implementation

uses
  uConexao, uConfig;

procedure ExportarCSV(const SQL, Arquivo: string);
var q: TSQLQuery; sl: TStringList; i: Integer; s: string;
begin
  sl := TStringList.Create;
  q := Consultar(SQL);
  while not q.EOF do
  begin
    s := '';
    for i := 0 to q.FieldCount - 1 do
      s := s + q.Fields[i].AsString + ';';
    sl.Add(s);
    q.Next;
  end;
  try
    sl.SaveToFile(PastaDados + Arquivo);
  except
  end;
  q.Free;
  sl.Free;
end;

procedure ExportarGradeCSV(Grade: TStringGrid; const Arquivo: string);
var
  Linhas: TStringList;
  Linha, Coluna: Integer;
  Registro: string;
begin
  Linhas := TStringList.Create;
  try
    for Linha := 0 to Grade.RowCount - 1 do
    begin
      Registro := '';
      for Coluna := 0 to Grade.ColCount - 1 do
      begin
        if Coluna > 0 then Registro := Registro + ';';
        Registro := Registro + AnsiQuotedStr(Grade.Cells[Coluna, Linha], '"');
      end;
      Linhas.Add(Registro);
    end;
    Linhas.SaveToFile(PastaDados + Arquivo);
  finally
    Linhas.Free;
  end;
end;

end.
