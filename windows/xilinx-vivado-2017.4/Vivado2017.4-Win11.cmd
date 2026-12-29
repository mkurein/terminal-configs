@echo off
setlocal EnableExtensions DisableDelayedExpansion
set "PSModulePath="

set "XROOT=C:\Xilinx"
set "VROOT=%XROOT%\Vivado\2017.4"
set "SROOT=%XROOT%\SDK\2017.4"
set "APP=%LOCALAPPDATA%\Vivado2017_4\Win11"
set "PATCH=%APP%\lib\win64.o"
set "SOURCE=%~f0"
set "SCRIPT_DIR=%~dp0"
set "LOG=%~dp0Vivado2017.4-result.log"
set "NOPAUSE=0"

if /i "%~1"=="vivado" goto env
if /i "%~1"=="sdk" goto env
if /i "%~1"=="hls" goto env
if /i "%~1"=="nopause" set "NOPAUSE=1"

echo Setup %DATE% %TIME% >"%LOG%"

if exist "%VROOT%\settings64.bat" goto post_install

echo Vivado 2017.4 not found in %VROOT%. Checking offline archives... >>"%LOG%"
set "TAR_BASE=%~dp0Xilinx_Vivado_SDK_2017.4_1216_1.tar.gz"
if not exist "%TAR_BASE%" set "TAR_BASE=%USERPROFILE%\Downloads\Xilinx_Vivado_SDK_2017.4_1216_1.tar.gz"
if not exist "%TAR_BASE%" (
    echo Missing %VROOT%\settings64.bat and offline archive Xilinx_Vivado_SDK_2017.4_1216_1.tar.gz >>"%LOG%"
    goto failed
)
set "TAR_UPD=%~dp0Xilinx_Vivado_SDx_Update_2017.4.1_0131_1.tar.gz"
if not exist "%TAR_UPD%" if exist "%USERPROFILE%\Downloads\Xilinx_Vivado_SDx_Update_2017.4.1_0131_1.tar.gz" set "TAR_UPD=%USERPROFILE%\Downloads\Xilinx_Vivado_SDx_Update_2017.4.1_0131_1.tar.gz"

echo Verifying SHA-256 of Vivado 2017.4 archive (16.2 GB)...
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop';if((Get-FileHash -LiteralPath $env:TAR_BASE -Algorithm SHA256).Hash -ne 'AA2A7C09F8FE37A178B41CCBBFD8BEE697ACA2E547EF6D38E3AA36599853EB5C'){throw 'Wrong Vivado 2017.4 archive hash'}; 'Base archive SHA-256 OK'" >>"%LOG%" 2>&1
if errorlevel 1 goto failed

if exist "%TAR_UPD%" (
    echo Verifying SHA-256 of Update 2017.4.1 archive (4.8 GB)...
    powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop';if((Get-FileHash -LiteralPath $env:TAR_UPD -Algorithm SHA256).Hash -ne '85B0B9DF1FB469885A1F655D0F27A912514FF712E7AC6089D455F905BDA22E29'){throw 'Wrong Update 2017.4.1 archive hash'}; 'Update archive SHA-256 OK'" >>"%LOG%" 2>&1
    if errorlevel 1 goto failed
)

set "STAGE=%TEMP%\VivadoSetup_%RANDOM%"
mkdir "%STAGE%\base" "%STAGE%\upd" 2>nul
echo Extracting Vivado 2017.4 archive to %STAGE%...
if exist "%ProgramFiles%\7-Zip\7z.exe" (
    "%ComSpec%" /d /c ""%ProgramFiles%\7-Zip\7z.exe" x "%TAR_BASE%" -so | "%ProgramFiles%\7-Zip\7z.exe" x -aoa -si -ttar -o"%STAGE%\base" -bso0 -bsp0" >>"%LOG%" 2>&1
) else (
    tar.exe -xzf "%TAR_BASE%" -C "%STAGE%\base" >>"%LOG%" 2>&1
)
if errorlevel 1 goto failed

(
echo Edition=Vivado HL WebPACK
echo Destination=%XROOT%
echo Modules=DocNav:1,Kintex UltraScale:1,Virtex UltraScale+ HBM ES:0,Spartan-7:1,Artix-7:1,Kintex UltraScale+ ES:0,Model Composer:0,ARM Cortex-A53:1,Zynq UltraScale+ MPSoC:1,Zynq-7000:1,SDK Core Tools:1,ARM Cortex-A9:1,ARM Cortex R5:1,Virtex UltraScale+ ES:0,Zynq UltraScale+ MPSoC ES:0,System Generator for DSP:0,Kintex-7:1,Kintex UltraScale+:1,MicroBlaze:1
echo InstallOptions=Enable WebTalk for SDK to send usage statistics to Xilinx:0,Install Cable Drivers ^(You MUST disconnect all Xilinx Platform Cable USB II cables before proceeding^):0
echo CreateProgramGroupShortcuts=1
echo ProgramGroupFolder=Xilinx Design Tools
echo CreateShortcutsForAllUsers=0
echo CreateDesktopShortcuts=1
echo CreateFileAssociation=1
) >"%STAGE%\install_config.txt"

echo Running Vivado HL WebPACK 2017.4 batch install (10-18 min)...
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop';$bat=Join-Path $env:STAGE 'base\Xilinx_Vivado_SDK_2017.4_1216_1\bin\xsetup.bat';$cfg=Join-Path $env:STAGE 'install_config.txt';$p=Start-Process -FilePath 'cmd.exe' -ArgumentList ('/d /c call \"'+$bat+'\" --agree XilinxEULA,3rdPartyEULA,WebTalkTerms --batch Install --config \"'+$cfg+'\"') -Verb RunAs -WindowStyle Hidden -PassThru -Wait;if($p.ExitCode -ne 0){throw ('Install failed: '+$p.ExitCode)};'Base 2017.4 install OK'" >>"%LOG%" 2>&1
if errorlevel 1 goto failed

if exist "%TAR_UPD%" (
    echo Extracting and applying Update 2017.4.1 (3-5 min)...
    if exist "%ProgramFiles%\7-Zip\7z.exe" (
        "%ComSpec%" /d /c ""%ProgramFiles%\7-Zip\7z.exe" x "%TAR_UPD%" -so | "%ProgramFiles%\7-Zip\7z.exe" x -aoa -si -ttar -o"%STAGE%\upd" -bso0 -bsp0" >>"%LOG%" 2>&1
    ) else (
        tar.exe -xzf "%TAR_UPD%" -C "%STAGE%\upd" >>"%LOG%" 2>&1
    )
    if errorlevel 1 goto failed
    (
    echo Edition=Vivado HL WebPACK
    echo Destination=%XROOT%
    echo Modules=Kintex UltraScale:1,Kintex-7:1,Virtex UltraScale+ HBM ES:0,Kintex UltraScale+ ES:0,Model Composer:0,ARM Cortex-A53:1,Zynq-7000:1,Zynq UltraScale+ MPSoC:1,Spartan-7:1,SDK Core Tools:1,ARM Cortex-A9:1,ARM Cortex R5:1,Virtex UltraScale+ ES:0,Zynq UltraScale+ MPSoC ES:0,System Generator for DSP:0,Artix-7:1,Kintex UltraScale+:1,MicroBlaze:1
    echo InstallOptions=
    echo CreateProgramGroupShortcuts=1
    echo ProgramGroupFolder=Xilinx Design Tools
    echo CreateShortcutsForAllUsers=0
    echo CreateDesktopShortcuts=1
    echo CreateFileAssociation=1
    ) >"%STAGE%\update_config.txt"
    powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop';$bat=Join-Path $env:STAGE 'upd\Xilinx_Vivado_SDx_Update_2017.4.1_0131_1\bin\xsetup.bat';$cfg=Join-Path $env:STAGE 'update_config.txt';$p=Start-Process -FilePath 'cmd.exe' -ArgumentList ('/d /c call \"'+$bat+'\" --agree XilinxEULA,3rdPartyEULA,WebTalkTerms --batch Update --config \"'+$cfg+'\"') -Verb RunAs -WindowStyle Hidden -PassThru -Wait;if($p.ExitCode -ne 0){throw ('Update failed: '+$p.ExitCode)};'Update 2017.4.1 OK'" >>"%LOG%" 2>&1
    if errorlevel 1 goto failed
)
rmdir /s /q "%STAGE%" 2>nul

:post_install
if not exist "%VROOT%\settings64.bat" goto failed
if not exist "%PATCH%" mkdir "%PATCH%" || goto failed

if exist "%PATCH%\libPortability.dll" goto check_dll
if exist "%LOCALAPPDATA%\ISE147\Win11\nt64\libPortability.dll" (
    copy /y "%LOCALAPPDATA%\ISE147\Win11\nt64\libPortability.dll" "%PATCH%\libPortability.dll" >nul
    goto check_dll
)
set "ZIP=%USERPROFILE%\Downloads\xilinx-ise-win10-hang-hotfix.zip"
if exist "%~dp0xilinx-ise-win10-hang-hotfix.zip" set "ZIP=%~dp0xilinx-ise-win10-hang-hotfix.zip"
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop';if(!(Test-Path -LiteralPath $env:ZIP)){throw 'Missing xilinx-ise-win10-hang-hotfix.zip'};if((Get-FileHash -LiteralPath $env:ZIP -Algorithm SHA256).Hash -ne '9CF48F4E08E54194CB01F6751FADF59C442F3E2B88BB93891B50087258C54703'){throw 'Wrong NI archive'};Expand-Archive -LiteralPath $env:ZIP -DestinationPath $env:APP -Force;Copy-Item -LiteralPath ($env:APP+'\nt64\libPortability.dll') -Destination ($env:PATCH+'\libPortability.dll') -Force;'NI archive OK'" >>"%LOG%" 2>&1
if errorlevel 1 goto failed

:check_dll
if not exist "%APP%\Xilinx.lic" if exist "%~dp0Xilinx.lic" copy /-y "%~dp0Xilinx.lic" "%APP%\Xilinx.lic" >nul
if exist "%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\Xilinx Information Center.lnk" (
    del /f /q "%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\Xilinx Information Center.lnk" >nul 2>&1
    echo Removed XiC Startup shortcut >>"%LOG%"
)

:env
set "XILINX="
set "MYXILINX="
set "XIL_PA_NO_REDIST_CHECK=1"
set "XILINX_PATH=%APP%"
if not defined XILINXD_LICENSE_FILE if exist "%APP%\Xilinx.lic" set "XILINXD_LICENSE_FILE=%APP%\Xilinx.lic"
powershell.exe -NoProfile -Command "if((Get-FileHash -LiteralPath ($env:PATCH+'\libPortability.dll') -Algorithm SHA256).Hash -ne 'F31D61BAE911A382DF552EE477B07F52729FC65B414F85617188591147BFA1E6'){exit 1}" || goto failed
call "%VROOT%\settings64.bat"

if /i "%~1"=="vivado" goto launch_vivado
if /i "%~1"=="sdk" goto launch_sdk
if /i "%~1"=="hls" goto launch_hls

set "D=%APP%\test-%RANDOM%-%RANDOM%"
mkdir "%D%" || goto failed
cd /d "%D%" || goto failed
echo %D% >>"%LOG%"

echo Testing ids_lite SmartHeap fix (ngc2edif)...
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop';$env:PATH=$env:PATCH+';'+$env:VROOT+'\ids_lite\ISE\lib\nt64;'+$env:PATH;$p=Start-Process ($env:VROOT+'\ids_lite\ISE\bin\nt64\unwrapped\ngc2edif.exe') -ArgumentList '-help' -WorkingDirectory $env:D -WindowStyle Hidden -RedirectStandardOutput 'ngc2edif.out' -RedirectStandardError 'ngc2edif.err' -PassThru;$h=$p.Handle;if(!$p.WaitForExit(15000)){$p.Kill();throw 'ngc2edif TIMEOUT'};'ids_lite OK (exit '+$p.ExitCode+')'" >>"%LOG%" 2>&1
if errorlevel 1 goto status

echo Testing SDK cross-compilers (ARM A9, ARM A53, MicroBlaze)...
(
echo #include ^<stdint.h^>
echo volatile uint32_t acc = 0;
echo int main^(void^) { for ^(uint32_t i = 1; i ^<= 10; ++i^) acc += i; return ^(acc == 55^) ? 0 : 1; }
) >hello.c
arm-none-eabi-gcc -O2 -c hello.c -o hello_a9.o >>"%LOG%" 2>&1 || goto status
aarch64-none-elf-gcc -O2 -c hello.c -o hello_a53.o >>"%LOG%" 2>&1 || goto status
mb-gcc -O2 -c hello.c -o hello_mb.o >>"%LOG%" 2>&1 || goto status
echo SDK GCC OK >>"%LOG%"

echo Testing Vivado 2017.4 (XSIM + Synthesis + Routing + Bitstream on Artix-7)...
(
echo `timescale 1ns / 1ps
echo module blink #^(parameter integer DIV = 4^)^(input wire clk, input wire rst_n, output reg led^);
echo   reg [23:0] cnt;
echo   always @^(posedge clk^) if ^(!rst_n^) begin cnt ^<= 0; led ^<= 0; end else if ^(cnt == DIV - 1^) begin cnt ^<= 0; led ^<= ~led; end else cnt ^<= cnt + 1;
echo endmodule
) >blink.v
(
echo `timescale 1ns / 1ps
echo module tb_blink;
echo   reg clk = 0; reg rst_n = 0; wire led;
echo   blink #^(.DIV^(4^)^) dut^(.clk^(clk^), .rst_n^(rst_n^), .led^(led^)^);
echo   always #5 clk = ~clk;
echo   initial begin #25 rst_n = 1; #120; if ^(led === 1'b1 ^|^| led === 1'b0^) $display^("XSIM_PASS: led=%%b", led^); else $fatal^(1^); $finish; end
echo endmodule
) >tb_blink.v
(
echo set_property CFGBVS VCCO [current_design]
echo set_property CONFIG_VOLTAGE 3.3 [current_design]
echo set_property -dict { PACKAGE_PIN W5 IOSTANDARD LVCMOS33 } [get_ports clk]
echo create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports clk]
echo set_property -dict { PACKAGE_PIN U18 IOSTANDARD LVCMOS33 } [get_ports rst_n]
echo set_property -dict { PACKAGE_PIN U16 IOSTANDARD LVCMOS33 } [get_ports led]
) >blink.xdc
(
echo puts [version]
echo foreach p {xc7a35tcpg236-1 xc7s50csga324-1 xc7k70tfbv676-1 xc7z020clg400-1 xcku035-fbva676-1-c xcku3p-ffva676-1-e xczu3eg-sbva484-1-e} {
echo   if {[get_parts $p] eq ""} { error "MISSING_PART: $p" }
echo   puts "PART_OK: $p"
echo }
echo create_project blink_test ./proj -part xc7a35tcpg236-1 -force
echo add_files -norecurse ./blink.v
echo add_files -fileset constrs_1 -norecurse ./blink.xdc
echo add_files -fileset sim_1 -norecurse ./tb_blink.v
echo set_property top blink [current_fileset]
echo set_property top tb_blink [get_filesets sim_1]
echo launch_simulation
echo close_sim -force
echo synth_design -top blink -part xc7a35tcpg236-1
echo puts "Synthesis OK"
echo opt_design
echo place_design
echo route_design
echo report_utilization -file ./impl_util.rpt
echo report_timing_summary -file ./timing.rpt
echo report_drc -file ./drc.rpt
echo set wns [get_property SLACK [get_timing_paths -max_paths 1 -nworst 1 -setup]]
echo puts "TIMING_WNS_NS: $wns"
echo if {$wns ^< 0} { error "NEGATIVE_SLACK: $wns" }
echo write_bitstream -force ./blink.bit
echo if {![file exists ./blink.bit] ^|^| [file size ./blink.bit] == 0} { error "BITSTREAM_MISSING" }
echo puts "BITSTREAM OK ([file size ./blink.bit] bytes)"
echo close_project
echo exit 0
) >run_test.tcl

call "%VROOT%\bin\vivado.bat" -mode batch -nojournal -log "%D%\vivado_test.log" -source "%D%\run_test.tcl" >"%D%\vivado_out.log" 2>&1
if errorlevel 1 goto status
powershell.exe -NoProfile -Command "Select-String -Path ($env:D+'\vivado_test.log') -Pattern 'Vivado v2017|PART_OK|XSIM_PASS|Synthesis OK|TIMING_WNS_NS|BITSTREAM OK' | ForEach-Object { $_.Line }" >>"%LOG%" 2>&1
if not exist "%D%\blink.bit" goto status

copy /y "%SOURCE%" "%APP%\Vivado2017.4-Win11.cmd" >nul || goto failed
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop';$s=New-Object -ComObject WScript.Shell;$defs=@(@{n='Vivado 2017.4 Win11';a='vivado';i=$env:VROOT+'\doc\images\vivado_logo.ico,0';f=$env:VROOT+'\bin\unwrapped\win64.o\vvgl.exe,0'},@{n='Xilinx SDK 2017.4 Win11';a='sdk';i=$env:SROOT+'\eclipse\win64.o\eclipse.exe,0';f=$env:SROOT+'\eclipse\win64.o\eclipse.exe,0'},@{n='Vivado HLS 2017.4 Win11';a='hls';i=$env:VROOT+'\bin\unwrapped\win64.o\vivado_hls.exe,0';f=$env:VROOT+'\bin\unwrapped\win64.o\vivado_hls.exe,0'});foreach($d in $defs){$path=Join-Path ([Environment]::GetFolderPath('Desktop')) ($d.n+'.lnk');$l=$s.CreateShortcut($path);$l.TargetPath=$env:APP+'\Vivado2017.4-Win11.cmd';$l.Arguments=$d.a;$l.WorkingDirectory=$env:USERPROFILE;$l.WindowStyle=7;$ico=($d.i -split ',')[0];$l.IconLocation=if(Test-Path $ico){$d.i}else{$d.f};$l.Save();$d.n+' saved'}" >>"%LOG%" 2>&1
if errorlevel 1 goto failed

:status
if not exist "%D%\blink.bit" echo BUILD INCOMPLETE >>"%LOG%"
echo DONE >>"%LOG%"
type "%LOG%"
if "%NOPAUSE%"=="0" pause
if not exist "%D%\blink.bit" exit /b 1
exit /b 0

:launch_vivado
shift
start "" "%VROOT%\bin\unwrapped\win64.o\vvgl.exe" "%VROOT%\bin\vivado.bat" %1 %2 %3 %4 %5 %6 %7 %8 %9
exit /b 0

:launch_sdk
shift
start "Xilinx SDK 2017.4" /min "%ComSpec%" /d /c call "%SROOT%\bin\xsdk.bat" %1 %2 %3 %4 %5 %6 %7 %8 %9
exit /b 0

:launch_hls
shift
start "Vivado HLS 2017.4" /min "%ComSpec%" /d /c call "%VROOT%\bin\vivado_hls.bat" %1 %2 %3 %4 %5 %6 %7 %8 %9
exit /b 0

:failed
echo Setup or test failed. See Vivado2017.4-result.log
if exist "%LOG%" type "%LOG%"
if "%NOPAUSE%"=="0" pause
exit /b 1
