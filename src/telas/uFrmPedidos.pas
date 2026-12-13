unit uFrmPedidos;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmPedidos = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblResumo: TLabel;
    edtBusca: TEdit;
    lblDataInicial: TLabel;
    edtDataInicial: TEdit;
    lblDataFinal: TLabel;
    edtDataFinal: TEdit;
    btnBuscar: TPanel;
    grd: TStringGrid;
    lblItens: TLabel;
    grdItens: TStringGrid;
    pnlRodape: TPanel;
    btnCancelar: TPanel;
    btnVoltar: TPanel;
    procedure FormShow(Sender: TObject);
    procedure btnBuscarClick(Sender: TObject);
    procedure grdClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
    procedure btnVoltarClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  private
    FConsulta: string;
    procedure AtualizarPedidos;
  end;

var
  FrmPedidos: TFrmPedidos;

implementation

uses
  uConexao, uConsultaPedido, uFormatacao, uValidacao;

{$R *.lfm}

function LerData(Campo: TEdit; const Nome: string; out Valor: string): Boolean;
var
  S: string;
  Data: TDateTime;
begin
  Valor := '';
  S := Trim(Campo.Text);
  if S = '' then Exit(True);

  Result := Length(S) = 10;
  if Result then
    Result := (S[3] = '/') and (S[6] = '/') and (Length(SoDigitos(S)) = 8);
  if Result then
    Result := TryEncodeDate(StrToInt(Copy(S, 7, 4)), StrToInt(Copy(S, 4, 2)),
      StrToInt(Copy(S, 1, 2)), Data);
  if Result then
    Valor := DataSQL(Data)
  else
  begin
    ShowMessage(Nome + ' inválida. Use dd/mm/aaaa.');
    Campo.SetFocus;
    Campo.SelectAll;
  end;
end;

procedure TFrmPedidos.FormShow(Sender: TObject);
begin
  btnBuscarClick(nil);
end;

procedure TFrmPedidos.btnBuscarClick(Sender: TObject);
var
  Inicio, Fim: string;
begin
  if not LerData(edtDataInicial, 'Data inicial', Inicio) then Exit;
  if not LerData(edtDataFinal, 'Data final', Fim) then Exit;
  if (Fim <> '') and (Inicio > Fim) then
  begin
    ShowMessage('A data inicial não pode ser posterior à data final.');
    edtDataInicial.SetFocus;
    edtDataInicial.SelectAll;
    Exit;
  end;
  FConsulta := SQLPedidos(edtBusca.Text, Inicio, Fim);
  AtualizarPedidos;
end;

procedure TFrmPedidos.AtualizarPedidos;
begin
  PreencherGrade(grd, FConsulta);
  grdClick(nil);
end;

procedure TFrmPedidos.grdClick(Sender: TObject);
begin
  if grd.RowCount > 1 then
    PreencherGrade(grdItens, SQLItensPedido(StrToIntDef(grd.Cells[0, grd.Row], 0)))
  else
    grdItens.RowCount := 1;
end;

procedure TFrmPedidos.btnCancelarClick(Sender: TObject);
begin
  if grd.RowCount < 2 then Exit;
  if MessageDlg('Cancelar', 'Cancelar o pedido ' + grd.Cells[0, grd.Row] + '?', mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;
  CancelarPedido(StrToInt(grd.Cells[0, grd.Row]));
  AtualizarPedidos;
end;

procedure TFrmPedidos.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmPedidos.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  case Key of
    VK_ESCAPE:
      begin
        Key := 0;
        Close;
      end;
    VK_RETURN:
      begin
        Key := 0;
        if ActiveControl = btnCancelar then
          btnCancelarClick(nil)
        else if ActiveControl = btnVoltar then
          Close
        else
          btnBuscarClick(nil);
      end;
  end;
end;

end.
