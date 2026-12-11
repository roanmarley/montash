; Собирается автоматически на GitHub (Actions) -> KillCut-Setup.exe
#define MyId "7C1E4A2B-KILLCUT-AMAZINGRP"
[Setup]
AppId={{#MyId}
AppName=KillCut
AppVersion=1.0
AppPublisher=roanmarley
DefaultDirName={localappdata}\KillCut
PrivilegesRequired=lowest
OutputDir=Output
OutputBaseFilename=KillCut-Setup
DisableProgramGroupPage=yes
WizardStyle=modern
UninstallDisplayName=KillCut
[Languages]
Name: "ru"; MessagesFile: "compiler:Languages\Russian.isl"
[Tasks]
Name: "desktopicon"; Description: "Создать ярлык на рабочем столе"
[Dirs]
Name: "{app}\Montages"
[Files]
Source: "killcut.html"; DestDir: "{app}"; Flags: ignoreversion
[Icons]
Name: "{userdesktop}\KillCut"; Filename: "{app}\killcut.html"; Tasks: desktopicon
Name: "{userprograms}\KillCut"; Filename: "{app}\killcut.html"
Name: "{userprograms}\Удалить KillCut"; Filename: "{uninstallexe}"
[Run]
Filename: "{app}\killcut.html"; Description: "Запустить KillCut"; Flags: postinstall shellexec nowait skipifsilent
[UninstallDelete]
Type: filesandordirs; Name: "{app}"
[Code]
function InitializeSetup(): Boolean;
var Un: String; Code: Integer;
begin
  Result := True;
  if RegQueryStringValue(HKCU, 'Software\Microsoft\Windows\CurrentVersion\Uninstall\{{#MyId}}_is1', 'UninstallString', Un) then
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
