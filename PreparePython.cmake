set(PYTHON_EXE "${PYTHON_DIR}/python.exe")

if(NOT EXISTS "${PYTHON_EXE}")
    message(FATAL_ERROR "Python executable not found: ${PYTHON_EXE}")
endif()

message(STATUS "Preparing Python Embedded environment...")

set(GET_PIP "${PYTHON_DIR}/get-pip.py")
set(MODULE_DIR "${PYTHON_DIR}/Lib/site-packages")

file(MAKE_DIRECTORY "${MODULE_DIR}")

# Download pip bootstrap script
file(DOWNLOAD
    "https://bootstrap.pypa.io/get-pip.py"
    "${GET_PIP}"
    TLS_VERIFY ON
    STATUS DOWNLOAD_STATUS
)

list(GET DOWNLOAD_STATUS 0 DOWNLOAD_ERROR)

if(NOT DOWNLOAD_ERROR EQUAL 0)
    message(FATAL_ERROR "Cannot download get-pip.py: ${DOWNLOAD_STATUS}")
endif()

# Sanitize environment: do not inherit MSYS2 Python configuration
#set(CLEAN_PATH
#    "${PYTHON_DIR};$ENV{SystemRoot}/System32;$ENV{SystemRoot}"
#)

#set(CLEAN_ENV
#    "${CMAKE_COMMAND}" -E env
#    "--unset=PYTHONHOME"
#    "--unset=PYTHONPATH"
#    "--unset=PYTHONUSERBASE"
#    "--unset=VIRTUAL_ENV"
#    "--unset=MSYSTEM"
#    "--unset=MINGW_PREFIX"
#    "--unset=MSYS"
#    "--unset=MSYS2_PATH_TYPE"
#    "PATH=${CLEAN_PATH}"
#)

# Bootstrap pip
execute_process(
    COMMAND
        "${CMAKE_COMMAND}" -E env
        "--unset=PYTHONHOME"
        "--unset=PYTHONPATH"
        "--unset=PYTHONUSERBASE"
        "--unset=VIRTUAL_ENV"
        "--unset=MSYSTEM"
        "--unset=MINGW_PREFIX"
        "--unset=MSYS"
        "--unset=MSYS2_PATH_TYPE"
        "PATH=${PYTHON_DIR};$ENV{SystemRoot}/System32;$ENV{SystemRoot}"
        "${PYTHON_EXE}"
        "${GET_PIP}"
    RESULT_VARIABLE RESULT
    OUTPUT_VARIABLE PIP_OUTPUT
    ERROR_VARIABLE PIP_ERROR
)

if(NOT RESULT EQUAL 0)
    message(FATAL_ERROR
        "pip installation failed: ${RESULT}\n"
        "Output: ${PIP_OUTPUT}\n"
        "Error: ${PIP_ERROR}"
    )
endif()

# Install pinned Python packages
execute_process(
    COMMAND
        "${CMAKE_COMMAND}" -E env
        "--unset=PYTHONHOME"
        "--unset=PYTHONPATH"
        "--unset=PYTHONUSERBASE"
        "--unset=VIRTUAL_ENV"
        "--unset=MSYSTEM"
        "--unset=MINGW_PREFIX"
        "--unset=MSYS"
        "--unset=MSYS2_PATH_TYPE"
        "PATH=${PYTHON_DIR};$ENV{SystemRoot}/System32;$ENV{SystemRoot}"
        "${PYTHON_EXE}"
        -m pip install
        --disable-pip-version-check
        --only-binary=:all:
        --no-compile
        --target "${MODULE_DIR}"
        -r "${REQUIREMENTS}"
    RESULT_VARIABLE RESULT
)

if(NOT RESULT EQUAL 0)
    message(FATAL_ERROR "Python packages installation failed: ${RESULT}")
endif()

# Verify NumPy
execute_process(
    COMMAND
        "${CMAKE_COMMAND}" -E env
        "--unset=PYTHONHOME"
        "--unset=PYTHONPATH"
        "--unset=PYTHONUSERBASE"
        "--unset=VIRTUAL_ENV"
        "--unset=MSYSTEM"
        "--unset=MINGW_PREFIX"
        "--unset=MSYS"
        "--unset=MSYS2_PATH_TYPE"
        "PATH=${PYTHON_DIR};$ENV{SystemRoot}/System32;$ENV{SystemRoot}"
        "${PYTHON_EXE}"
        -c
        "import sys; sys.path.insert(0, r'${MODULE_DIR}'); import numpy; print('NumPy', numpy.__version__)"
    RESULT_VARIABLE RESULT
)

if(NOT RESULT EQUAL 0)
    message(FATAL_ERROR "NumPy verification failed")
endif()

message(STATUS "Python Embedded environment successfully prepared")
