using System.Windows.Automation.Peers;
using System.Windows.Controls;

namespace TestZombie.WpfDemo.Controls;

// The native WPF control types and action patterns remain unchanged.
// Only the UIA ClassName differs in challenge mode; real controls are still
// accessible as Edit / ComboBox / Button to FlaUI, RPA.Windows and uiautomation.
public class ChallengeTextBox : TextBox
{
    public bool ChallengeMode { get; set; }
    protected override AutomationPeer OnCreateAutomationPeer() => new ChallengeTextBoxPeer(this);
}

public class ChallengeComboBox : ComboBox
{
    public bool ChallengeMode { get; set; }
    protected override AutomationPeer OnCreateAutomationPeer() => new ChallengeComboBoxPeer(this);
}

public class ChallengeButton : Button
{
    public bool ChallengeMode { get; set; }
    protected override AutomationPeer OnCreateAutomationPeer() => new ChallengeButtonPeer(this);
}

internal sealed class ChallengeTextBoxPeer : TextBoxAutomationPeer
{
    public ChallengeTextBoxPeer(ChallengeTextBox owner) : base(owner) { }
    protected override string GetClassNameCore() =>
        ((ChallengeTextBox)Owner).ChallengeMode ? "TZChallengeEdit" : base.GetClassNameCore();
}

internal sealed class ChallengeComboBoxPeer : ComboBoxAutomationPeer
{
    public ChallengeComboBoxPeer(ChallengeComboBox owner) : base(owner) { }
    protected override string GetClassNameCore() =>
        ((ChallengeComboBox)Owner).ChallengeMode ? "TZChallengeCombo" : base.GetClassNameCore();
}

internal sealed class ChallengeButtonPeer : ButtonAutomationPeer
{
    public ChallengeButtonPeer(ChallengeButton owner) : base(owner) { }
    protected override string GetClassNameCore() =>
        ((ChallengeButton)Owner).ChallengeMode ? "TZChallengeButton" : base.GetClassNameCore();
}
