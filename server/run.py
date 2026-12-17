# Starts the server with one command, on any operating system.
# First time: creates a virtual environment and installs the packages.
# The environment lives outside the project: ~/.venvs/tirgul8
import os
import platform
import subprocess
import sys
import venv

HERE = os.path.dirname(os.path.abspath(__file__))
VENV = os.path.join(os.path.expanduser("~"), ".venvs", "tirgul8")
if os.name == "nt":
    PY = os.path.join(VENV, "Scripts", "python.exe")
else:
    PY = os.path.join(VENV, "bin", "python")

# 1. Virtual environment: create it only if it is missing
if not os.path.exists(PY):
    print("1/3  Creating a virtual environment:", VENV)
    try:
        venv.create(VENV, with_pip=True)
    except Exception:
        print("\nCould not create the virtual environment")
        print("Ubuntu / WSL: run once:  sudo apt install -y python3-venv")
        print("then again:  python3 run.py")
        sys.exit(1)

# 2. Install the packages from requirements.txt (fast the second time)
print("2/3  Installing packages: fastapi, uvicorn, python-dotenv ...")
subprocess.check_call(
    [PY, "-m", "pip", "install", "-q", "-r", os.path.join(HERE, "requirements.txt")]
)

# 3. Start the server. On WSL (or with --phone): listen on all addresses
host = "127.0.0.1"
if "microsoft" in platform.uname().release.lower() or "--phone" in sys.argv:
    host = "0.0.0.0"
print("3/3  Starting the server.  Swagger:  http://127.0.0.1:8000/docs")
print("     Stop:  Ctrl+C\n")
try:
    subprocess.call(
        [PY, "-m", "uvicorn", "main:app", "--reload", "--host", host, "--port", "8000"],
        cwd=HERE,
    )
except KeyboardInterrupt:
    pass
print("\nServer stopped.")