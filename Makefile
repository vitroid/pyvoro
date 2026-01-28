# Voro++ makefile
#
# Author : Chris H. Rycroft (LBL / UC Berkeley)
# Email  : chr@alum.mit.edu
# Date   : August 30th 2011

# Tell make that these are phony targets
.PHONY: all help clean install uninstall build dist clean-build clean-dist test deploy check help-python

include config.mk

# Build all of the executable files
all:
	$(MAKE) -C src
	$(MAKE) -C examples

# Build the help files (with Doxygen)
help:
	@echo "Voro++ Makefile"
	@echo ""
	@echo "C++ Library targets:"
	@echo "  make all        - Build all executable files"
	@echo "  make help       - Generate Doxygen documentation"
	@echo "  make clean      - Clean up executable files"
	@echo "  make install    - Install the library"
	@echo "  make uninstall  - Uninstall the library"
	@echo ""
	@echo "Python package targets:"
	@echo "  make build      - Build Python distribution packages (wheel and sdist)"
	@echo "  make dist       - Alias for 'make build'"
	@echo "  make test       - Run Python tests"
	@echo "  make check      - Check distribution files before uploading"
	@echo "  make deploy     - Upload to PyPI (production)"
	@echo "  make deploy REPO=testpypi - Upload to TestPyPI"
	@echo "  make clean-build - Clean build artifacts (build/, dist/, *.egg-info/)"
	@echo ""
	@echo "Prerequisites for Python targets:"
	@echo "  pip install build twine"
	@echo ""
	@echo "PyPI deployment:"
	@echo "  1. Update version in pyproject.toml"
	@echo "  2. make check    - Validate distribution"
	@echo "  3. make deploy REPO=testpypi - Test upload to TestPyPI"
	@echo "  4. make deploy  - Upload to production PyPI"

# Clean up the executable files
clean:
	$(MAKE) -C src clean
	$(MAKE) -C examples clean

# Install the executable, man page, and shared library
install:
	$(MAKE) -C src
	$(INSTALL) -d $(IFLAGS_EXEC) $(PREFIX)/bin
	$(INSTALL) -d $(IFLAGS_EXEC) $(PREFIX)/lib
	$(INSTALL) -d $(IFLAGS_EXEC) $(PREFIX)/man
	$(INSTALL) -d $(IFLAGS_EXEC) $(PREFIX)/man/man1
	$(INSTALL) -d $(IFLAGS_EXEC) $(PREFIX)/include
	$(INSTALL) -d $(IFLAGS_EXEC) $(PREFIX)/include/voro++
	$(INSTALL) $(IFLAGS_EXEC) src/voro++ $(PREFIX)/bin
	$(INSTALL) $(IFLAGS) man/voro++.1 $(PREFIX)/man/man1
	$(INSTALL) $(IFLAGS) src/libvoro++.a $(PREFIX)/lib
	$(INSTALL) $(IFLAGS) src/voro++.hh $(PREFIX)/include/voro++
	$(INSTALL) $(IFLAGS) src/c_loops.hh $(PREFIX)/include/voro++
	$(INSTALL) $(IFLAGS) src/cell.hh $(PREFIX)/include/voro++
	$(INSTALL) $(IFLAGS) src/common.hh $(PREFIX)/include/voro++
	$(INSTALL) $(IFLAGS) src/config.hh $(PREFIX)/include/voro++
	$(INSTALL) $(IFLAGS) src/container.hh $(PREFIX)/include/voro++
	$(INSTALL) $(IFLAGS) src/container_prd.hh $(PREFIX)/include/voro++
	$(INSTALL) $(IFLAGS) src/rad_option.hh $(PREFIX)/include/voro++
	$(INSTALL) $(IFLAGS) src/pre_container.hh $(PREFIX)/include/voro++
	$(INSTALL) $(IFLAGS) src/unitcell.hh $(PREFIX)/include/voro++
	$(INSTALL) $(IFLAGS) src/v_base.hh $(PREFIX)/include/voro++
	$(INSTALL) $(IFLAGS) src/v_compute.hh $(PREFIX)/include/voro++
	$(INSTALL) $(IFLAGS) src/wall.hh $(PREFIX)/include/voro++
	$(INSTALL) $(IFLAGS) src/worklist.hh $(PREFIX)/include/voro++

# Uninstall the executable, man page, and shared library
uninstall:
	rm -f $(PREFIX)/bin/voro++
	rm -f $(PREFIX)/man/man1/voro++.1
	rm -f $(PREFIX)/lib/libvoro++.a
	rm -f $(PREFIX)/include/voro++/voro++.hh
	rm -f $(PREFIX)/include/voro++/c_loops.hh
	rm -f $(PREFIX)/include/voro++/cell.hh
	rm -f $(PREFIX)/include/voro++/common.hh
	rm -f $(PREFIX)/include/voro++/config.hh
	rm -f $(PREFIX)/include/voro++/container.hh
	rm -f $(PREFIX)/include/voro++/container_prd.hh
	rm -f $(PREFIX)/include/voro++/pre_container.hh
	rm -f $(PREFIX)/include/voro++/rad_option.hh
	rm -f $(PREFIX)/include/voro++/unitcell.hh
	rm -f $(PREFIX)/include/voro++/v_base.hh
	rm -f $(PREFIX)/include/voro++/v_compute.hh
	rm -f $(PREFIX)/include/voro++/wall.hh
	rm -f $(PREFIX)/include/voro++/worklist.hh
	rmdir $(PREFIX)/include/voro++

# Python package build and distribution targets
# Install required packages: pip install build twine
build:
	@python -c "import build" 2>/dev/null || (echo "Error: 'build' package not found. Install with: pip install build" && exit 1)
	python -m build

dist: build

clean-build:
	rm -rf build/
	rm -rf dist/
	rm -rf *.egg-info/
	rm -rf pyvoro.egg-info/
	find . -type d -name __pycache__ -exec rm -r {} + 2>/dev/null || true
	find . -type f -name "*.pyc" -delete
	find . -type f -name "*.pyo" -delete

clean-dist: clean-build

test:
	python -m pytest test/pyvoro_test.py -v || python test/pyvoro_test.py

# Deploy to PyPI
# Usage: 
#   make deploy          - Upload to PyPI (production)
#   make deploy REPO=testpypi - Upload to TestPyPI
# 
# Prerequisites:
#   pip install build twine
#   Configure PyPI credentials: ~/.pypirc or use token via environment variables
deploy: clean-build build
	@python -c "import twine" 2>/dev/null || (echo "Error: 'twine' package not found. Install with: pip install twine" && exit 1)
	@echo "Building distribution packages..."
	@if [ ! -d dist ]; then \
		echo "Error: dist directory not found. Run 'make build' first."; \
		exit 1; \
	fi
	@echo ""
	@echo "Distribution files:"
	@ls -lh dist/
	@echo ""
	@if [ "$(REPO)" = "testpypi" ]; then \
		echo "Uploading to TestPyPI..."; \
		python -m twine upload --repository testpypi dist/*; \
	else \
		echo "========================================="; \
		echo "WARNING: This will upload to PRODUCTION PyPI!"; \
		echo "Package: pyvoro3"; \
		echo "========================================="; \
		echo "Press Ctrl+C within 5 seconds to cancel..."; \
		sleep 5; \
		echo "Uploading to PyPI..."; \
		python -m twine upload dist/*; \
	fi

# Check distribution before uploading
# Validates that the distribution files are correct
check: build
	@python -c "import twine" 2>/dev/null || (echo "Error: 'twine' package not found. Install with: pip install twine" && exit 1)
	python -m twine check dist/*
