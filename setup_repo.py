"""
setup_repo.py : builds a GitHub-ready folder for the NovaCart project.

HOW TO USE
1. Put this file inside your Nova-Cart-Project folder (the folder that has
   your "data" folder and your Python scripts).
2. Also put these files in the same folder:
      README.md, 01_create_tables.sql, 02_analysis_queries.sql
   (If your .pbix file or a "screenshots" folder is somewhere inside this
   folder, the script will find it.)
3. In the VS Code terminal run:
      python setup_repo.py
   It creates a new folder called  novacart-search-analytics  with every file
   in the right place.
4. Upload that folder to GitHub (drag and drop on the website), OR, if Git is
   installed and you already created an EMPTY repo on GitHub, run:
      python setup_repo.py --push
"""
import shutil
import subprocess
import sys
from pathlib import Path

GITHUB_USER = "skajharuddin981-oss"
REPO_NAME = "novacart-search-analytics"
REPO_URL = f"https://github.com/{GITHUB_USER}/{REPO_NAME}.git"

SRC = Path(__file__).resolve().parent      # your Nova-Cart-Project folder
OUT = SRC / REPO_NAME                      # the new GitHub-ready folder
THIS_FILE = Path(__file__).resolve()
WEB_LIMIT_MB = 25                          # GitHub website upload limit per file

copied = 0
missing = []


def copy_files(files, subfolder):
    """Copy a list of files into OUT/subfolder and print what happened."""
    global copied
    dest = OUT / subfolder
    dest.mkdir(parents=True, exist_ok=True)
    files = list(files)
    if not files:
        missing.append(subfolder)
        print(f"  [missing] nothing found for  {subfolder}/")
        return
    for f in files:
        shutil.copy2(f, dest / f.name)
        copied += 1
        print(f"  [ok] {f.name}  ->  {subfolder}/")


def build_folder():
    OUT.mkdir(exist_ok=True)
    print(f"Building {OUT}\n")

    copy_files(sorted((SRC / "data").glob("*.csv")), "data")
    copy_files(sorted(SRC.glob("*.sql")), "sql")
    copy_files(
        sorted(p for p in SRC.glob("*.py") if p.resolve() != THIS_FILE),
        "python",
    )
    copy_files(sorted((SRC / "output").glob("*.csv")), "output")

    # Power BI file: look anywhere inside the project folder (not in OUT)
    pbix = [p for p in SRC.rglob("*.pbix") if OUT not in p.parents]
    copy_files(pbix[:1], "powerbi")

    shots = []
    for ext in ("*.png", "*.jpg", "*.jpeg"):
        shots += sorted((SRC / "screenshots").glob(ext))
    copy_files(shots, "screenshots")

    readme = SRC / "README.md"
    if readme.exists():
        shutil.copy2(readme, OUT / "README.md")
        print("  [ok] README.md")
    else:
        missing.append("README.md")
        print("  [missing] README.md")

    (OUT / ".gitignore").write_text("__pycache__/\n*.pyc\n~$*\n.DS_Store\n", encoding="utf-8")


def check_sizes():
    big = [p for p in OUT.rglob("*") if p.is_file()
           and p.stat().st_size > WEB_LIMIT_MB * 1024 * 1024]
    for p in big:
        mb = p.stat().st_size / 1024 / 1024
        print(f"  [warning] {p.name} is {mb:.1f} MB. The GitHub website only "
              f"accepts files up to {WEB_LIMIT_MB} MB. Use  --push  (Git) instead.")


def run(cmd, check=True):
    print("   $", " ".join(cmd))
    return subprocess.run(cmd, cwd=OUT, check=check)


def push():
    if shutil.which("git") is None:
        print("\nGit is not installed. Install it from https://git-scm.com/downloads "
              "or upload the folder on the GitHub website instead.")
        return
    name = subprocess.run(["git", "config", "user.name"], capture_output=True, text=True).stdout.strip()
    mail = subprocess.run(["git", "config", "user.email"], capture_output=True, text=True).stdout.strip()
    if not name or not mail:
        print("\nGit does not know who you are yet. Run these two commands once, then try again:")
        print('   git config --global user.name "Your Name"')
        print('   git config --global user.email "you@example.com"')
        return
    print("\nPushing to GitHub...")
    run(["git", "init"])
    run(["git", "add", "."])
    run(["git", "commit", "-m", "Add NovaCart analytics project"])
    run(["git", "branch", "-M", "main"])
    run(["git", "remote", "remove", "origin"], check=False)
    run(["git", "remote", "add", "origin", REPO_URL])
    run(["git", "push", "-u", "origin", "main"])
    print(f"\nDone. Open https://github.com/{GITHUB_USER}/{REPO_NAME}")


if __name__ == "__main__":
    build_folder()
    print(f"\nCopied {copied} files.")
    if missing:
        print("Still missing:", ", ".join(missing))
    check_sizes()
    if "--push" in sys.argv:
        push()
    else:
        print(f"\nNext: upload the folder  {OUT.name}  to GitHub "
              f"(Add file > Upload files), or run:  python setup_repo.py --push")
