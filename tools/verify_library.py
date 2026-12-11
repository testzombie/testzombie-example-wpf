"""Verify an independently pip-installed TestZombie Windows Library.

Example runners never download or install packages implicitly.
"""
from __future__ import annotations

import argparse
import importlib
import importlib.metadata as metadata
from pathlib import Path
import sys

PACKAGE = 'testzombie-windows'
MIN_VERSION = (0, 2, 33)


def verify(kind='robot'):
    setup = r'.\setup-uia.ps1' if kind == 'uia' else r'.\setup.ps1 (FlaUI) oder .\setup-rpa.ps1 (RPA)'
    try:
        version = metadata.version(PACKAGE)
    except metadata.PackageNotFoundError as exc:
        raise RuntimeError(f'TestZombie Windows Library fehlt. {setup} ausfuehren; '
                           'fuer ein lokales Wheel -LibraryPath am Setup-Skript angeben.') from exc
    try:
        numbers = tuple(int(p) for p in version.split('.')[:3])
    except ValueError as exc:
        raise RuntimeError(f'Ungueltige Library-Version: {version}') from exc
    if numbers < MIN_VERSION:
        raise RuntimeError(f'Installierte Library {version} ist zu alt. '
                           'Dieses Example benoetigt mindestens 0.2.33. '
                           f'Bitte {setup} erneut ausfuehren.')
    for name in ('testzombie_windows', 'testzombie_windows.uia_actions',
                 'testzombie_windows.resource_listener', 'uiautomation'):
        try:
            importlib.import_module(name)
        except (ImportError, OSError) as exc:
            raise RuntimeError(f'Python-Abhaengigkeit fehlt ({name}): {exc}') from exc
    if kind == 'robot':
        try:
            importlib.import_module('robot')
        except (ImportError, OSError) as exc:
            raise RuntimeError('Robot Framework fehlt. setup.ps1 ausfuehren.') from exc
    module = importlib.import_module('testzombie_windows')
    location = Path(module.__file__).resolve()
    prefix = Path(sys.prefix).resolve()
    if not location.is_relative_to(prefix):
        raise RuntimeError(f'TestZombie wird nicht aus der aktiven Python-Umgebung geladen: {location}')
    print(f'[TestZombie Windows] Library {version} installiert: {location}')
    return version


def main(argv=None):
    parser = argparse.ArgumentParser()
    parser.add_argument('--kind', choices=('robot', 'uia'), default='robot')
    args = parser.parse_args(argv)
    try:
        verify(args.kind)
    except RuntimeError as exc:
        print(f'[TestZombie Windows] Installationspruefung fehlgeschlagen: {exc}', file=sys.stderr)
        return 1
    return 0


if __name__ == '__main__':
    sys.exit(main())
