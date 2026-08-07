unit RequestRepository;

interface

uses
  System.Classes,
  System.Generics.Collections,
  FireDAC.Comp.Client;

type
  TRequestItem = class
  public
    RequestId: Integer;
    RequesterName: string;
    Department: string;
    Subject: string;
    Description: string;
    Priority: string;
    Status: string;
    CreatedAt: TDateTime;
    UpdatedAt: TDateTime;
  end;

  TRequestRepository = class
  private
    FConnection: TFDConnection;
    procedure ConfigureConnection;
  public
    constructor Create;
    destructor Destroy; override;

    function CreateRequest(
      const ARequesterName, ADepartment, ASubject, ADescription,
      APriority: string): Integer;
    procedure UpdateStatus(ARequestId: Integer; const AStatus: string);
    function Recent(ALimit: Integer): TObjectList<TRequestItem>;
  end;

implementation

uses
  System.SysUtils,
  System.IniFiles,
  Data.DB,
  FireDAC.Stan.Intf,
  FireDAC.Stan.Option,
  FireDAC.Stan.Param,
  FireDAC.Stan.Error,
  FireDAC.DatS,
  FireDAC.DApt.Intf,
  FireDAC.DApt,
  FireDAC.Comp.DataSet,
  FireDAC.Phys,
  FireDAC.Phys.ODBCBase,
  FireDAC.Phys.MSSQL,
  FireDAC.Phys.MSSQLDef;

constructor TRequestRepository.Create;
begin
  inherited Create;
  FConnection := TFDConnection.Create(nil);
  ConfigureConnection;
end;

destructor TRequestRepository.Destroy;
begin
  FConnection.Free;
  inherited Destroy;
end;

procedure TRequestRepository.ConfigureConnection;
var
  Ini: TIniFile;
  IniPath: string;
  ServerName: string;
  DatabaseName: string;
  UseWindowsAuthentication: Boolean;
begin
  IniPath := IncludeTrailingPathDelimiter(ExtractFilePath(GetModuleName(HInstance))) +
    'app.ini';
  Ini := TIniFile.Create(IniPath);
  try
    ServerName := Trim(Ini.ReadString('Database', 'Server', ''));
    DatabaseName := Trim(Ini.ReadString('Database', 'Database', 'PracticeHelpDesk'));
    UseWindowsAuthentication := Ini.ReadBool(
      'Database', 'UseWindowsAuthentication', True);
  finally
    Ini.Free;
  end;

  if ServerName = '' then
    raise Exception.Create(
      'В app.ini не указан параметр Database/Server');

  if not UseWindowsAuthentication then
    raise Exception.Create(
      'Учебный проект допускает только Windows Authentication');

  FConnection.LoginPrompt := False;
  FConnection.Params.Clear;
  FConnection.Params.Add('DriverID=MSSQL');
  FConnection.Params.Add('Server=' + ServerName);
  FConnection.Params.Add('Database=' + DatabaseName);
  FConnection.Params.Add('OSAuthent=Yes');
  FConnection.Params.Add('MARS=Yes');
  FConnection.Connected := True;
end;

function TRequestRepository.CreateRequest(
  const ARequesterName, ADepartment, ASubject, ADescription,
  APriority: string): Integer;
var
  Query: TFDQuery;
begin
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := FConnection;
    Query.SQL.Text :=
      'INSERT INTO dbo.ServiceRequest ' +
      '(RequesterName, Department, Subject, Description, Priority) ' +
      'VALUES (:requester_name, :department, :subject, :description, :priority); ' +
      'SELECT CAST(SCOPE_IDENTITY() AS int) AS RequestId;';
    Query.ParamByName('requester_name').AsString := ARequesterName;
    Query.ParamByName('department').AsString := ADepartment;
    Query.ParamByName('subject').AsString := ASubject;
    Query.ParamByName('description').AsString := ADescription;
    Query.ParamByName('priority').AsString := APriority;
    Query.Open;
    Result := Query.FieldByName('RequestId').AsInteger;
  finally
    Query.Free;
  end;
end;

procedure TRequestRepository.UpdateStatus(
  ARequestId: Integer; const AStatus: string);
var
  Query: TFDQuery;
begin
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := FConnection;
    Query.SQL.Text :=
      'UPDATE dbo.ServiceRequest ' +
      'SET Status = :status, UpdatedAt = sysdatetime() ' +
      'WHERE RequestId = :request_id;';
    Query.ParamByName('status').AsString := AStatus;
    Query.ParamByName('request_id').AsInteger := ARequestId;
    Query.ExecSQL;
    if Query.RowsAffected <> 1 then
      raise EArgumentException.Create('Заявка не найдена');
  finally
    Query.Free;
  end;
end;

function TRequestRepository.Recent(
  ALimit: Integer): TObjectList<TRequestItem>;
var
  Query: TFDQuery;
  Item: TRequestItem;
begin
  if (ALimit < 1) or (ALimit > 100) then
    raise EArgumentException.Create('Допустимый предел: от 1 до 100');

  Result := TObjectList<TRequestItem>.Create(True);
  Query := TFDQuery.Create(nil);
  try
    try
      Query.Connection := FConnection;
      Query.SQL.Text :=
        'SELECT TOP (' + IntToStr(ALimit) + ') ' +
        'RequestId, RequesterName, Department, Subject, Description, ' +
        'Priority, Status, CreatedAt, UpdatedAt ' +
        'FROM dbo.ServiceRequest ORDER BY CreatedAt DESC, RequestId DESC;';
      Query.Open;
      while not Query.Eof do
      begin
        Item := TRequestItem.Create;
        Item.RequestId := Query.FieldByName('RequestId').AsInteger;
        Item.RequesterName := Query.FieldByName('RequesterName').AsString;
        Item.Department := Query.FieldByName('Department').AsString;
        Item.Subject := Query.FieldByName('Subject').AsString;
        Item.Description := Query.FieldByName('Description').AsString;
        Item.Priority := Query.FieldByName('Priority').AsString;
        Item.Status := Query.FieldByName('Status').AsString;
        Item.CreatedAt := Query.FieldByName('CreatedAt').AsDateTime;
        Item.UpdatedAt := Query.FieldByName('UpdatedAt').AsDateTime;
        Result.Add(Item);
        Query.Next;
      end;
    except
      Result.Free;
      raise;
    end;
  finally
    Query.Free;
  end;
end;

end.
