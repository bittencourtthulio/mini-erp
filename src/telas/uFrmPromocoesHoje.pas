unit uFrmPromocoesHoje;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, Forms, Controls, StdCtrls, ExtCtrls, Grids, LCLType;

type
  TFrmPromocoesHoje = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblResumo: TLabel;
    lblPromocoes: TLabel;
    grdPromocoes: TStringGrid;
    lblCupons: TLabel;
    grdCupons: TStringGrid;
    pnlRodape: TPanel;
    btnVoltar: TPanel;
    procedure FormShow(Sender: TObject);
    procedure btnVoltarClick(Sender: TObject);
    procedure BotaoEnter(Sender: TObject);
    procedure BotaoExit(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

var
  FrmPromocoesHoje: TFrmPromocoesHoje;

implementation

uses
  uConexao, uFormatacao;

{$R *.lfm}

procedure TFrmPromocoesHoje.FormShow(Sender: TObject);
var
  Hoje: TDateTime;
  DataFiltro: string;
begin
  Hoje := Date;
  DataFiltro := QuotedStr(DataSQL(Hoje));
  lblResumo.Caption := FormatDateTime('dd/mm/yyyy', Hoje);

  grdPromocoes.FixedRows := 0;
  PreencherGrade(grdPromocoes,
    'select c.nome as "Nome", p.nome as "Produto", c.desconto as "Desconto %", ' +
    'c.inicio as "Início", c.fim as "Fim" from campanhas c ' +
    'left join produtos p on p.id=c.produto_id where ' + DataFiltro +
    ' between c.inicio and c.fim order by c.fim, c.nome');
  grdCupons.FixedRows := 0;
  PreencherGrade(grdCupons,
    'select nome as "Código", desconto as "Desconto %", validade as "Validade" ' +
    'from cupons where validade >= ' + DataFiltro + ' order by validade, nome');

  lblPromocoes.Caption := 'Promoções';
  lblCupons.Caption := 'Cupons';
  if grdPromocoes.RowCount = 1 then
    lblPromocoes.Caption := 'Nenhuma promoção vigente hoje.'
  else
    grdPromocoes.Row := 1;
  if grdCupons.RowCount = 1 then
    lblCupons.Caption := 'Nenhum cupom válido hoje.'
  else
    grdCupons.Row := 1;

  if grdPromocoes.RowCount > 1 then
    ActiveControl := grdPromocoes
  else if grdCupons.RowCount > 1 then
    ActiveControl := grdCupons
  else
    ActiveControl := btnVoltar;
end;

procedure TFrmPromocoesHoje.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmPromocoesHoje.BotaoEnter(Sender: TObject);
begin
  TPanel(Sender).Color := $001ca6ea;
end;

procedure TFrmPromocoesHoje.BotaoExit(Sender: TObject);
begin
  TPanel(Sender).Color := $00eae7e1;
end;

procedure TFrmPromocoesHoje.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key in [VK_ESCAPE, VK_RETURN] then
  begin
    Key := 0;
    Close;
  end;
end;

end.
