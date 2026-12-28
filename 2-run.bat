@echo off
rem Builds Order Desk with the C# compiler that comes with Windows, then opens it.
cd /d "%~dp0"
set "CSC=%WINDIR%\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
if not exist "%CSC%" set "CSC=%WINDIR%\Microsoft.NET\Framework\v4.0.30319\csc.exe"
if not exist "%CSC%" (
  echo The .NET Framework 4 compiler was not found on this computer.
  pause
  exit /b 1
)
if not exist bin mkdir bin
"%CSC%" /nologo /target:winexe /out:bin\OrderDesk.exe /r:System.dll /r:System.Core.dll /r:System.Data.dll /r:System.Xml.dll /r:System.Drawing.dll /r:System.Windows.Forms.dll /r:System.Configuration.dll /recurse:src\*.cs
if errorlevel 1 (
  pause
  exit /b 1
)
copy /y OrderDesk.config bin\OrderDesk.exe.config >nul
start "" bin\OrderDesk.exe
