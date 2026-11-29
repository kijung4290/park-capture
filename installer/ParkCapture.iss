[Setup]
AppId=ParkCapture
AppName=박주임 캡처
AppVersion={#AppVersion}
AppPublisher=박주임
AppPublisherURL=https://github.com/kijung4290/park-capture
AppUpdatesURL=https://github.com/kijung4290/park-capture/releases/latest
AppMutex=Local\ParkCapture
DefaultDirName={localappdata}\Programs\ParkCapture
DisableDirPage=yes
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
MinVersion=10.0
UninstallDisplayIcon={app}\ParkCapture.exe
SetupIconFile=..\assets\parkcapture.ico
OutputDir=..\dist
OutputBaseFilename=ParkCapture-{#AppVersion}-setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern

[Languages]
Name: "korean"; MessagesFile: "compiler:Languages\Korean.isl"
Name: "english"; MessagesFile: "compiler:Default.isl"

[CustomMessages]
korean.LaunchParkCapture=박주임 캡처 실행
english.LaunchParkCapture=Launch Park Capture

[Files]
Source: "..\bin\ParkCapture.exe"; DestDir: "{app}"
Source: "..\bin\ParkCapture.exe.config"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\bin\ParkCapture.Updater.exe"; DestDir: "{app}"
Source: "..\README.md"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{userprograms}\박주임 캡처"; Filename: "{app}\ParkCapture.exe"

[Run]
Filename: "{app}\ParkCapture.exe"; Description: "{cm:LaunchParkCapture}"; Flags: nowait postinstall skipifsilent

[Code]
const
  RunKey = 'Software\Microsoft\Windows\CurrentVersion\Run';
  RunName = 'ParkCapture';

function InitializeSetup: Boolean;
begin
  Result := IsDotNetInstalled(net48, 0);
  if not Result then
    SuppressibleMsgBox('.NET Framework 4.8 is required.', mbError, MB_OK, IDOK);
end;

function StartupCommand: String;
begin
  Result := '"' + ExpandConstant('{app}\ParkCapture.exe') + '"';
end;

procedure CurStepChanged(CurStep: TSetupStep);
var
  PreviousCommand: String;
begin
  if (CurStep = ssPostInstall) and RegQueryStringValue(HKCU, RunKey, RunName, PreviousCommand) then
    RegWriteStringValue(HKCU, RunKey, RunName, StartupCommand);
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  CurrentCommand: String;
begin
  if (CurUninstallStep = usPostUninstall) and RegQueryStringValue(HKCU, RunKey, RunName, CurrentCommand) and
    (CompareText(CurrentCommand, StartupCommand) = 0) then
    RegDeleteValue(HKCU, RunKey, RunName);
end;
