; Weather Widget — Inno Setup 6 script (per-user install, no UAC / no CreateProcess 740)
#ifndef MyAppVersion
  #define MyAppVersion "1.2.6"
#endif

#define MyAppName      "Weather Widget"
#define MyAppPublisher "Nguyen Thanh"
#define MyAppURL       "https://github.com/ThanhNguyenVN93/weather-widget"
#define MyAppExeName   "WeatherWidget.exe"

[Setup]
AppId={{7E8B6A42-9C1D-4F3A-B2E5-8D1A9F4C3E01}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppVerName={#MyAppName} v{#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
AppSupportURL={#MyAppURL}/issues
AppUpdatesURL={#MyAppURL}/releases
DefaultDirName={localappdata}\Programs\WeatherWidget
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
OutputDir=..\dist
OutputBaseFilename=WeatherWidgetSetup-v{#MyAppVersion}
SetupIconFile=..\app.ico
UninstallDisplayIcon={app}\{#MyAppExeName}
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
CloseApplications=yes
RestartApplications=no
LicenseFile=..\LICENSE

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked
Name: "startup"; Description: "Start Weather Widget automatically when Windows starts (in tray)"; Flags: checkedonce

[Files]
Source: "..\out\{#MyAppExeName}"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Registry]
; Remove any leftover portable Uninstall entry so Installed apps doesn't show two entries.
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Uninstall\WeatherWidget"; Flags: deletekey dontcreatekey
; Record that startup preference was handled by setup so first-run doesn't override an unchecked box.
Root: HKCU; Subkey: "Software\FrmWeatherWidget"; ValueType: dword; ValueName: "StartupInitialized"; ValueData: 1; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueType: string; ValueName: "FrmWeatherWidget"; ValueData: """{app}\{#MyAppExeName}"" --tray"; Flags: uninsdeletevalue; Tasks: startup

[Run]
; shellexec avoids CreateProcess error 740 (elevation mismatch) when launching after setup.
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchProgram,{#StringChange(MyAppName, '&', '&&')}}"; Flags: nowait postinstall skipifsilent shellexec

[UninstallRun]
Filename: "taskkill"; Parameters: "/f /im {#MyAppExeName}"; Flags: runhidden; RunOnceId: "KillWeatherWidget"

[UninstallDelete]
Type: files; Name: "{app}\{#MyAppExeName}.old"
Type: files; Name: "{app}\{#MyAppExeName}.new"
Type: files; Name: "{app}\{#MyAppExeName}.bad"
Type: files; Name: "{userstartup}\Weather Widget.lnk"
Type: filesandordirs; Name: "{localappdata}\WeatherWidget"
Type: filesandordirs; Name: "{%TEMP}\FrmWeatherWidget"
Type: filesandordirs; Name: "{%TEMP}\.net\WeatherWidget"
