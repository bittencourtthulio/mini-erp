program api;

{$mode objfpc}{$H+}

// Porta de entrada web do ERP: o MESMO calculo de pedido da tela (uCalculoPedido), separado por empresa.
//   GET /pedido/calcular?uf=SP&tipo=A&subtotal=1000   com o cabecalho X-Empresa

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  SysUtils, Classes, Math, fphttpapp, httpdefs, httproute, fpjson, jsonparser,
  uCalculoPedido;

const
  PORTA = 8090;
  CABECALHO_EMPRESA = 'X-Empresa';
  SUBTOTAL_MAXIMO = 1000000000;

var
  Empresas: TStringList;

procedure CarregarEmpresas;
var
  Arq: TFileStream;
  Dados: TJSONData;
  Lista: TJSONArray;
  i: Integer;
begin
  Empresas := TStringList.Create;
  Empresas.CaseSensitive := True;   // 'SERRANA' nao e 'serrana'
  Arq := TFileStream.Create(ExtractFilePath(ParamStr(0)) + 'empresas.json', fmOpenRead or fmShareDenyNone);
  try
    Dados := GetJSON(Arq);
    try
      if not (Dados.FindPath('empresas') is TJSONArray) then
        raise Exception.Create('empresas.json sem a lista "empresas"');
      Lista := Dados.FindPath('empresas') as TJSONArray;
      for i := 0 to Lista.Count - 1 do
        Empresas.Add(Lista.Objects[i].Strings['id']);
    finally
      Dados.Free;
    end;
  finally
    Arq.Free;
  end;
end;

procedure Responder(AResponse: TResponse; Codigo: Integer; Corpo: TJSONObject);
begin
  AResponse.Code := Codigo;
  AResponse.ContentType := 'application/json; charset=utf-8';
  AResponse.Content := Corpo.AsJSON;
  Corpo.Free;
end;

procedure Erro(AResponse: TResponse; Codigo: Integer; const Mensagem: string);
var
  o: TJSONObject;
begin
  o := TJSONObject.Create;
  o.Add('erro', Mensagem);
  Responder(AResponse, Codigo, o);
end;

// Toda rota passa por aqui: 401 sem cabecalho, 403 para empresa desconhecida.
function ExigirEmpresa(ARequest: TRequest; AResponse: TResponse; out Empresa: string): Boolean;
begin
  Empresa := Trim(ARequest.GetCustomHeader(CABECALHO_EMPRESA));
  Result := False;
  if Empresa = '' then
    Erro(AResponse, 401, 'cabecalho ' + CABECALHO_EMPRESA + ' obrigatorio')
  else if Empresas.IndexOf(Empresa) < 0 then
    Erro(AResponse, 403, 'empresa desconhecida')
  else
    Result := True;
end;

function LerSubtotal(const Texto: string; out Subtotal: Double): Boolean;
var
  Cfg: TFormatSettings;
begin
  Cfg := DefaultFormatSettings;
  Cfg.DecimalSeparator := '.';
  Result := TryStrToFloat(Texto, Subtotal, Cfg) and not IsNan(Subtotal) and not IsInfinite(Subtotal) and
    (Subtotal >= 0) and (Subtotal <= SUBTOTAL_MAXIMO);
end;

// numero com duas casas e ponto decimal (o fpjson escreve em notacao cientifica)
function Dinheiro(V: Double): string;
var
  Cfg: TFormatSettings;
begin
  Cfg := DefaultFormatSettings;
  Cfg.DecimalSeparator := '.';
  Result := FormatFloat('0.00', V, Cfg);
end;

procedure ResponderTotais(AResponse: TResponse; const Empresa: string; const T: TTotaisPedido);
begin
  AResponse.Code := 200;
  AResponse.ContentType := 'application/json; charset=utf-8';
  AResponse.Content := '{"empresa":"' + StringToJSONString(Empresa) + '"' +
    ',"subtotal":' + Dinheiro(T.Subtotal) + ',"desconto":' + Dinheiro(T.Desconto) +
    ',"imposto":' + Dinheiro(T.Imposto) + ',"frete":' + Dinheiro(T.Frete) +
    ',"total":' + Dinheiro(T.Total) + '}';
end;

procedure Calcular(ARequest: TRequest; AResponse: TResponse; const Empresa: string);
var
  UF, Tipo: string;
  Subtotal: Double;
begin
  UF := UpperCase(Trim(ARequest.QueryFields.Values['uf']));
  Tipo := UpperCase(Trim(ARequest.QueryFields.Values['tipo']));
  if Length(UF) <> 2 then
    Erro(AResponse, 400, 'uf invalida (duas letras, ex.: SP)')
  else if (Tipo <> 'A') and (Tipo <> 'B') and (Tipo <> 'C') then
    Erro(AResponse, 400, 'tipo invalido (A, B ou C)')
  else if not LerSubtotal(ARequest.QueryFields.Values['subtotal'], Subtotal) then
    Erro(AResponse, 400, 'subtotal invalido (numero entre 0 e 1000000000, ponto decimal)')
  else
    ResponderTotais(AResponse, Empresa, CalcularPedido(Tipo, UF, Subtotal));
end;

procedure RotaCalcular(ARequest: TRequest; AResponse: TResponse);
var
  Empresa: string;
begin
  if not ExigirEmpresa(ARequest, AResponse, Empresa) then
    Exit;
  try
    if ARequest.Method <> 'GET' then
      Erro(AResponse, 405, 'metodo nao permitido (use GET)')
    else
      Calcular(ARequest, AResponse, Empresa);
  except
    on E: Exception do
    begin
      WriteLn(StdErr, 'erro interno: ', E.Message);   // diagnostico so no servidor
      Erro(AResponse, 500, 'erro interno');
    end;
  end;
end;

// qualquer outro caminho: tambem exige empresa, e responde JSON
procedure RotaNaoEncontrada(ARequest: TRequest; AResponse: TResponse);
var
  Empresa: string;
begin
  if ExigirEmpresa(ARequest, AResponse, Empresa) then
    Erro(AResponse, 404, 'rota nao encontrada');
end;

begin
  CarregarEmpresas;
  HTTPRouter.RegisterRoute('/pedido/calcular', rmAll, @RotaCalcular);
  HTTPRouter.RegisterRoute('*', rmAll, @RotaNaoEncontrada, True);
  Application.Port := PORTA;
  Application.Threaded := False;
  Application.Initialize;
  WriteLn('API do ERP em http://localhost:', PORTA, '/pedido/calcular');
  Application.Run;
end.
