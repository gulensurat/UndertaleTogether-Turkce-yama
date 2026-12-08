[Setup]
AppName=Undertale Together Türkçe Yama
AppVersion=0.85
AppPublisher=gulensurat
AppPublisherURL=https://github.com/gulensurat/UndertaleTogether-Turkce-yama
AppSupportURL=https://github.com
LicenseFile=..\LICENSE
DefaultDirName={autopf}\Undertale
DisableDirPage=no
DirExistsWarning=no
DisableProgramGroupPage=yes
OutputBaseFilename=UndertaleTogether_TR_Kurulum
Compression=lzma2
SolidCompression=yes

[Languages]
Name: "turkish"; MessagesFile: "compiler:Languages\Turkish.isl"

[Files]
; 1. Adım: Ana dizindeki lang klasörünü doğrudan Undertale içine kopyalar
Source: "..\lang\*"; DestDir: "{app}\lang"; Flags: ignoreversion recursesubdirs createallsubdirs

; 2. Adım: Ana dizindeki turkce.xdelta ve installer içindeki xdelta3.exe'yi geçici klasöre alır
Source: "..\turkce.xdelta"; DestDir: "{tmp}"; Flags: deleteafterinstall
Source: "xdelta3.exe"; DestDir: "{tmp}"; Flags: deleteafterinstall

[Run]
; 3. Adım: Önce data.win yedeğini alır, ardından yamayı uygular
Filename: "cmd.exe"; Parameters: "/c if not exist ""{app}\data.win.yedek"" copy /Y ""{app}\data.win"" ""{app}\data.win.yedek"" && ""{tmp}\xdelta3.exe"" -d -f -s ""{app}\data.win.yedek"" ""{tmp}\turkce.xdelta"" ""{app}\data.win"""; StatusMsg: "Next Soul (data.win) dosyası Türkçeleştiriliyor..."; Flags: runhidden waituntilterminated

[Code]
// Oyuncunun seçtiği klasörde data.win (Next Soul modu) olup olmadığını kontrol eder
function NextButtonClick(CurPageID: Integer): Boolean;
begin
  Result := True;
  if CurPageID = wpSelectDir then
  begin
    if Trim(WizardDirValue) = '' then
    begin
      MsgBox('Lütfen Gözat butonuna tıklayarak Undertale klasörünü seçin.', mbError, MB_OK);
      Result := False;
    end
    else if not FileExists(ExpandConstant('{app}\data.win')) then
    begin
      MsgBox('Seçilen klasörde data.win bulunamadı! Lütfen Next Soul modu kurulu Undertale ana klasörünü seçin.', mbError, MB_OK);
      Result := False;
    end;
  end;
end;
