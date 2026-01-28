# Minimal setup.py for Cython extensions
# Poetry is used for dependency management, but setuptools is needed for Cython builds

from setuptools import setup, Extension

# Try to use Cython to build from .pyx file, fall back to .cpp if not available
try:
    from Cython.Build import cythonize
    USE_CYTHON = True
    source_ext = ".pyx"
except ImportError:
    USE_CYTHON = False
    source_ext = ".cpp"

extensions = [
    Extension(
        "pyvoro.voroplusplus",
        sources=[
            f"pyvoro/voroplusplus{source_ext}",
            "pyvoro/vpp.cpp",
            "src/voro++.cc",
        ],
        include_dirs=["src"],
        language="c++",
    )
]

if USE_CYTHON:
    extensions = cythonize(extensions, compiler_directives={'language_level': "3"})

# Minimal setup - metadata is in pyproject.toml
setup(ext_modules=extensions)
