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
Name: "{app}\Музыка"
Name: "{app}\Эффекты"
[Files]
Source: "dist\KillCut-win32-x64\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "plugins\*"; DestDir: "{app}\Эффекты"; Flags: ignoreversion skipifsourcedoesntexist
[Icons]
Name: "{userdesktop}\KillCut"; Filename: "{app}\KillCut.exe"; Tasks: desktopicon
Name: "{userprograms}\KillCut"; Filename: "{app}\KillCut.exe"
Name: "{userprograms}\Удалить KillCut"; Filename: "{uninstallexe}"
[Run]
Filename: "{app}\KillCut.exe"; Description: "Запустить KillCut"; Flags: postinstall nowait skipifsilent
[UninstallDelete]
Type: filesandordirs; Name: "{app}\Montages"
Type: filesandordirs; Name: "{localappdata}\KillCut"
Type: filesandordirs; Name: "{userappdata}\KillCut"
Type: files; Name: "{userdesktop}\KillCut.lnk"
Type: files; Name: "{userprograms}\KillCut.lnk"
Type: files; Name: "{userprograms}\Удалить KillCut.lnk"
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
      DelTree(ExpandConstant('{userappdata}\KillCut'), True, True, True);
      DeleteFile(ExpandConstant('{userdesktop}\KillCut.lnk'));
      MsgBox('KillCut полностью удалён. Запусти установщик ещё раз, чтобы установить заново.', mbInformation, MB_OK);
    end;
    Result := False;
  end;
end;

function InitializeUninstall(): Boolean;
var Code: Integer;
begin
  Exec('taskkill.exe', '/f /im KillCut.exe', '', SW_HIDE, ewWaitUntilTerminated, Code);
  Result := True;
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var A: String;
begin
  if CurUninstallStep = usPostUninstall then
  begin
    A := RemoveBackslash(ExpandConstant('{app}'));
    { папку установки удаляем целиком, но только если она называется KillCut — чтобы случайно не стереть, например, C:\Games }
    if SameText(ExtractFileName(A), 'KillCut') then DelTree(A, True, True, True);
    DelTree(ExpandConstant('{localappdata}\KillCut'), True, True, True);
    DelTree(ExpandConstant('{userappdata}\KillCut'), True, True, True);
    DeleteFile(ExpandConstant('{userdesktop}\KillCut.lnk'));
    DeleteFile(ExpandConstant('{userprograms}\KillCut.lnk'));
    DeleteFile(ExpandConstant('{userprograms}\Удалить KillCut.lnk'));
  end;
end;
