unit WebModuleUnit;

interface

uses
  System.SysUtils,
  System.Classes,
  Web.HTTPApp,
  RequestRepository;

type
  TWebModule1 = class(TWebModule)
  private
    FRepository: TRequestRepository;
    procedure RouteRequest(Sender: TObject; Request: TWebRequest;
      Response: TWebResponse; var Handled: Boolean);
    procedure ShowIndex(Request: TWebRequest; Response: TWebResponse);
    procedure CreateRequest(Request: TWebRequest; Response: TWebResponse);
    procedure ChangeStatus(Request: TWebRequest; Response: TWebResponse);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  end;

var
  WebModuleClass: TComponentClass = TWebModule1;

implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

uses
  System.Generics.Collections;

function Html(const Value: string): string;
begin
  Result := StringReplace(Value, '&', '&amp;', [rfReplaceAll]);
  Result := StringReplace(Result, '<', '&lt;', [rfReplaceAll]);
  Result := StringReplace(Result, '>', '&gt;', [rfReplaceAll]);
  Result := StringReplace(Result, '"', '&quot;', [rfReplaceAll]);
  Result := StringReplace(Result, '''', '&#39;', [rfReplaceAll]);
end;

function BuildUrl(Request: TWebRequest; const Path: string): string;
begin
  Result := Request.ScriptName;
  if (Path = '') or (Path[1] <> '/') then
    Result := Result + '/';
  Result := Result + Path;
end;

function NormalizePath(const Value: string): string;
begin
  Result := Trim(Value);
  if Result = '' then
    Result := '/';
  if Result[1] <> '/' then
    Result := '/' + Result;
end;

function PriorityCaption(const Value: string): string;
begin
  if Value = 'low' then
    Result := 'Низкий'
  else if Value = 'high' then
    Result := 'Высокий'
  else if Value = 'critical' then
    Result := 'Критический'
  else
    Result := 'Обычный';
end;

function StatusCaption(const Value: string): string;
begin
  if Value = 'in_progress' then
    Result := 'В работе'
  else if Value = 'resolved' then
    Result := 'Решена'
  else if Value = 'closed' then
    Result := 'Закрыта'
  else
    Result := 'Новая';
end;

function Selected(const ActualValue, ExpectedValue: string): string;
begin
  if ActualValue = ExpectedValue then
    Result := ' selected'
  else
    Result := '';
end;

procedure ValidateText(const FieldCaption, Value: string; MaxLength: Integer);
begin
  if Trim(Value) = '' then
    raise EArgumentException.Create(FieldCaption + ': поле обязательно');
  if Length(Value) > MaxLength then
    raise EArgumentException.CreateFmt(
      '%s: допускается не более %d символов', [FieldCaption, MaxLength]);
end;

procedure ValidatePriority(const Value: string);
begin
  if (Value <> 'low') and (Value <> 'normal') and
     (Value <> 'high') and (Value <> 'critical') then
    raise EArgumentException.Create('Указан недопустимый приоритет');
end;

procedure ValidateStatus(const Value: string);
begin
  if (Value <> 'new') and (Value <> 'in_progress') and
     (Value <> 'resolved') and (Value <> 'closed') then
    raise EArgumentException.Create('Указан недопустимый статус');
end;

constructor TWebModule1.Create(AOwner: TComponent);
var
  Action: TWebActionItem;
begin
  inherited Create(AOwner);
  FRepository := TRequestRepository.Create;

  Action := Actions.Add;
  Action.Name := 'DefaultRoute';
  Action.Default := True;
  Action.OnAction := RouteRequest;
end;

destructor TWebModule1.Destroy;
begin
  FRepository.Free;
  inherited Destroy;
end;

procedure TWebModule1.RouteRequest(Sender: TObject; Request: TWebRequest;
  Response: TWebResponse; var Handled: Boolean);
var
  Path: string;
begin
  Response.ContentType := 'text/html; charset=utf-8';
  Path := NormalizePath(Request.PathInfo);

  try
    if (Request.MethodType = mtGet) and (Path = '/') then
      ShowIndex(Request, Response)
    else if (Request.MethodType = mtPost) and (Path = '/requests') then
      CreateRequest(Request, Response)
    else if (Request.MethodType = mtPost) and
      (Path = '/requests/status') then
      ChangeStatus(Request, Response)
    else
    begin
      Response.StatusCode := 404;
      Response.Content := '<h1>404</h1><p>Страница не найдена.</p>';
    end;
  except
    on E: EArgumentException do
    begin
      Response.StatusCode := 400;
      Response.Content := '<h1>Некорректные данные</h1><p>' +
        Html(E.Message) + '</p><p><a href="' + Html(BuildUrl(Request, '/')) +
        '">Вернуться</a></p>';
    end;
    on E: Exception do
    begin
      Response.StatusCode := 500;
      Response.Content := '<h1>Ошибка</h1><p>Не удалось выполнить операцию. ' +
        'Обратитесь в ИТ-службу.</p>';
    end;
  end;
  Handled := True;
end;

procedure TWebModule1.ShowIndex(
  Request: TWebRequest; Response: TWebResponse);
var
  Items: TObjectList<TRequestItem>;
  Item: TRequestItem;
  Output: TStringBuilder;
  RootUrl: string;
begin
  RootUrl := BuildUrl(Request, '/');
  Items := FRepository.Recent(100);
  Output := TStringBuilder.Create;
  try
    Output.Append('<!doctype html><html lang="ru"><head><meta charset="utf-8">');
    Output.Append('<meta name="viewport" content="width=device-width,initial-scale=1">');
    Output.Append('<title>Заявки в ИТ-службу</title><style>');
    Output.Append('body{font-family:Arial,sans-serif;margin:24px;color:#202124}');
    Output.Append('.wrap{max-width:1180px;margin:auto}.grid{display:grid;');
    Output.Append('grid-template-columns:1fr 1fr;gap:24px}label{display:block;margin-top:10px}');
    Output.Append('input,textarea,select{box-sizing:border-box;width:100%;padding:8px;margin-top:4px}');
    Output.Append('button{padding:8px 14px;margin-top:10px;cursor:pointer}');
    Output.Append('table{width:100%;border-collapse:collapse;font-size:14px}');
    Output.Append('th,td{border:1px solid #d7d7d7;padding:7px;vertical-align:top}');
    Output.Append('th{background:#f2f3f5;text-align:left}.status{min-width:145px}');
    Output.Append('@media(max-width:850px){.grid{grid-template-columns:1fr}.list{overflow:auto}}');
    Output.Append('</style></head><body><div class="wrap"><h1>Заявки в ИТ-службу</h1>');
    Output.Append('<div class="grid"><section><h2>Новая заявка</h2>');
    Output.Append('<form method="post" action="').Append(Html(RootUrl + 'requests')).Append('">');
    Output.Append('<label>Ф.И.О.<input name="requester_name" maxlength="120" required></label>');
    Output.Append('<label>Подразделение<input name="department" maxlength="120" required></label>');
    Output.Append('<label>Тема<input name="subject" maxlength="200" required></label>');
    Output.Append('<label>Описание<textarea name="description" rows="6" maxlength="2000" required></textarea></label>');
    Output.Append('<label>Приоритет<select name="priority">');
    Output.Append('<option value="low">Низкий</option><option value="normal" selected>Обычный</option>');
    Output.Append('<option value="high">Высокий</option><option value="critical">Критический</option>');
    Output.Append('</select></label><button type="submit">Создать заявку</button></form>');
    Output.Append('</section><section class="list"><h2>Последние заявки</h2>');
    Output.Append('<table><thead><tr><th>№</th><th>Дата</th><th>Автор</th>');
    Output.Append('<th>Тема</th><th>Приоритет</th><th>Статус</th></tr></thead><tbody>');

    for Item in Items do
    begin
      Output.Append('<tr><td>').Append(Item.RequestId).Append('</td><td>');
      Output.Append(FormatDateTime('dd.mm.yyyy hh:nn', Item.CreatedAt));
      Output.Append('</td><td>').Append(Html(Item.RequesterName)).Append('<br><small>');
      Output.Append(Html(Item.Department)).Append('</small></td><td>');
      Output.Append(Html(Item.Subject)).Append('</td><td>');
      Output.Append(Html(PriorityCaption(Item.Priority))).Append('</td><td class="status">');
      Output.Append('<form method="post" action="').Append(Html(RootUrl + 'requests/status')).Append('">');
      Output.Append('<input type="hidden" name="request_id" value="').Append(Item.RequestId).Append('">');
      Output.Append('<select name="status">');
      Output.Append('<option value="new"').Append(Selected(Item.Status, 'new')).Append('>Новая</option>');
      Output.Append('<option value="in_progress"').Append(Selected(Item.Status, 'in_progress')).Append('>В работе</option>');
      Output.Append('<option value="resolved"').Append(Selected(Item.Status, 'resolved')).Append('>Решена</option>');
      Output.Append('<option value="closed"').Append(Selected(Item.Status, 'closed')).Append('>Закрыта</option>');
      Output.Append('</select><button type="submit">Сохранить</button></form>');
      Output.Append('<small>Текущий: ').Append(Html(StatusCaption(Item.Status))).Append('</small>');
      Output.Append('</td></tr>');
    end;

    if Items.Count = 0 then
      Output.Append('<tr><td colspan="6">Заявок пока нет.</td></tr>');

    Output.Append('</tbody></table></section></div></div></body></html>');
    Response.Content := Output.ToString;
  finally
    Output.Free;
    Items.Free;
  end;
end;

procedure TWebModule1.CreateRequest(
  Request: TWebRequest; Response: TWebResponse);
var
  RequesterName: string;
  Department: string;
  Subject: string;
  Description: string;
  Priority: string;
begin
  RequesterName := Trim(Request.ContentFields.Values['requester_name']);
  Department := Trim(Request.ContentFields.Values['department']);
  Subject := Trim(Request.ContentFields.Values['subject']);
  Description := Trim(Request.ContentFields.Values['description']);
  Priority := Trim(Request.ContentFields.Values['priority']);

  ValidateText('Ф.И.О.', RequesterName, 120);
  ValidateText('Подразделение', Department, 120);
  ValidateText('Тема', Subject, 200);
  ValidateText('Описание', Description, 2000);
  ValidatePriority(Priority);

  FRepository.CreateRequest(
    RequesterName, Department, Subject, Description, Priority);
  Response.SendRedirect(BuildUrl(Request, '/'));
end;

procedure TWebModule1.ChangeStatus(
  Request: TWebRequest; Response: TWebResponse);
var
  RequestId: Integer;
  Status: string;
begin
  if not TryStrToInt(Request.ContentFields.Values['request_id'], RequestId) or
    (RequestId < 1) then
    raise EArgumentException.Create('Некорректный номер заявки');

  Status := Trim(Request.ContentFields.Values['status']);
  ValidateStatus(Status);
  FRepository.UpdateStatus(RequestId, Status);
  Response.SendRedirect(BuildUrl(Request, '/'));
end;

end.

