"""Read-only semantic verifier for direct uiautomation Level 3 runs.

Invoked by the Example runner AFTER the customer's original script. Never
intercepts native UIA actions, captures private fields for the API, or modifies
customer source. Checks only the known synthetic WPF test fixture.
"""
from __future__ import annotations

import argparse
from level3_oracle import check_semantic_details


def check(pid: int, tier: str) -> None:
    import uiautomation as auto

    windows = []
    for window in auto.GetRootControl().GetChildren():
        try:
            if (str(getattr(window, 'AutomationId', '')) == 'TestZombieDemoWindow'
                    and int(getattr(window, 'ProcessId', 0)) == pid):
                windows.append(window)
        except (OSError, RuntimeError, ValueError, TypeError):
            continue
    if len(windows) != 1:
        raise AssertionError(f'Expected one demo window for PID {pid}; found {len(windows)}')
    details = windows[0].TextControl(AutomationId='LastCreatedCustomerDetails', searchDepth=25)
    if not details.Exists(3, 0.2):
        raise AssertionError('semantic QA control unavailable')
    # The native Python customer test never checks VerifiedCustomerCheckbox.
    # In the WPF demo, saving with an unchecked checkbox produces Status=Aktiv.
    valid, reason = check_semantic_details(details.Name, tier, expected_status="Aktiv")
    if not valid:
        raise AssertionError(reason)
    print('[Level3 QA] Python uiautomation: Felder, Segment und Status=Aktiv (PASS).')


def main():
    parser = argparse.ArgumentParser(description='Semantic QA for synthetic WPF Level 3')
    parser.add_argument('--pid', type=int, required=True)
    parser.add_argument('--tier', choices=('Business', 'Standard'), default='Business')
    args = parser.parse_args()
    check(args.pid, args.tier)


if __name__ == '__main__':
    main()
