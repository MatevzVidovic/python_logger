# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

Python Logger is a comprehensive logging library for Python that provides easy-to-use debugging and code analysis features. It offers automatic function logging, type checking, execution timing, local variable inspection, stack trace logging, and visual log viewing capabilities.

## Key Features

1. **Automatic Function Logging** - Decorator-based logging with `@py_log.autolog()`
2. **Type Hint Validation** - Automatic checking of function argument types
3. **Local Variable Inspection** - Log all local variables with `py_log.log_locals()`
4. **Stack Trace Logging** - Full stack variable inspection with `py_log.log_stack()`
5. **Visual Log Viewer** - VSCode-based viewer with regex filtering (`viewer.py`)

## Development Commands

### View Logs
```bash
cd python_logger
python3 viewer.py                     # View latest log
python3 viewer.py logs/log_XXX.py     # View specific log
```

### Automatic Code Instrumentation
```bash
# Add logging to all functions in a file
python3 -m python_logger.setup_scripts.set_basics path/to/file.py

# Remove logging from all functions
python3 -m python_logger.setup_scripts.set_basics path/to/file.py --rem

# Process entire directory
python3 -m python_logger.setup_scripts.set_basics path/to/directory/ [--rem]
```

### Legacy React Viewer (if needed)
```bash
cd python_logger
python3 react_viewer/server.py        # Start Flask server
# In another terminal:
cd python_logger/react_viewer/log_frontend
npm run dev                            # Start React frontend
```

## Architecture

### Core Components

1. **log_helper.py** (83KB)
   - Main logging functionality implementing all decorators and logging methods
   - Handles file output in `.py` format for VSCode viewing
   - Global configuration variables: `LOG_TYPE = "py"`, `LOG_TIME_AUTOLOG = True`
   - Time measurement using `time.perf_counter()` by default

2. **log_helper_off.py** (2KB)
   - Stub implementation with empty functions
   - Used to disable logging without code changes - just change import

3. **viewer.py** (5KB)
   - Interactive CLI for viewing and filtering logs in VSCode
   - Creates `logs/000temp_out.py` for VSCode viewing
   - Supports regex-based filtering with contain/not-contain conditions

4. **setup_scripts/set_basics.py** (11KB)
   - Automated code instrumentation tool
   - Adds `@autolog` decorators, `log_locals()` before returns, and `try/except` blocks with `log_stack()`
   - Works recursively on directories

### Log Storage

- Logs are stored in `/logs/` directory as `.py` files (multiline strings)
- Latest log name tracked in `logs/latest_log_name.txt`
- Log format: `log_MM-SS-HH_YYYY-MM-DD.py`

### Integration Pattern

Main file setup:
```python
import os
import logging
import python_logger.log_helper as py_log

MY_LOGGER = logging.getLogger("project_name")
MY_LOGGER.setLevel(logging.DEBUG)

python_logger_path = os.path.join(os.path.dirname(__file__), 'python_logger')
handlers = py_log.file_handler_setup(MY_LOGGER, python_logger_path, add_stdout_stream=False)
```

Other files:
```python
import logging
import python_logger.log_helper as py_log

MY_LOGGER = logging.getLogger("project_name")
MY_LOGGER.setLevel(logging.DEBUG)
```

## Important Implementation Details

1. **Type Checking** - When using class type hints, import the class directly: `from Module import Class` not `import Module`
2. **Object Attributes** - Automatic attribute logging for numpy arrays, tensors (shape, mean, std, etc.)
3. **Performance** - Wall-clock time by default; can switch to CPU time with `CURR_TIME_FUNC = time.process_time`
4. **VSCode Viewing** - Use `Ctrl+K+0` to collapse all, then manually expand specific logs

## Common Patterns

### Exception Handling with Stack Logging
```python
try:
    # function code
except Exception as e:
    py_log.log_stack(MY_LOGGER)
    raise e
```

### Manual Logging with Attributes
```python
py_log.manual_log(MY_LOGGER, var1, key=var2, attr_sets=["size", "math"])
```

### Visualization Integration
```python
list_of_info_dicts = py_log.log_stack(MY_LOGGER)
# Access out-of-scope variables for visualization
```

## Disabling Logs

To disable logging completely:
- Change `import python_logger.log_helper` to `import python_logger.log_helper_off`
- Or comment out the `file_handler_setup()` lines (still wastes CPU time)

## Notes

- Never include line number prefixes in log text when using Edit tool
- Log files can be safely deleted from `/logs/` directory
- The viewer creates `000temp_out.py` for filtered output
- Supports symlink installation instead of git submodule for easier development