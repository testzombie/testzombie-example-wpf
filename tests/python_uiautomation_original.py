"""UNMODIFIED-STYLE native customer test; deliberately NO TestZombie imports.

The only TestZombie integration is outside this source file, at runner startup:
  python -m testzombie_windows.run_python tests/python_uiautomation_original.py

Run with the example's run-python.ps1 to start the WPF demo.
"""
import argparse
import time
import uiautomation as auto


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--level', type=int, choices=(0, 1, 2, 3), default=0)
    args = parser.parse_args()

    window = auto.WindowControl(AutomationId='TestZombieDemoWindow')
    if not window.Exists(5, 0.2):
        raise LookupError('WPF demo window not found')

    # Plain uiautomation controls and operations; no tz.find_control calls.
    name = window.EditControl(AutomationId='CustomerNameInput')
    name.GetValuePattern().SetValue('Max Mustermann')

    email = window.EditControl(AutomationId='CustomerEmailInput')
    email.GetValuePattern().SetValue('max.mustermann@example.test')

    company = window.EditControl(AutomationId='CustomerCompanyInput')
    company.GetValuePattern().SetValue('Muster AG')

    tier = window.ComboBoxControl(AutomationId='CustomerTierSelect')
    tier.Select('Business')

    save = window.ButtonControl(AutomationId='SaveCustomerButton')
    save.Click()

    time.sleep(0.5)
    status = window.TextControl(AutomationId='OperationStatus')
    if not status.Exists(3, 0.2) or 'erfolgreich' not in status.Name.lower():
        raise AssertionError('Native uiautomation: customer onboarding not successful')
    print(f'[PASS] Unmodified-style native uiautomation, Level {args.level}')


if __name__ == '__main__':
    main()
