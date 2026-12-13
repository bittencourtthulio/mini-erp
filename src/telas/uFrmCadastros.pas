unit uFrmCadastros;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmCadastros = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblResumo: TLabel;
    btnVendedor: TPanel;
    btnTransportadora: TPanel;
    btnCategoria: TPanel;
    btnMarca: TPanel;
    btnUnidadeMedida: TPanel;
    btnFormaPagamento: TPanel;
    btnCondicaoPagamento: TPanel;
    btnCidade: TPanel;
    btnBanco: TPanel;
    btnLoja: TPanel;
    btnPontoCaixa: TPanel;
    btnFuncionario: TPanel;
    btnCentroCusto: TPanel;
    btnCampanha: TPanel;
    btnCupom: TPanel;
    btnTabelaPreco: TPanel;
    btnMotivoDevolucao: TPanel;
    btnSituacaoCaixas: TPanel;
    pnlRodape: TPanel;
    btnVoltar: TPanel;
    procedure FormShow(Sender: TObject);
    procedure btnVendedorClick(Sender: TObject);
    procedure btnTransportadoraClick(Sender: TObject);
    procedure btnCategoriaClick(Sender: TObject);
    procedure btnMarcaClick(Sender: TObject);
    procedure btnUnidadeMedidaClick(Sender: TObject);
    procedure btnFormaPagamentoClick(Sender: TObject);
    procedure btnCondicaoPagamentoClick(Sender: TObject);
    procedure btnCidadeClick(Sender: TObject);
    procedure btnBancoClick(Sender: TObject);
    procedure btnLojaClick(Sender: TObject);
    procedure btnPontoCaixaClick(Sender: TObject);
    procedure btnFuncionarioClick(Sender: TObject);
    procedure btnCentroCustoClick(Sender: TObject);
    procedure btnCampanhaClick(Sender: TObject);
    procedure btnCupomClick(Sender: TObject);
    procedure btnTabelaPrecoClick(Sender: TObject);
    procedure btnMotivoDevolucaoClick(Sender: TObject);
    procedure btnSituacaoCaixasClick(Sender: TObject);
    procedure btnSituacaoCaixasEnter(Sender: TObject);
    procedure btnSituacaoCaixasExit(Sender: TObject);
    procedure btnVoltarClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

var
  FrmCadastros: TFrmCadastros;

implementation

uses
  uFrmVendedor, uFrmTransportadora, uFrmCategoria, uFrmMarca, uFrmUnidadeMedida, uFrmFormaPagamento, uFrmCondicaoPagamento, uFrmCidade, uFrmBanco, uFrmLoja, uFrmPontoCaixa, uFrmFuncionario, uFrmCentroCusto, uFrmCampanha, uFrmCupom, uFrmTabelaPreco, uFrmMotivoDevolucao, uFrmSituacaoCaixas;

{$R *.lfm}

procedure TFrmCadastros.FormShow(Sender: TObject);
begin
end;

procedure TFrmCadastros.btnVendedorClick(Sender: TObject);
begin
  FrmVendedor.ShowModal;
end;

procedure TFrmCadastros.btnTransportadoraClick(Sender: TObject);
begin
  FrmTransportadora.ShowModal;
end;

procedure TFrmCadastros.btnCategoriaClick(Sender: TObject);
begin
  FrmCategoria.ShowModal;
end;

procedure TFrmCadastros.btnMarcaClick(Sender: TObject);
begin
  FrmMarca.ShowModal;
end;

procedure TFrmCadastros.btnUnidadeMedidaClick(Sender: TObject);
begin
  FrmUnidadeMedida.ShowModal;
end;

procedure TFrmCadastros.btnFormaPagamentoClick(Sender: TObject);
begin
  FrmFormaPagamento.ShowModal;
end;

procedure TFrmCadastros.btnCondicaoPagamentoClick(Sender: TObject);
begin
  FrmCondicaoPagamento.ShowModal;
end;

procedure TFrmCadastros.btnCidadeClick(Sender: TObject);
begin
  FrmCidade.ShowModal;
end;

procedure TFrmCadastros.btnBancoClick(Sender: TObject);
begin
  FrmBanco.ShowModal;
end;

procedure TFrmCadastros.btnLojaClick(Sender: TObject);
begin
  FrmLoja.ShowModal;
end;

procedure TFrmCadastros.btnPontoCaixaClick(Sender: TObject);
begin
  FrmPontoCaixa.ShowModal;
end;

procedure TFrmCadastros.btnFuncionarioClick(Sender: TObject);
begin
  FrmFuncionario.ShowModal;
end;

procedure TFrmCadastros.btnCentroCustoClick(Sender: TObject);
begin
  FrmCentroCusto.ShowModal;
end;

procedure TFrmCadastros.btnCampanhaClick(Sender: TObject);
begin
  FrmCampanha.ShowModal;
end;

procedure TFrmCadastros.btnCupomClick(Sender: TObject);
begin
  FrmCupom.ShowModal;
end;

procedure TFrmCadastros.btnTabelaPrecoClick(Sender: TObject);
begin
  FrmTabelaPreco.ShowModal;
end;

procedure TFrmCadastros.btnMotivoDevolucaoClick(Sender: TObject);
begin
  FrmMotivoDevolucao.ShowModal;
end;

procedure TFrmCadastros.btnSituacaoCaixasClick(Sender: TObject);
begin
  FrmSituacaoCaixas.ShowModal;
end;

procedure TFrmCadastros.btnSituacaoCaixasEnter(Sender: TObject);
begin
  btnSituacaoCaixas.Color := $001ca6ea;
end;

procedure TFrmCadastros.btnSituacaoCaixasExit(Sender: TObject);
begin
  btnSituacaoCaixas.Color := $00eae7e1;
end;

procedure TFrmCadastros.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmCadastros.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Key = VK_RETURN) and btnSituacaoCaixas.Focused then
  begin
    Key := 0;
    btnSituacaoCaixasClick(btnSituacaoCaixas);
  end
  else if Key = VK_ESCAPE then
    Close;
end;

end.
