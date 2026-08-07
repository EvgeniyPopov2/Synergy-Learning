library HelpDesk;

uses
  Winapi.Windows,
  System.SysUtils,
  System.Classes,
  Web.WebBroker,
  Web.Win.ISAPIApp,
  Web.Win.ISAPIThreadPool,
  FireDAC.Phys.MSSQL,
  WebModuleUnit in 'WebModuleUnit.pas' {WebModule1: TWebModule};

{$R *.res}

exports
  GetExtensionVersion,
  HttpExtensionProc,
  TerminateExtension;

begin
  IsMultiThread := True;
  Application.Initialize;
  Application.WebModuleClass := WebModuleClass;
  Application.Run;
end.

