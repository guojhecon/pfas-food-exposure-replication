"""Edit these paths only when the data are stored outside this package."""

from pathlib import Path


PACKAGE_ROOT = Path(__file__).resolve().parent.parent

# Default folder framework in the public package. Authorized users may replace
# either line with an absolute path, for example Path("/path/to/raw/data").
RAW_DATA_DIR = PACKAGE_ROOT / "data" / "raw"
PROCESSED_DATA_DIR = PACKAGE_ROOT / "data" / "processed"

# Aggregate tables and PNG figures supplied with the public code archive.
OUTPUT_DIR = PACKAGE_ROOT / "output"
TABLE_OUTPUT_DIR = OUTPUT_DIR / "tables"
FIGURE_OUTPUT_DIR = OUTPUT_DIR / "figures"
