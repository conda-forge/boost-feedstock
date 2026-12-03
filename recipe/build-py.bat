@echo on

:: python 3.15 moved the windows headers from %PREFIX%\include into
:: %PREFIX%\include\python; ask python rather than hard-coding either layout
"%PYTHON%" -c "import sysconfig; print(sysconfig.get_config_var('INCLUDEPY'))" > py_include.txt
if %ERRORLEVEL% neq 0 exit 1
set /p PY_INC=<py_include.txt
del py_include.txt

:: Write python configuration, see https://github.com/boostorg/build/issues/194
@echo using python > user-config.jam
if "%is_freethreading%" == "true" (
    @echo : %PY_VER%t >> user-config.jam
) else (
    @echo : %PY_VER% >> user-config.jam
)
@echo : %PYTHON:\=\\% >> user-config.jam
@echo : %PY_INC:\=\\% >> user-config.jam
@echo : %PREFIX:\=\\%\\libs >> user-config.jam
@echo ; >> user-config.jam
xcopy /Y user-config.jam %USERPROFILE%

:: the above echos don't show up in the logs; show content for ease of debugging
type user-config.jam

:: clean up directory from bld.bat and reuse b2 built there
rmdir /s /q temp_prefix

mkdir build-py

:: Build step
.\b2 install ^
    --build-dir=build-py ^
    --prefix=%LIBRARY_PREFIX% ^
    toolset=msvc-%VS_MAJOR%.0 ^
    address-model=%ARCH% ^
    variant=release ^
    threading=multi ^
    link=shared ^
    cxxstd=20 ^
    --layout=system ^
    --with-python ^
    -j%CPU_COUNT%
if %ERRORLEVEL% neq 0 exit 1

:: clean up between builds for different python versions/implementations
rmdir /s /q build-py

:: b2 already installs dll's directly under LIBRARY_BIN (not LIBRARY_LIB), so
:: no move is needed here.

:: remove CMake metadata from libboost-python; save it for libboost-python-dev
:: needs to be done separately per python version & implementation
mkdir %SRC_DIR%\cf_%PY_VER%_%is_freethreading%_cmake
move %LIBRARY_LIB%\cmake\boost_python-%PKG_VERSION% %SRC_DIR%\cf_%PY_VER%_%is_freethreading%_cmake\
move %LIBRARY_LIB%\cmake\boost_numpy-%PKG_VERSION% %SRC_DIR%\cf_%PY_VER%_%is_freethreading%_cmake\
