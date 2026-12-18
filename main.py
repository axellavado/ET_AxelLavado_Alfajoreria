"""Abre la aplicación: python main.py  (o F5 en VS Code).

Si faltan las librerías (mysql-connector-python, sv-ttk), se instalan solas
en el mismo Python con que se ejecuta este archivo.
"""

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent / "src"))

from alfajoreria.__main__ import main  # noqa: E402  (instala lo que falte al importarse)

if __name__ == "__main__":
    main()
