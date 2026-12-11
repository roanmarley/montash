; Собирается автоматически на GitHub (Actions) -> KillCut-Setup.exe
[Setup]
AppId={{7C1E4A2B-KILLCUT-AMAZINGRP}
AppName=KillCut
AppVersion=1.1
AppPublisher=roanmarley
DefaultDirName={localappdata}\KillCut
PrivilegesRequired=lowest
OutputDir=Output
OutputBaseFilename=KillCut-Setup
DisableProgramGroupPage=yes
WizardStyle=modern
UninstallDisplayName=KillCut
UninstallDisplayIcon={app}\KillCut.exe
CloseApplications=yes
[Languages]
Name: "ru"; MessagesFile: "compiler:Languages\Russian.isl"
[Tasks]
Name: "desktopicon"; Description: "Создать ярлык на рабочем столе"
[Dirs]
Name: "{app}\Montages"
[Files]
Source: "dist\KillCut-win32-x64\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
[Icons]
Name: "{userdesktop}\KillCut"; Filename: "{app}\KillCut.exe"; Tasks: desktopicon
Name: "{userprograms}\KillCut"; Filename: "{app}\KillCut.exe"
Name: "{userprograms}\Удалить KillCut"; Filename: "{uninstallexe}"
[Run]
Filename: "{app}\KillCut.exe"; Description: "Запустить KillCut"; Flags: postinstall nowait skipifsilent
[UninstallDelete]
Type: filesandordirs; Name: "{app}"
[Code]
function InitializeSetup(): Boolean;
var Un: String; Code: Integer;
begin
  Result := True;
  if RegQueryStringValue(HKCU, 'Software\Microsoft\Windows\CurrentVersion\Uninstall\{7C1E4A2B-KILLCUT-AMAZINGRP}_is1', 'UninstallString', Un) then
  begin
    if MsgBox('KillCut уже установлен.'#13#13'Удалить приложение и все его папки (включая сохранённые монтажи)?', mbConfirmation, MB_YESNO) = IDYES then
    begin
      Exec(RemoveQuotes(Un), '/VERYSILENT /SUPPRESSMSGBOXES', '', SW_SHOW, ewWaitUntilTerminated, Code);
      DelTree(ExpandConstant('{localappdata}\KillCut'), True, True, True);
      MsgBox('KillCut полностью удалён. Запусти установщик ещё раз, чтобы установить заново.', mbInformation, MB_OK);
    end;
    Result := False;
  end;
end;
