; UndertaleTogether Turkish Patch - Inno Setup 6
#define AppName "UndertaleTogether Türkçe Yama"
#define AppVersion "1.0.0"
#define AppPublisher "UndertaleTogether Turkish Patch"

[Setup]
AppId={{B5F8E2C1-7D44-4D5A-9C3B-8A1F0E2D4C61}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher={#AppPublisher}
DefaultDirName={autopf}\Steam\steamapps\common\Undertale
DisableDirPage=no
DirExistsWarning=no
DisableProgramGroupPage=yes
Uninstallable=no
PrivilegesRequired=admin
OutputDir=..\dist
OutputBaseFilename=UndertaleTogether-Turkce-Setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
SetupLogging=yes

[Messages]
SelectDirLabel3=Next Soul kurulu Undertale klasörünü seçin. Bu klasörde data.win bulunmalıdır.

[Files]
Source: "..\tools\xdelta3.exe"; DestDir: "{tmp}"; Flags: deleteafterinstall
Source: "..\payload\turkce.xdelta"; DestDir: "{tmp}"; Flags: deleteafterinstall
Source: "..\payload\lang\*"; DestDir: "{app}\lang"; Flags: recursesubdirs createallsubdirs

[Code]
var
  GameDir: string;

function NextButtonClick(CurPageID: Integer): Boolean;
var
  DataWin: string;
begin
  Result := True;
  if CurPageID = wpSelectDir then
  begin
    GameDir := RemoveBackslash(WizardDirValue);
    DataWin := AddBackslash(GameDir) + 'data.win';

    if not DirExists(GameDir) then
    begin
      MsgBox('Seçilen klasör bulunamadı.', mbError, MB_OK);
      Result := False;
    end
    else if not FileExists(DataWin) then
    begin
      MsgBox('Seçilen klasörde data.win bulunamadı. Undertale oyun klasörünü seçin.', mbError, MB_OK);
      Result := False;
    end
    else if FileExists(DataWin + '.original.bak') then
    begin
      MsgBox('data.win.original.bak zaten mevcut. Mevcut yedek korunacağı için kurulum durduruldu.',
        mbError, MB_OK);
      Result := False;
    end;
  end;
end;

procedure CurStepChanged(CurStep: TSetupStep);
var
  DataWin, TempWin, BackupWin, XdeltaExe, PatchFile: string;
  ResultCode: Integer;
begin
  if CurStep = ssPostInstall then
  begin
    GameDir := RemoveBackslash(WizardDirValue);
    DataWin := AddBackslash(GameDir) + 'data.win';
    TempWin := DataWin + '.patched.tmp';
    BackupWin := DataWin + '.original.bak';
    XdeltaExe := ExpandConstant('{tmp}\xdelta3.exe');
    PatchFile := ExpandConstant('{tmp}\turkce.xdelta');

    if FileExists(TempWin) then
      DeleteFile(TempWin);

    if not Exec(XdeltaExe,
      '-d -s "' + DataWin + '" "' + PatchFile + '" "' + TempWin + '"',
      '', SW_HIDE, ewWaitUntilTerminated, ResultCode) then
      RaiseException('xdelta3 başlatılamadı.')
    else if ResultCode <> 0 then
    begin
      DeleteFile(TempWin);
      RaiseException('Yama uygulanamadı. Next Soul sürümünü ve data.win uyumluluğunu kontrol edin. Orijinal dosya korunmuştur.');
    end;

    if not FileCopy(DataWin, BackupWin, False) then
    begin
      DeleteFile(TempWin);
      RaiseException('Orijinal data.win yedeklenemedi. Kurulum durduruldu.');
    end;

    if not FileCopy(TempWin, DataWin, True) then
    begin
      FileCopy(BackupWin, DataWin, True);
      DeleteFile(TempWin);
      RaiseException('Yamalı dosya yerleştirilemedi. Orijinal dosya geri yüklenmeye çalışıldı.');
    end;

    DeleteFile(TempWin);
  end;
end;
