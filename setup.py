# Minimal setup.py for Cython extensions
# Always compile from .pyx file on-the-fly to match user's Python/Cython version

from setuptools import setup, Extension
from pathlib import Path

# Always use Cython to build from .pyx file
# This ensures the code is generated for the user's specific Python version
pyx_file = Path(__file__).parent / "pyvoro" / "voroplusplus.pyx"

# Try to import Cython - it's required for building
try:
    from Cython.Build import cythonize
except ImportError:
    raise ImportError(
        "Cython is required to build this package. "
        "Please install it with: pip install Cython>=3.0.0"
    )

if not pyx_file.exists():
    raise FileNotFoundError(
        f"Required source file not found: {pyx_file}\n"
        "The .pyx source file is required for building."
    )

extensions = [
    Extension(
        "pyvoro.voroplusplus",
        sources=[
            "pyvoro/voroplusplus.pyx",
            "pyvoro/vpp.cpp",
            "src/voro++.cc",
        ],
        include_dirs=["src"],
        language="c++",
    )
]

# No custom build_ext needed - Cython will generate code appropriate for the user's Python version

# Cythonize the extensions - this generates C++ code on-the-fly
# The generated code will be appropriate for the user's Python version
extensions = cythonize(
    extensions, 
    compiler_directives={'language_level': "3"},
    build_dir="build"
)

# Minimal setup - metadata is in pyproject.toml
setup(
    ext_modules=extensions
)
