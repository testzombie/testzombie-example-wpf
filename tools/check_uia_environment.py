"""Verify the interpreter used by the direct Python/uiautomation example.

Executed as a file instead of passing inline Python with PowerShell's ``-c``.
Windows PowerShell 5.1 can strip nested quotes in native command arguments.
This check has no network access, API side effects, or package installations.
"""

import importlib
import importlib.metadata
import sys


def check_environment():
    try:
        library = importlib.import_module('testzombie_windows')
    except Exception as exc:
        print(f'[TestZombie Windows] Library-Import fehlgeschlagen: {type(exc).__name__}: {exc}', file=sys.stderr)
        print(f'[TestZombie Windows] Verwendeter Python-Interpreter: {sys.executable}', file=sys.stderr)
        return 2

    try:
        version = importlib.metadata.version('testzombie-windows')
    except importlib.metadata.PackageNotFoundError:
        print('[TestZombie Windows] Paketmetadaten testzombie-windows fehlen.', file=sys.stderr)
        print(f'[TestZombie Windows] Import-Pfad: {getattr(library, "__file__", "unbekannt")}', file=sys.stderr)
        return 2

    try:
        importlib.import_module('uiautomation')
    except Exception as exc:
        print(f'[TestZombie Windows] uiautomation-Import fehlgeschlagen: {type(exc).__name__}: {exc}', file=sys.stderr)
        print(f'[TestZombie Windows] Verwendeter Python-Interpreter: {sys.executable}', file=sys.stderr)
        return 3

    print(f'[TestZombie Windows] Direct Python library: {version} ({library.__file__})')
    print(f'[TestZombie Windows] uiautomation Import OK ({sys.executable})')
    return 0


if __name__ == '__main__':
    sys.exit(check_environment())
