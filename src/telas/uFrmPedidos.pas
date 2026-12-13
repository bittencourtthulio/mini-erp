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
    btnRepetir: TPanel;
    btnCSV: TPanel;
    btnVoltar: TPanel;
    procedure FormShow(Sender: TObject);
    procedure btnBuscarClick(Sender: TObject);
    procedure grdClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
    procedure btnRepetirClick(Sender: TObject);
    procedure btnCSVClick(Sender: TObject);
    procedure btnVoltarClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  private
    FConsulta: string;
    FPedidoOrigem: Integer;
    procedure PrepararRepeticao(Sender: TObject);
    procedure PedidoKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure AtualizarPedidos;
  end;

var
  FrmPedidos: TFrmPedidos;

implementation

uses
  uConexao, uConsultaPedido, uFormatacao, uValidacao, uCombos, uFrmPedido, uExportaCSV;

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

procedure TFrmPedidos.btnRepetirClick(Sender: TObject);
var
  AoMostrar: TNotifyEvent;
  AoTeclar: TKeyEvent;
begin
  if (grd.Row < 1) or (grd.Row >= grd.RowCount) then Exit;
  FPedidoOrigem := StrToIntDef(grd.Cells[0, grd.Row], 0);
  if FPedidoOrigem <= 0 then Exit;

  AoMostrar := FrmPedido.OnShow;
  AoTeclar := FrmPedido.OnKeyDown;
  try
    FrmPedido.OnShow := PrepararRepeticao;
    FrmPedido.OnKeyDown := PedidoKeyDown;
    FrmPedido.ShowModal;
  finally
    FrmPedido.OnShow := AoMostrar;
    FrmPedido.OnKeyDown := AoTeclar;
    FPedidoOrigem := 0;
  end;
  AtualizarPedidos;
end;

procedure TFrmPedidos.PrepararRepeticao(Sender: TObject);
var
  q: TSQLQuery;
begin
  // Primeiro inicializa os combos e a grade como em Novo pedido.
  FrmPedido.FormShow(Sender);
  q := Consultar(SQLRepetirPedido(FPedidoOrigem));
  try
    if q.EOF then Exit;
    SelecionarCombo(FrmPedido.cboCliente, q.FieldByName('cliente_id').AsInteger);
    while not q.EOF do
    begin
      SelecionarCombo(FrmPedido.cboProduto, q.FieldByName('produto_id').AsInteger);
      if (FrmPedido.cboCliente.ItemIndex < 0) or (FrmPedido.cboProduto.ItemIndex < 0) then
      begin
        FrmPedido.btnLimparClick(nil);
        ShowMessage('Não foi possível localizar o cliente ou produto do pedido.');
        Exit;
      end;
      FrmPedido.edtQtd.Text := FloatToStr(q.FieldByName('qtd').AsFloat);
      // A inclusão normal consulta o preço atual e recalcula os totais.
      FrmPedido.btnAddClick(FrmPedido.btnAdd);
      q.Next;
    end;
  finally
    q.Free;
    FrmPedido.edtQtd.Text := '1';
  end;
  FrmPedido.ActiveControl := FrmPedido.cboCliente;
end;

procedure TFrmPedidos.PedidoKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
  begin
    Key := 0;
    FrmPedido.Close;
  end
  else if Key = VK_RETURN then
  begin
    Key := 0;
    if FrmPedido.ActiveControl = FrmPedido.btnVoltar then FrmPedido.Close
    else if FrmPedido.ActiveControl = FrmPedido.btnLimpar then FrmPedido.btnLimparClick(nil)
    else if FrmPedido.ActiveControl = FrmPedido.btnNota then FrmPedido.btnNotaClick(nil)
    else if (FrmPedido.ActiveControl = FrmPedido.btnAdd) or
      (FrmPedido.ActiveControl = FrmPedido.edtQtd) or
      (FrmPedido.ActiveControl = FrmPedido.cboProduto) then FrmPedido.btnAddClick(nil)
    else if FrmPedido.btnFechar.Enabled then FrmPedido.btnFecharClick(nil);
  end
  else
    FrmPedido.FormKeyDown(Sender, Key, Shift);
end;

procedure TFrmPedidos.btnCSVClick(Sender: TObject);
const
  Arquivo = 'pedidos.csv';
begin
  try
    ExportarGradeCSV(grd, Arquivo);
  except
    on E: Exception do
    begin
      ShowMessage('Não foi possível salvar ' + Arquivo + '. ' + E.Message);
      Exit;
    end;
  end;
  ShowMessage('Arquivo salvo na pasta de dados: ' + Arquivo);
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
        else if ActiveControl = btnRepetir then
          btnRepetirClick(nil)
        else if ActiveControl = btnCSV then
          btnCSVClick(btnCSV)
        else if ActiveControl = btnVoltar then
          Close
        else
          btnBuscarClick(nil);
      end;
  end;
end;

end.
