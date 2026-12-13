'''I use this file to define the paths used in the project.'''
from pathlib import Path

# === Project root ===
PROJECT_ROOT = Path(__file__).resolve().parents[2]

# === Data directories ===
DATA_DIR = PROJECT_ROOT / "data"

    # scraped Terraform documentation dirs
TF_DOCS_DIR = DATA_DIR / "tf_docs"
TF_DOCS_LINKS_DIR = TF_DOCS_DIR / "links"
TF_DOCS_HTML_DIR = TF_DOCS_DIR / "html"
TF_DOCS_PARSED_DIR = TF_DOCS_DIR / "parsed"

# === Data files ===
IAC_EVAL_CSV = DATA_DIR / "iac_eval.csv"

# === Logs directory ===
LOGS_DIR = PROJECT_ROOT / "logs"

# === Runs directory ===
RUNS_DIR = PROJECT_ROOT / "validation" / "runs"

# === ENV ===
ENV_FILE = PROJECT_ROOT / ".env"


def ensure_directories_exist():
    """Ensure required directories exist"""
    for path in [TF_DOCS_HTML_DIR, TF_DOCS_PARSED_DIR, LOGS_DIR]:
        path.mkdir(parents=True, exist_ok=True)