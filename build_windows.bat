@echo off
REM Builds the four CUDA packages natively on Windows and installs them into one Python environment.
REM   build_windows.bat C:\path\to\env\python.exe
REM Needs: Visual Studio 2019 Build Tools (C++), a Windows SDK, and torch with ninja in that environment.
REM   PCD_CUDA_HOME    the CUDA compiler of the same version as torch's (12.8 for cu128). By default, the one conda put in
REM                    that environment: conda install -c conda-forge cuda-nvcc=12.8 cuda-cudart-dev=12.8 cuda-cccl=12.8
REM   CUDA_LIB_HEADERS an installed toolkit's include folder, for the cuBLAS, cuSPARSE and cuSOLVER headers that torch
REM                    names and a compiler-only folder lacks. They are only declared here, never called.
setlocal
if "%~1"=="" (echo Usage: build_windows.bat path\to\python.exe & exit /b 1)
set "PY=%~f1"
set "ROOT=%~dp0"
if not defined PCD_CUDA_HOME for %%d in ("%PY%") do set "PCD_CUDA_HOME=%%~dpdLibrary"
REM A machine-wide CUDA_HOME can name another version, so it is replaced here.
set "CUDA_HOME=%PCD_CUDA_HOME%"
if not defined CUDA_LIB_HEADERS set "CUDA_LIB_HEADERS=%ProgramFiles%\NVIDIA GPU Computing Toolkit\CUDA\v13.0\include"
if not defined TORCH_CUDA_ARCH_LIST set "TORCH_CUDA_ARCH_LIST=12.0"
if not defined VCVARS set "VCVARS=%ProgramFiles(x86)%\Microsoft Visual Studio\2019\BuildTools\VC\Auxiliary\Build\vcvars64.bat"
if not exist "%CUDA_HOME%\bin\nvcc.exe" (echo ERROR: no nvcc.exe in %CUDA_HOME%\bin & exit /b 1)

set "PATH=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer;%PATH%"
call "%VCVARS%" >nul || (echo ERROR: vcvars64.bat failed & exit /b 1)

set "HDR=%TEMP%\pcd_metrics_headers"
if not exist "%HDR%" mkdir "%HDR%"
for %%f in (cublas.h cublas_v2.h cublas_api.h cublasLt.h cusparse.h cusparse_v2.h cusolver_common.h cusolverDn.h cusolverSp.h cuComplex.h) do (
    if not exist "%CUDA_HOME%\include\%%f" copy /y "%CUDA_LIB_HEADERS%\%%f" "%HDR%\%%f" >nul || (echo ERROR: %%f not found & exit /b 1)
)
REM CUDA 13's cuSOLVER header names a type that the 12.8 headers do not have.
if exist "%HDR%\cusolverDn.h" (
    echo typedef int cudaEmulationStrategy_t;> "%HDR%\_t.h"
    copy /y /b "%HDR%\_t.h" + "%HDR%\cusolverDn.h" "%HDR%\_n.h" >nul
    move /y "%HDR%\_n.h" "%HDR%\cusolverDn.h" >nul
)
set "CUDA_PATH=%CUDA_HOME%"
set "INCLUDE=%INCLUDE%;%HDR%"
set "LIB=%LIB%;%CUDA_HOME%\lib;%CUDA_HOME%\lib\x64"
for %%d in ("%PY%") do set "PATH=%CUDA_HOME%\bin;%%~dpdScripts;%PATH%"
set DISTUTILS_USE_SDK=1
set PYTHONNOUSERSITE=1

for %%d in (MSN__emd PointFlow__pytorch_structural_losses daerduoCarey__PyTorchEMD ThibaultGROUEIX__ChamferDistancePytorch\chamfer3D) do (
    echo === %%d
    "%PY%" -m pip install --no-build-isolation --no-deps --force-reinstall "%ROOT%sources\modified\%%d" || exit /b 1
)
echo === wrapper
"%PY%" -m pip install --no-build-isolation --no-deps --force-reinstall "%ROOT%." || exit /b 1
echo The four packages and the wrapper are installed.
