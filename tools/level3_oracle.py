"""Read-only, runner-attached semantic QA for the synthetic WPF Level-3 demo.

The real customer Robot test and locator resources remain untouched.
The listener runs BEFORE suite teardown, so FlaUI and RPA can be checked alike.
No user values are sent to the TestZombie API; only local demo fixtures are read.
"""
from __future__ import annotations

import os

ROBOT_LISTENER_API_VERSION = 3


EXPECTED = {
    "Name": "Max Mustermann",
    "E-Mail": "max.mustermann@example.test",
    "Unternehmen": "Muster AG",
    "Status": "Verifiziert",
}


def check_semantic_details(raw: str, tier: str, *, expected_status: str = "Verifiziert"):
    """Return (ok, failure reason), no raw field values in diagnostics."""
    parts = [piece.strip() for piece in str(raw or '').split('|')]
    values = {}
    for piece in parts:
        if '=' not in piece:
            return False, 'demonstration result missing or malformed'
        key, value = piece.split('=', 1)
        if key.strip() in values:
            return False, 'duplicate semantic result field'
        values[key.strip()] = value.strip()
    expected = dict(EXPECTED, Segment=tier, Status=expected_status)
    for key, value in expected.items():
        if key not in values:
            return False, f'missing field {key}'
        if values[key] != value:
            return False, f'incorrect field {key}'
    if set(values) != set(expected):
        return False, 'unexpected semantic result fields'
    return True, 'ok'


class Level3Oracle:
    ROBOT_LISTENER_API_VERSION = 3

    def end_test(self, data, result):
        if result.status != 'PASS':
            return
        try:
            import uiautomation as auto
            from robot.libraries.BuiltIn import BuiltIn

            expected_pid = os.environ.get('TZ_DEMO_PID', '').strip()
            if not expected_pid:
                try:
                    expected_pid = str(BuiltIn().get_variable_value('${APP_PID}', '') or '')
                except Exception:
                    expected_pid = ''
            expected_pid = int(expected_pid) if expected_pid.isdecimal() else None

            candidates = []
            for window in auto.GetRootControl().GetChildren():
                if str(getattr(window, 'AutomationId', '')) != 'TestZombieDemoWindow':
                    continue
                if expected_pid is not None and int(getattr(window, 'ProcessId', 0)) != expected_pid:
                    continue
                candidates.append(window)
            if len(candidates) != 1:
                raise AssertionError(f'Expected exactly one WPF target window, found {len(candidates)}')
            details = candidates[0].TextControl(
                AutomationId='LastCreatedCustomerDetails', searchDepth=25)
            if not details.Exists(3, 0.2):
                raise AssertionError('semantic oracle TextControl missing')
            tier = os.environ.get('TZ_LEVEL3_EXPECTED_TIER', 'Standard')
            ok, reason = check_semantic_details(details.Name, tier)
            if not ok:
                raise AssertionError(reason)
            print('[Level3 QA] Fachliche Felder, Segment und Status verifiziert (PASS).', flush=True)
        except Exception as exc:
            # Mark the Robot test as failed: native keyword success is not enough.
            result.status = 'FAIL'
            result.message = 'Level3 semantic QA failed: ' + str(exc)
            print('[Level3 QA] FAIL: ' + str(exc), flush=True)
