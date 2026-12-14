; Inno Setup script for Habit Tracker (Windows).
; Built in CI: ISCC.exe /DAppVersion=<pubspec version> installer\habit_tracker.iss
; Per-user install (no admin), Start menu shortcut, optional desktop
; shortcut and launch-at-sign-in, standard uninstaller.

#ifndef AppVersion
  #define AppVersion "0.1.0"
#endif

#define AppName "Habit Tracker"
#define AppExeName "habit_tracker.exe"
#define ReleaseDir "..\build\windows\x64\runner\Release"

[Setup]
; Fixed AppId so upgrades replace the previous install.
AppId={{8F3A2C41-6B7D-4E9A-A1C2-5D4E6F7A8B91}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher=powerkd
DefaultDirName={localappdata}\Programs\HabitTracker
DefaultGroupName={#AppName}
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=..\build\installer
OutputBaseFilename=HabitTracker-Setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
; The app may be running in the system tray during upgrade; ask
; Inno to close it (it restarts only if the user picks Launch).
CloseApplications=yes
RestartApplications=no

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "chinesetraditional"; MessagesFile: "compiler:Languages\ChineseTraditional.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked
Name: "autostart"; Description: "Launch Habit Tracker at sign-in (recommended for reminders)"; GroupDescription: "Startup:"; Flags: unchecked

[Files]
Source: "{#ReleaseDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\{#AppName}"; Filename: "{app}\{#AppExeName}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExeName}"; Tasks: desktopicon

[Registry]
; Matches the app's own launch-at-startup entry name so the in-app
; toggle and the installer checkbox stay in sync.
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueType: string; ValueName: "Habit Tracker"; ValueData: """{app}\{#AppExeName}"""; Flags: uninsdeletevalue; Tasks: autostart

[Run]
Filename: "{app}\{#AppExeName}"; Description: "{cm:LaunchProgram,{#StringChange(AppName, '&', '&&')}}"; Flags: nowait postinstall skipifsilent
