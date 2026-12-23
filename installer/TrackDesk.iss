; The native TrackDesk wizard owns installation, shortcuts, service and uninstall.
[Setup]
AppId={{36A3992C-E8C6-41A5-AB88-9FE73A9D98A3}
AppName=TrackDesk
AppVersion=1.5.4
AppPublisher=Бизнес IQ
AppPublisherURL=https://kassa.b-iq.ru
VersionInfoCompany=Бизнес IQ
VersionInfoDescription=Установка TrackDesk для Windows
VersionInfoProductName=TrackDesk
VersionInfoVersion=1.5.4.0
VersionInfoProductVersion=1.5.4.0
OutputDir=out
OutputBaseFilename=TrackDesk-setup
SetupIconFile=..\res\icon.ico
PrivilegesRequired=lowest
MinVersion=10.0.14393
CreateAppDir=no
Uninstallable=no
DisableProgramGroupPage=yes
DisableWelcomePage=no
DisableReadyPage=yes
DisableFinishedPage=yes
CloseApplications=no
RestartApplications=no
UsePreviousLanguage=no
WizardStyle=modern
Compression=lzma2/fast
SolidCompression=no
SetupLogging=no
[Languages]
Name: "russian"; MessagesFile: "compiler:Languages\Russian.isl"

[Messages]
WelcomeLabel1=Установка TrackDesk
WelcomeLabel2=TrackDesk позволяет подключаться к компьютеру для удалённой помощи. Подтверждайте подключения только от тех, кому доверяете.%n%nМастер автоматически выберет версию для вашей Windows. На следующем экране можно выбрать папку, настроить ярлыки и подтвердить установку.%n%nНажмите «Далее», чтобы продолжить.
ButtonInstall=&Далее >

[Files]
Source: "payload\x64\*"; DestDir: "{tmp}\TrackDesk"; Flags: recursesubdirs createallsubdirs ignoreversion; Check: UseX64
Source: "payload\x86\*"; DestDir: "{tmp}\TrackDesk"; Flags: recursesubdirs createallsubdirs ignoreversion; Check: not UseX64

[Run]
Filename: "{tmp}\TrackDesk\TrackDesk.exe"; WorkingDir: "{tmp}\TrackDesk"; Parameters: "--install"; Flags: waituntilterminated; StatusMsg: "Открыт мастер установки TrackDesk. Продолжите установку в его окне."

[Code]
function UseX64: Boolean;
begin
#ifdef TestX86
  Result := False;
#else
  Result := IsWin64;
#endif
end;
