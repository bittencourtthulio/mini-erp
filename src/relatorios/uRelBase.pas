unit uRelBase;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB;

// escreve o titulo e uma linha por registro da consulta, campos separados por ' | '
procedure ListarConsulta(Saida: TStrings; const Titulo, SQL: string);

implementation

uses
  uConexao;

procedure ListarConsulta(Saida: TStrings; const Titulo, SQL: string);
var
  q: TSQLQuery;
  i: Integer;
  Linha: string;
begin
  Saida.Add(Titulo);
  q := Consultar(SQL);
  try
    while not q.EOF do
    begin
      Linha := '';
      for i := 0 to q.FieldCount - 1 do
        Linha := Linha + q.Fields[i].AsString + ' | ';
      Saida.Add(Linha);
      q.Next;
    end;
  finally
    q.Free;
  end;
end;

end.
