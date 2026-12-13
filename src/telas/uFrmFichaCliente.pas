unit uFrmFichaCliente;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, StdCtrls, ExtCtrls, Grids, LCLType;

type
  TFrmFichaCliente = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblResumo: TLabel;
    lblLimite: TLabel;
    lblAberto: TLabel;
    lblDisponivel: TLabel;
    grd: TStringGrid;
    pnlRodape: TPanel;
    lblAviso: TLabel;
    btnVoltar: TPanel;
    procedure FormShow(Sender: TObject);
    procedure btnVoltarClick(Sender: TObject);
    procedure BotaoEnter(Sender: TObject);
    procedure BotaoExit(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  public
    FId: Integer;
  end;

var
  FrmFichaCliente: TFrmFichaCliente;

implementation

uses
  uConexao, uFormatacao, uConsultaPedido;

{$R *.lfm}

procedure TFrmFichaCliente.FormShow(Sender: TObject);
var
  q: TSQLQuery;
  Limite, Aberto: Currency;
begin
  q := Consultar('select c.nome, c.limite, coalesce(sum(r.valor), 0) as aberto ' +
    'from clientes c left join pedidos p on p.cliente_id=c.id ' +
    'left join receber r on r.pedido_id=p.id and r.pago=0 ' +
    'where c.id=' + IntToStr(FId) + ' group by c.id, c.nome, c.limite');
  try
    lblResumo.Caption := IntToStr(FId) + ' - ' + q.FieldByName('nome').AsString;
    Limite := q.FieldByName('limite').AsFloat;
    Aberto := q.FieldByName('aberto').AsFloat;
  finally
    q.Free;
  end;
  lblLimite.Caption := 'Limite: ' + Dinheiro(Limite);
  lblAberto.Caption := 'Em aberto: ' + Dinheiro(Aberto);
  lblDisponivel.Caption := 'Limite disponível: ' + Dinheiro(Limite - Aberto);

  grd.FixedRows := 0;
  PreencherGrade(grd, SQLPedidosCliente(FId));
  if grd.RowCount = 1 then
    lblAviso.Caption := 'Nenhum pedido para este cliente.'
  else
  begin
    lblAviso.Caption := 'Pedidos do cliente';
    grd.Row := 1;
  end;
  ActiveControl := grd;
end;

procedure TFrmFichaCliente.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmFichaCliente.BotaoEnter(Sender: TObject);
begin
  TPanel(Sender).Color := $001ca6ea;
end;

procedure TFrmFichaCliente.BotaoExit(Sender: TObject);
begin
  TPanel(Sender).Color := $00eae7e1;
end;

procedure TFrmFichaCliente.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key in [VK_ESCAPE, VK_RETURN] then
  begin
    Key := 0;
    Close;
  end;
end;

end.
