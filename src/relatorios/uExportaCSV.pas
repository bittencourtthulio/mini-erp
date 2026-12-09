unit uExportaCSV;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB;

procedure ExportarCSV(const SQL, Arquivo: string);

implementation

uses
  uConexao, uConfig;

procedure ExportarCSV(const SQL, Arquivo: string);
var q: TSQLQuery; sl: TStringList; i: Integer; s: string;
begin
  sl := TStringList.Create;
  q := Consultar(SQL);
  try
    while not q.EOF do
    begin
      s := '';
      for i := 0 to q.FieldCount - 1 do
        s := s + q.Fields[i].AsString + ';';
      sl.Add(s);
      q.Next;
    end;
    sl.SaveToFile(PastaDados + Arquivo);
  finally
    q.Free;
    sl.Free;
  end;
end;

end.
