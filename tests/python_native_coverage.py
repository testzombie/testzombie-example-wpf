"""Pilot-like native access regression. No TestZombie imports or calls."""
import argparse
import subprocess
import time
import uiautomation as auto


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--app', required=True)
    args = parser.parse_args()
    print('[Native coverage] Test started; launching WPF application', flush=True)
    app = subprocess.Popen([args.app, '--mutation-level', '0'])
    try:
        window = auto.WindowControl(AutomationId='TestZombieDemoWindow')
        if not window.Exists(20, 0.2):
            raise LookupError('WPF demo window not found')
        if window.ProcessId != app.pid:
            raise RuntimeError('Another WPF demo instance is running; close it first')

        # Compound locator: successful native search is observable, not healable.
        name = window.EditControl(AutomationId='CustomerNameInput', Name='Kundenname')
        if not name.Exists(3, 0.2):
            raise LookupError('Customer name not found')
        name.GetValuePattern().SetValue('Max Mustermann')
        print('[Native coverage] Compound locator OK', flush=True)

        # Generic Control and explicit native Refind.
        email = auto.Control(searchFromControl=window, AutomationId='CustomerEmailInput')
        email.Refind(3, 0.2)
        email.GetPattern(auto.PatternId.ValuePattern).SetValue('max.mustermann@example.test')
        print('[Native coverage] Generic Control / Refind OK', flush=True)

        # Native child returned by GetChildren, rather than a new search locator.
        company_lookup = window.EditControl(AutomationId='CustomerCompanyInput')
        company_lookup.Refind(3, 0.2)
        parent = company_lookup.GetParentControl()
        company = next(child for child in parent.GetChildren()
                       if child.AutomationId == 'CustomerCompanyInput')
        company.GetPattern(auto.PatternId.ValuePattern).SetValue('Muster AG')
        print('[Native coverage] Direct child / pattern OK', flush=True)

        tier = window.ComboBoxControl(AutomationId='CustomerTierSelect', foundIndex=1)
        tier.Select('Business')
        save = window.ButtonControl(AutomationId='SaveCustomerButton', Name='Kunden anlegen')
        save.Click()
        time.sleep(0.5)
        status = window.TextControl(AutomationId='OperationStatus')
        if not status.Exists(3, 0.2) or 'erfolgreich' not in status.Name.lower():
            raise AssertionError('Native customer onboarding did not succeed')
        print('[PASS] Native coverage', flush=True)
    finally:
        if app.poll() is None:
            app.terminate()
            try:
                app.wait(timeout=10)
            except subprocess.TimeoutExpired:
                app.kill()
                app.wait()


if __name__ == '__main__':
    main()
