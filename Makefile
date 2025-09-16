.PHONY: help install lint format check fix all clean

help:
	@echo "Available commands:"
	@echo "  make install    - Install dependencies with poetry"
	@echo "  make lint       - Run ruff and mypy linting"
	@echo "  make format     - Format code with ruff"
	@echo "  make check      - Run linting without auto-fixing"
	@echo "  make fix        - Auto-fix issues with ruff"
	@echo "  make all        - Run format and lint"
	@echo "  make clean      - Remove cache and temporary files"

install:
	@echo "Installing dependencies with poetry..."
	poetry install

# Linting commands
lint-ruff:
	@echo "Running ruff linter..."
	poetry run ruff check . --statistics

lint-mypy:
	@echo "Running mypy type checker..."
	poetry run mypy .

lint: lint-ruff lint-mypy
	@echo "All linting checks completed!"

# Formatting
format:
	@echo "Formatting code with ruff..."
	poetry run ruff format .

# Combined commands
check: lint-ruff lint-mypy
	@echo "All checks completed!"

fix:
	@echo "Auto-fixing issues with ruff..."
	poetry run ruff format .
	poetry run ruff check . --fix

all: format lint
	@echo "All tasks completed!"

# Clean up
clean:
	@echo "Cleaning up cache and temporary files..."
	find . -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null || true
	find . -type d -name ".mypy_cache" -exec rm -rf {} + 2>/dev/null || true
	find . -type d -name ".ruff_cache" -exec rm -rf {} + 2>/dev/null || true
	find . -type d -name "*.egg-info" -exec rm -rf {} + 2>/dev/null || true
	find . -type f -name "*.pyc" -delete 2>/dev/null || true
	find . -type f -name "*.pyo" -delete 2>/dev/null || true
	@echo "Cleanup completed!"