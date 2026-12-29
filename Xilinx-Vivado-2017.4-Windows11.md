# Xilinx Vivado HL WebPACK 2017.4 (2017.4.1) на Windows 11 x64

**Рабочий вариант от 29 декабря 2026 года** · Windows 11 (25H2), сборка 26200 · нативная установка без виртуальной машины (совместно с ISE 14.7 в `C:\Xilinx`).

На первом ПК проверены и открываются **Vivado 2017.4.1 x64**, **Xilinx SDK 2017.4** и **Vivado HLS 2017.4.1**. Контрольный проект для Artix-7 `XC7A35T-1CPG236C` прошёл поведенческую симуляцию `XSIM`, синтез, размещение, трассировку, проверку `DRC` и генерацию `blink.bit`; кросс-компиляторы SDK (`arm-none-eabi-gcc`, `aarch64-none-elf-gcc`, `mb-gcc`) собрали объектные файлы без ошибок. Официально Windows 11 поддерживается Xilinx/AMD только начиная с Vivado 2022.2.

## Готовый запрос для ИИ-ассистента на втором ПК

Откройте локальный репозиторий [terminal-configs](https://github.com/mkurein/terminal-configs), обновите `main` и отправьте текст ниже. [Запускатель и установщик](windows/xilinx-vivado-2017.4/Vivado2017.4-Win11.cmd) хранится в репозитории. Офлайн-архивы Xilinx и архив NI храните вне Git.

> Настрой на этом компьютере с Windows 11 Xilinx Vivado HL WebPACK 2017.4 с обновлением 2017.4.1 и SDK по инструкции `Xilinx-Vivado-2017.4-Windows11.md`. Сначала проверь фактические пути, свободное место и типы дисков (NVMe/USB), установленные версии в `C:\Xilinx` (если рядом стоит ISE 14.7 — сохрани её и её драйверы), пакеты VC++ v14 (2015–2022) и наличие `7-Zip`. Если Vivado 2017.4 ещё не установлена, найди офлайн-архивы `Xilinx_Vivado_SDK_2017.4_1216_1.tar.gz` и `Xilinx_Vivado_SDx_Update_2017.4.1_0131_1.tar.gz`, сверь их SHA-256, распакуй временные файлы на быстрый диск вне системного `C:` (если есть второй NVMe) и выполни пакетную установку `Vivado HL WebPACK` + `SDK` + `2017.4.1` в `C:\Xilinx` без старых кабельных драйверов и WebTalk. Не используй сторонние генераторы ключей/патчи и не публикуй ключи: редакция WebPACK работает официально без файла лицензии.
>
> Для настройки и проверки скопируй `windows/xilinx-vivado-2017.4/Vivado2017.4-Win11.cmd` в отдельную рабочую папку вне Git (положи рядом `xilinx-ise-win10-hang-hotfix.zip`, если на ПК ещё не настраивалась `ISE147-Win11.cmd`). Не меняй файлы внутри `C:\Xilinx` и системные DLL в `System32`, не отключай изоляцию ядра (HVCI) и не меняй прокси. Запусти скопированный CMD, проверь фикс `ids_lite` (`ngc2edif`), компиляторы SDK (`arm-none-eabi-gcc`, `aarch64-none-elf-gcc`, `mb-gcc`), симуляцию `XSIM` и полный маршрут Artix-7 `xc7a35tcpg236-1` до `blink.bit` с проверкой `WNS >= 0` и `DRC = 0`. Ничего не прошивай. Создай и проверь ярлыки `Vivado 2017.4 Win11`, `Xilinx SDK 2017.4 Win11` и `Vivado HLS 2017.4 Win11`, убедись в открытии главных окон и очисти временные распакованные папки установки. В конце укажи рабочие ярлыки, итог сборки и статус драйверов кабеля.

## 1. Что перенести на другой компьютер

Специальную сборку Vivado 2017.4 «под Windows 10/11» искать не нужно — у Xilinx/AMD её нет, а старый веб-инсталлятор 2017.4 больше не авторизуется из-за устаревшего TLS. Используйте полный офлайн-архив **All-OS Single-File Download (SFD)** и накопительный патч **2017.4.1**.

Создайте рабочую папку вне Git на диске с достаточным свободным местом (~45 ГБ на время распаковки, лучше на быстром внутреннем NVMe), например `D:\FPGA\Setup`. Скопируйте туда [Vivado2017.4-Win11.cmd](windows/xilinx-vivado-2017.4/Vivado2017.4-Win11.cmd).

| Файл | Назначение и где взять |
|---|---|
| `Vivado2017.4-Win11.cmd` | Из папки `windows/xilinx-vivado-2017.4`. Умеет сам выполнить тихую пакетную установку `2017.4` + `2017.4.1` (если Vivado ещё не стоит) и настраивает окружение, ярлыки и контрольный тест. |
| `Xilinx_Vivado_SDK_2017.4_1216_1.tar.gz` | Полный офлайн-дистрибутив Vivado + SDK 2017.4 (16,2 ГБ) с внешнего носителя или из [архива AMD](https://www.amd.com/en/support/downloads/adaptive-socs-and-fpgas/vivado-design-tools/archive.html). Положите рядом с CMD или в `Downloads`. |
| `Xilinx_Vivado_SDx_Update_2017.4.1_0131_1.tar.gz` | Официальное обновление `2017.4.1` (4,8 ГБ, сборка `2117270`). Рекомендуется положить рядом с базовым архивом — скрипт накатит его автоматически. |
| `xilinx-ise-win10-hang-hotfix.zip` | Из раздела **Attachments** [статьи NI](https://knowledge.ni.com/KnowledgeArticleDetails?id=kA0VU0000008pq90AA&l=en-US). Нужен для исправления зависания утилит `ids_lite\ISE` внутри Vivado на Windows 11. Если на этом ПК уже выполнялся `ISE147-Win11.cmd`, архив не обязателен — скрипт автоматически возьмёт проверенную DLL из `%LOCALAPPDATA%\ISE147\Win11\nt64`. |
| `Xilinx.lic` *(необязательно)* | Начиная с Vivado 2016.1 редакция **Vivado HL WebPACK** работает со всеми WebPACK-чипами **без файла лицензии**. Свой официальный `.lic` кладите рядом с CMD только если используете платные IP-ядра или старшие кристаллы вне списка WebPACK. |

## 2. Установка с нуля

1. Убедитесь, что в системе установлены пакеты **Microsoft Visual C++ 2015–2022 Redistributable (v14) x86 и x64** и желательно архиватор **7-Zip x64** (`C:\Program Files\7-Zip\7z.exe` ускоряет потоковую распаковку `.tar.gz` до ~35–40 секунд; без него скрипт использует штатный `tar.exe` Windows 11). На `C:\` требуется около **27–30 ГБ** свободного места под `C:\Xilinx\Vivado\2017.4`, `SDK\2017.4` и `DocNav`.
2. **Вариант А — полностью автоматическая пакетная установка (рекомендуется):**
   - Положите `Vivado2017.4-Win11.cmd`, оба `.tar.gz` и `xilinx-ise-win10-hang-hotfix.zip` в рабочую папку вне Git и запустите `Vivado2017.4-Win11.cmd`.
   - Скрипт сверит SHA-256 архивов, распакует их во временный каталог, запросит повышение прав (UAC) только для пакетных вызовов `xsetup.bat --batch Install` и `xsetup.bat --batch Update` (без зависающего Java-GUI, старых кабельных драйверов и WebTalk), удалит временную распаковку и сразу перейдёт к настройке профиля и тесту.
3. **Вариант Б — если Vivado 2017.4 / 2017.4.1 уже установлена в `C:\Xilinx`:**
   - При ручной установке распакуйте архивы через **7-Zip** в короткий путь (например `D:\VivadoSetup`, не используйте встроенный Проводник для вложенного `.tar.gz`), установите **Vivado HL WebPACK** с `SDK` в `C:\Xilinx`, снимите флажок **Install Cable Drivers**, затем установите обновление `2017.4.1`.
   - Признаки успешной установки в `C:\Xilinx\.xinstall\Vivado_2017.4\xinstall.log`: `Installation completed successfully.` и `Update completed successfully.`.
   - После этого войдите под обычной учётной записью и дважды щёлкните `Vivado2017.4-Win11.cmd` (права администратора для настройки и теста не нужны).

## 3. Как проверить результат

По завершении рядом со скриптом появится журнал `Vivado2017.4-result.log`. Ищите в нём последовательно:
- `ids_lite OK`
- `SDK GCC OK`
- `Vivado v2017.4.1 (64-bit)` и семь строк `PART_OK`
- `XSIM_PASS: led=1`
- `Synthesis OK`
- `TIMING_WNS_NS:` (положительное значение, на первом ПК `5.876`)
- `BITSTREAM OK (2192115 bytes)`
- `DONE`

| Ярлык на рабочем столе | Назначение |
|---|---|
| **Vivado 2017.4 Win11** | Основная среда Vivado `v2017.4.1` (64-bit). Открывайте проекты `.xpr` через неё. |
| **Xilinx SDK 2017.4 Win11** | Среда Eclipse SDK `2017.4` для Zynq-7000, Zynq UltraScale+ и MicroBlaze. |
| **Vivado HLS 2017.4 Win11** | Среда высокоуровневого синтеза Vivado HLS `v2017.4.1` (C/C++/SystemC). |

Штатные ярлыки без суффикса `Win11` обходят оверлей `XILINX_PATH` и очистку переменных окружения. Для командной строки SDK учитывайте, что `xsdk.bat` принимает путь к рабочей области через ключ `-workspace <путь>` (ключ Eclipse `-data` напрямую в `xsdk.bat` не поддерживается; для передачи флагов Eclipse используйте `-eclipseargs`).

## 4. Контрольный проект Artix-7

Скрипт создаёт изолированную папку `%LOCALAPPDATA%\Vivado2017_4\Win11\test-…` (точный путь пишется в `Vivado2017.4-result.log`) и проверяет весь маршрут без физической платы на кристалле **Artix-7 `XC7A35T-1CPG236C`**:

| Этап | Что проверяется | Результат на первом ПК |
|---|---|---|
| `ids_lite` (`ngc2edif`) | Отсутствие зависания SmartHeap на Windows 11 | Завершается мгновенно без зависания (`ids_lite OK`). |
| SDK GCC (`A9` / `A53` / `MB`) | `arm-none-eabi-gcc`, `aarch64-none-elf-gcc`, `mb-gcc` | `hello_a9.o`, `hello_a53.o`, `hello_mb.o` собраны (`SDK GCC OK`). |
| База семейств ПЛИС/SoC | `Artix-7`, `Spartan-7`, `Kintex-7`, `Zynq-7000`, `Kintex US/US+`, `Zynq US+` | Все 7 кристаллов найдены (`PART_OK`). |
| Поведенческая симуляция | `xvlog` → `xelab` → `xsim` (`tb_blink`) | `XSIM_PASS: led=1` (~10 с). |
| Синтез и имплементация | `synth_design` → `opt_design` → `place_design` → `route_design` | `23` LUT, `25` FF, `WNS = +5.876 ns` (100 МГц), `DRC Violations = 0`. |
| Генерация битстрима | `write_bitstream` (`blink.bit`) | `2 192 115` байт, `BITSTREAM OK`. |

**Не прошивайте этот тестовый `blink.bit` в произвольную плату.** Ограничения `blink.xdc` (`W5`, `U18`, `U16`, `LVCMOS33`) заданы только для проверки полного цикла трассировки и `DRC`; для реальной платы используйте её собственный `.xdc`.

## 5. Что меняет запускатель и особенности Windows 11

- **Исправление зависаний `ids_lite` без правки `C:\Xilinx`:** сам синтезатор Vivado 2017.4 не зависит от старого SmartHeap, но встроенное поддерево `C:\Xilinx\Vivado\2017.4\ids_lite\ISE\lib\nt64\libPortability.dll` (вызываемое при импорте `.ngc`, в `updatemem`/`data2mem` и ряде сервисных утилит) на Windows 11 зависает в бесконечном цикле. Запускатель кладёт проверенную 64-битную DLL NI в `%LOCALAPPDATA%\Vivado2017_4\Win11\lib\win64.o\libPortability.dll` и задаёт штатную переменную оверлея `XILINX_PATH=%LOCALAPPDATA%\Vivado2017_4\Win11`, благодаря чему `loader.bat` ставит этот каталог первым в `RDI_LIBDIR` при любом рабочем каталоге проекта.
- **Мирное сосуществование с ISE 14.7 и PowerShell 7:** перед запуском очищаются унаследованные переменные `XILINX`, `MYXILINX` и `PSModulePath` (чтобы вызовы из PowerShell 7 не ломали модули Windows PowerShell 5.1), а также выставляется `XIL_PA_NO_REDIST_CHECK=1`.
- **Отключение лишнего автозапуска `Xilinx Information Center`:** инсталлятор 2017.4 кладёт ярлык `Xilinx Information Center.lnk` в автозагрузку Windows (`%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup`). Скрипт удаляет его из `Startup` (оставляя в меню «Пуск»), чтобы устаревший Java-агент 2017 года не висел в фоне и не обращался к закрытым серверам обновлений.
- **Кабельные драйверы JTAG (HVCI / Memory Integrity и совместная работа с ISE 14.7):**
  - В пакетном конфиге автоматическая установка драйверов отключена намеренно: штатный `install_drivers_wrapper.bat` без параметров на Windows 10/11 вызывает `uninstall_jungo.bat` (удаляя драйвер `windrvr6` от ISE 14.7) и может задерживать этап `Final Processing`.
  - Если ранее ставилась ISE 14.7, в `C:\Windows\System32\dpcomm.dll` оказывается старый пакет **Digilent Software 1.0.204** (2013 г.), с которым `hw_server` Vivado 2017.4 выводит предупреждение `cannot find symbol ftdimgr_lock in library dpcomm.dll`. Для прошивки плат с JTAG от **Digilent** (Basys 3, Arty, Nexys, Zybo, ZedBoard и др.) запустите от имени администратора `C:\Xilinx\Vivado\2017.4\data\xicom\cable_drivers\nt64\digilent\install_digilent.exe` (или установите свежий **Digilent Adept 2 Runtime** с сайта Digilent) — он работает при включённой изоляции ядра (**Memory Integrity / HVCI = On**) и обратно совместим с ISE 14.7.
  - Для кабеля **Xilinx Platform Cable USB II** на Windows 11 предусмотрен подписанный WinUSB-драйвер (без старого `windrvr6.sys`): при необходимости запустите от имени администратора `C:\Xilinx\Vivado\2017.4\data\xicom\cable_drivers\nt64\dlc10_win10\install_xpcwinusb.bat`.

### Если что-то пошло не так

| Симптом | Действие |
|---|---|
| Ручной GUI-установщик зависает на `Final Processing` | В диспетчере задач завершите дочерний `vcredist_x64.exe` / `xvcredist.exe` или используйте пакетную установку через `Vivado2017.4-Win11.cmd`. |
| Зависание при конвертации `.ngc` или вызове утилит `ids_lite` | Убедитесь, что запуск выполнен через ярлык `Vivado 2017.4 Win11` и в `%LOCALAPPDATA%\Vivado2017_4\Win11\lib\win64.o\libPortability.dll` лежит DLL NI. |
| `xsdk.bat` закрывается с `unrecognised option '-data'` | Используйте ключ `-workspace <путь>` вместо `-data <путь>`. |
| `hw_server` пишет `cannot find symbol ftdimgr_lock in library dpcomm.dll` | Обновите Digilent Adept Runtime через `C:\Xilinx\Vivado\2017.4\data\xicom\cable_drivers\nt64\digilent\install_digilent.exe` от имени администратора. |
| Долгая установка (~15–18 минут) | Архив содержит ~158 000 мелких файлов в 402 `.xz`-модулях; распаковывайте исходный `.tar.gz` на внутреннем NVMe-диске, прогресс виден в `%USERPROFILE%\.Xilinx\xinstall\xinstall_*.log`. |

Для отката настроек пользователя достаточно удалить три ярлыка `… Win11` с рабочего стола и каталог `%LOCALAPPDATA%\Vivado2017_4\Win11` — сама установка в `C:\Xilinx` остаётся нетронутой.

## 6. Проверка файлов

В PowerShell проверьте контрольные суммы командой `Get-FileHash -Algorithm SHA256 -LiteralPath .\имя_файла`:

| Файл | Размер (байт) | SHA-256 |
|---|---:|---|
| `Xilinx_Vivado_SDK_2017.4_1216_1.tar.gz` | `17 367 136 047` | `AA2A7C09F8FE37A178B41CCBBFD8BEE697ACA2E547EF6D38E3AA36599853EB5C` |
| `Xilinx_Vivado_SDx_Update_2017.4.1_0131_1.tar.gz` | `5 166 937 601` | `85B0B9DF1FB469885A1F655D0F27A912514FF712E7AC6089D455F905BDA22E29` |
| `xilinx-ise-win10-hang-hotfix.zip` | архив NI | `9CF48F4E08E54194CB01F6751FADF59C442F3E2B88BB93891B50087258C54703` |
| `libPortability.dll` (NI x64) | из `nt64/` архива NI | `F31D61BAE911A382DF552EE477B07F52729FC65B414F85617188591147BFA1E6` |
