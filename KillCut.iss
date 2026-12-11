; Скомпилируй в Inno Setup (jrsoftware.org) -> получится KillCut-Setup.exe
#define AppId "{{7C1E4A2B-KILLCUT-AMAZINGRP}"
[Setup]
AppId={#AppId}
AppName=KillCut
AppVersion=1.0
DefaultDirName={localappdata}\KillCut
PrivilegesRequired=lowest
OutputBaseFilename=KillCut-Setup
DisableProgramGroupPage=yes
[Languages]
Name: "ru"; MessagesFile: "compiler:Languages\Russian.isl"
[Dirs]
Name: "{app}\Montages"
[Files]
Source: "killcut.html"; DestDir: "{app}"; Flags: ignoreversion
[Icons]
Name: "{userdesktop}\KillCut"; Filename: "{app}\killcut.html"
Name: "{userprograms}\KillCut"; Filename: "{app}\killcut.html"
[UninstallDelete]
Type: filesandordirs; Name: "{app}"
[Code]
function InitializeSetup(): Boolean;
var Un: String; Code: Integer;
begin
  Result := True;
  if RegQueryStringValue(HKCU, 'Software\Microsoft\Windows\CurrentVersion\Uninstall\{#AppId}_is1', 'UninstallString', Un) then
  begin
    if MsgBox('KillCut уже установлен.'#13'Удалить приложение и все его папки?', mbConfirmation, MB_YESNO) = IDYES then
    begin
      Exec(RemoveQuotes(Un), '/VERYSILENT /SUPPRESSMSGBOXES', '', SW_SHOW, ewWaitUntilTerminated, Code);
      DelTree(ExpandConstant('{localappdata}\KillCut'), True, True, True);
      MsgBox('KillCut полностью удалён.', mbInformation, MB_OK);
    end;
    Result := False;
  end;
end;
