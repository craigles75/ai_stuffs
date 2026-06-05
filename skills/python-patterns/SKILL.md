---
name: python-patterns
description: Craig's Python coding standards including type hints, Google-style docstrings, error handling patterns, pytest structure, and Click CLI conventions. Use when writing or reviewing Python code.
---

# Craig's Python Coding Patterns

Apply these patterns when writing or modifying Python code.

## Type Hints

Always use type hints for function signatures and class attributes:

```python
from pathlib import Path
from typing import Dict, List, Optional, Union

def process_file(
    input_path: Union[str, Path],
    output_dir: Optional[Path] = None,
    options: Dict[str, str] = None
) -> Dict[str, any]:
```

Use `Union[str, Path]` for file path parameters to accept both strings and Path objects.

## Docstrings

Use Google-style docstrings with Args and Returns sections:

```python
def separate_stems(self, audio_file: Union[str, Path], output_dir: Union[str, Path]) -> Dict:
    """
    Separate audio file into stems.

    Args:
        audio_file: Path to input audio file
        output_dir: Directory to save separated stems

    Returns:
        Dictionary with separation results and metadata
    """
```

Keep the first line as a brief summary. Add detail in Args/Returns only.

## Class Structure

Define constants as class attributes at the top:

```python
class StemSeparator:
    """Core class for separating audio into stems using Demucs."""

    SUPPORTED_FORMATS = [".mp3", ".wav", ".flac", ".m4a", ".aac", ".ogg"]
    STEM_NAMES = ["drums", "bass", "vocals", "other"]

    def __init__(self, model_name: str = "htdemucs", device: Optional[str] = None):
```

## Logging

Use named loggers, not print statements:

```python
import logging

logger = logging.getLogger(__name__)

# In methods:
logger.info(f"Processing file: {file_path}")
logger.error(f"Failed to process: {e}")
logger.debug(f"Debug detail: {value}")
```

## Error Handling

Return result dictionaries with success/error rather than raising exceptions to callers:

```python
def process(self, input_file: Path) -> Dict:
    try:
        # ... processing logic ...
        return {
            "success": True,
            "output_dir": str(output_dir),
            "files": file_list,
        }
    except Exception as e:
        import traceback
        logger.error(f"Processing failed: {str(e)}")
        logger.error(f"Full traceback:\n{traceback.format_exc()}")
        return {
            "success": False,
            "error": str(e)
        }
```

## Path Handling

Always use pathlib, convert early:

```python
from pathlib import Path

def process(self, input_file: Union[str, Path], output_dir: Union[str, Path]) -> Dict:
    input_file = Path(input_file)
    output_dir = Path(output_dir)
    
    if not input_file.exists():
        raise FileNotFoundError(f"File not found: {input_file}")
    
    output_dir.mkdir(parents=True, exist_ok=True)
```

## Testing

Use pytest with class-based organization and unittest.mock for external dependencies:

```python
from unittest.mock import patch, MagicMock
import pytest

class TestStemSeparator:
    """Test cases for the StemSeparator class."""

    def test_initialization_defaults(self):
        """Test that class initializes with expected defaults."""
        separator = StemSeparator()
        assert separator.model_name == "htdemucs"
        assert separator.device == "cpu"

    def test_initialization_custom_params(self):
        """Test initialization with custom parameters."""
        separator = StemSeparator(model_name="htdemucs_ft", device="cuda")
        assert separator.model_name == "htdemucs_ft"

    @patch("external.module.function")
    def test_process_success(self, mock_function):
        """Test successful processing with mocked dependencies."""
        mock_function.return_value = expected_value
        
        result = separator.process(test_input)
        
        assert result["success"] is True
        mock_function.assert_called_once_with(expected_args)

    def test_process_failure(self):
        """Test error handling for invalid input."""
        result = separator.process("nonexistent.mp3")
        
        assert result["success"] is False
        assert "error" in result
```

Test naming pattern: `test_<method>_<scenario>` (e.g., `test_process_success`, `test_process_failure`)

## CLI (Click)

Use Click with emoji status indicators:

```python
import click

@click.command()
@click.argument("input_path", type=str)
@click.option("--output", "-o", default="./output", help="Output directory")
@click.option("--verbose", "-v", is_flag=True, help="Enable verbose output")
@click.version_option(version=__version__, prog_name="App Name")
def main(input_path: str, output: str, verbose: bool) -> None:
    """
    Brief description of the command.

    INPUT_PATH can be:
    - Path to a local file
    - URL to remote resource

    Examples:
    \b
        app-name file.mp3
        app-name file.mp3 --output ./my_output
    """
    click.echo("🎵 App Name v{} 🎵".format(__version__))
    click.echo("=" * 50)
    
    # Status messages with emoji prefixes:
    click.echo("🔍 Analyzing input...")
    click.echo("✅ Processing complete!")
    click.echo("❌ Error occurred")
    click.echo("📁 Output saved to: {path}")
```

## Module Organization

Standard layout for src-based projects:

```
project/
├── src/
│   └── package_name/
│       ├── __init__.py          # Version and public API
│       ├── core_module.py       # Main business logic
│       ├── cli.py               # CLI interface
│       └── utils/               # Utility modules
├── tests/
│   ├── test_core_module.py
│   └── test_cli.py
├── pyproject.toml
└── CLAUDE.md
```

## Import Organization

Order imports as: stdlib, third-party, local:

```python
"""Module docstring."""

import logging
import sys
from pathlib import Path
from typing import Dict, Optional, Union

import click
import torch

from .separator import StemSeparator
from .utils.helpers import format_output
```

Use relative imports within the package.
