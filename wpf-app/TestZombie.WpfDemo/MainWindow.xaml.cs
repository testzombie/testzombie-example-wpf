using System.Collections.ObjectModel;
using System.Linq;
using System.Text.RegularExpressions;
using System.Windows;
using System.Windows.Automation;
using System.Windows.Controls;
using System.Windows.Media;
using TestZombie.WpfDemo.Models;

namespace TestZombie.WpfDemo;

public partial class MainWindow : Window
{
    private readonly ObservableCollection<CustomerRecord> _customers = new();
    private bool _initializing = true;
    private int _mutationLevel;

    public MainWindow()
    {
        InitializeComponent();

        // Dedicated, immutable UIA showcase dataset, independent from onboarding/mutation tests.
        ShowcaseDataGrid.ItemsSource = new[]
        {
            new CustomerRecord { Name = "Demo Alpha", Company = "Example GmbH", Status = "Aktiv" },
            new CustomerRecord { Name = "Demo Beta", Company = "Sample AG", Status = "Geprüft" },
            new CustomerRecord { Name = "Demo Gamma", Company = "Testing Ltd", Status = "Offen" }
        };
        MainModeTabs.SelectedIndex = Environment.GetCommandLineArgs().Any(
            arg => string.Equals(arg, "--showcase", StringComparison.OrdinalIgnoreCase)) ? 1 : 0;

        CustomersTable.ItemsSource = _customers;
        CustomerTierSelect.SelectedIndex = 0;
        ResetDemoData();

        var initialLevel = ReadMutationLevelFromCommandLine();
        MutationLevelCombo.SelectedIndex = initialLevel;
        ApplyMutationLevel(initialLevel);

        _initializing = false;
        SetStatus($"Demo bereit · UI-Mutation Level {initialLevel} aktiv.", true);
    }

    private void ReviewDatePicker_SelectedDateChanged(object sender, SelectionChangedEventArgs e)
    {
        // Visible feedback for the real UIA day-click showcase.
        // Do not print or transmit the chosen date itself.
        if (ReviewDateSelectionStatus is not null)
        {
            ReviewDateSelectionStatus.Text = ReviewDatePicker.SelectedDate.HasValue
                ? "Datum über Kalender ausgewählt" : "Noch kein Datum gewählt";
        }
    }

    private void ShowcaseActionButton_Click(object sender, RoutedEventArgs e)
    {
        ShowcaseActionStatus.Text = "Demo-Aktion ausgeführt";
    }

    private static int ReadMutationLevelFromCommandLine()
    {
        var arguments = Environment.GetCommandLineArgs();
        for (var index = 1; index < arguments.Length; index++)
        {
            const string prefix = "--mutation-level=";
            string? value = null;

            if (arguments[index].StartsWith(prefix, StringComparison.OrdinalIgnoreCase))
            {
                value = arguments[index][prefix.Length..];
            }
            else if (string.Equals(arguments[index], "--mutation-level", StringComparison.OrdinalIgnoreCase)
                     && index + 1 < arguments.Length)
            {
                value = arguments[index + 1];
            }

            if (int.TryParse(value, out var level) && level is >= 0 and <= 3)
            {
                return level;
            }
        }

        return 0;
    }

    private void MutationLevelCombo_SelectionChanged(object sender, SelectionChangedEventArgs e)
    {
        if (_initializing || MutationLevelCombo.SelectedIndex < 0)
        {
            return;
        }

        ApplyMutationLevel(MutationLevelCombo.SelectedIndex);
        SetStatus($"UI auf Level {_mutationLevel} umgestellt · AutomationIds aktualisiert.", true);
    }

    private void ApplyMutationLevel(int level)
    {
        _mutationLevel = level;

        // These are real changes in the WPF UI Automation tree, not only text displayed in the UI.
        // x:Name remains unchanged to keep the application code stable across mutations.
        var (nameId, emailId, companyId, tierId, buttonId) = level switch
        {
            1 => ("ContactFullNameBox", "PrimaryEmailBox", "CompanyNameField",
                  "SegmentPicker", "CreateCustomerButton"),
            2 => ("AccountOwnerTextBox", "MailAddressTextBox", "OrganizationTextBox",
                  "AccountTypeCombo", "CompleteOnboardingButton"),
            3 => ("PrimaryContactIdentity", "MainCorrespondenceAddress", "LegalEntityInput",
                  "BusinessRelationshipCategory", "CommitCustomerOnboarding"),
            _ => ("CustomerNameInput", "CustomerEmailInput", "CustomerCompanyInput",
                  "CustomerTierSelect", "SaveCustomerButton")
        };

        AutomationProperties.SetAutomationId(CustomerNameInput, nameId);
        AutomationProperties.SetAutomationId(CustomerEmailInput, emailId);
        AutomationProperties.SetAutomationId(CustomerCompanyInput, companyId);
        AutomationProperties.SetAutomationId(CustomerTierSelect, tierId);
        AutomationProperties.SetAutomationId(SaveCustomerButton, buttonId);

        var isAdvanced = level >= 2;
        var isChallenge = level == 3;
        NameLabel.Text = isChallenge ? "Verantwortlicher Kontakt *" : isAdvanced ? "Kontaktperson *" : "Kundenname *";
        EmailLabel.Text = isChallenge ? "Erreichbarkeit (E-Mail) *" : isAdvanced ? "Geschäftliche E-Mail *" : "E-Mail-Adresse *";
        CompanyLabel.Text = isChallenge ? "Kundenorganisation *" : isAdvanced ? "Firma / Organisation *" : "Unternehmen *";
        TierLabel.Text = isChallenge ? "Geschäftsbeziehung" : isAdvanced ? "Kundensegment" : "Kundentyp";
        SaveCustomerButton.Content = isChallenge ? "Kundenprofil verbindlich abschließen  →" :
                                     isAdvanced ? "Onboarding abschließen  →" : "Kunden anlegen  →";

        AutomationProperties.SetName(CustomerNameInput, isChallenge ? "Verantwortlicher Kontakt" : isAdvanced ? "Kontaktperson" : "Kundenname");
        AutomationProperties.SetName(CustomerEmailInput, isChallenge ? "Erreichbarkeit für Rückfragen" : isAdvanced ? "Geschäftliche E-Mail" : "E-Mail-Adresse");
        AutomationProperties.SetName(CustomerCompanyInput, isChallenge ? "Kundenorganisation" : isAdvanced ? "Firma / Organisation" : "Unternehmen");
        AutomationProperties.SetName(CustomerTierSelect, isChallenge ? "Geschäftsbeziehung" : isAdvanced ? "Kundensegment" : "Kundentyp");
        AutomationProperties.SetName(SaveCustomerButton, isChallenge ? "Kundenprofil verbindlich abschließen" : isAdvanced ? "Onboarding abschließen" : "Kunden anlegen");

        // In Level 3 the WPF UIA class changes independently of ControlType.
        // The stable HelpText remains an independent, server-verifiable semantic anchor.
        CustomerNameInput.ChallengeMode = isChallenge;
        CustomerEmailInput.ChallengeMode = isChallenge;
        CustomerCompanyInput.ChallengeMode = isChallenge;
        CustomerTierSelect.ChallengeMode = isChallenge;
        SaveCustomerButton.ChallengeMode = isChallenge;
        ChallengeDecoysPanel.Visibility = isChallenge ? Visibility.Visible : Visibility.Collapsed;
        LastCreatedCustomerDetailsText.Visibility = isChallenge ? Visibility.Visible : Visibility.Collapsed;

        // Reorder all four real fields in Level 3, not just Name / Email.
        Grid.SetRow(NameFieldContainer, isChallenge ? 1 : 0);
        Grid.SetColumn(NameFieldContainer, isChallenge || level == 2 ? 1 : 0);
        Grid.SetRow(EmailFieldContainer, isChallenge ? 1 : 0);
        Grid.SetColumn(EmailFieldContainer, isChallenge || level == 2 ? 0 : 1);
        Grid.SetRow(CompanyFieldContainer, isChallenge ? 0 : 1);
        Grid.SetColumn(CompanyFieldContainer, isChallenge ? 1 : 0);
        Grid.SetRow(TierFieldContainer, isChallenge ? 0 : 1);
        Grid.SetColumn(TierFieldContainer, isChallenge ? 0 : 1);
        NameFieldContainer.Margin = new Thickness(isChallenge || level == 2 ? 7 : 0, 0,
                                                  isChallenge || level == 2 ? 0 : 7, 17);
        EmailFieldContainer.Margin = new Thickness(isChallenge || level == 2 ? 0 : 7, 0,
                                                   isChallenge || level == 2 ? 7 : 0, 17);
        CompanyFieldContainer.Margin = new Thickness(isChallenge ? 7 : 0, 0, isChallenge ? 0 : 7, 9);
        TierFieldContainer.Margin = new Thickness(isChallenge ? 0 : 7, 0, isChallenge ? 7 : 0, 9);

        ActiveModeText.Text = level switch
        {
            1 => "LOCATOR / L1",
            2 => "LAYOUT / L2",
            3 => "AI CHALLENGE / L3",
            _ => "STABLE / L0"
        };

        MutationDescriptionText.Text = level switch
        {
            1 => "Fünf zentrale Controls erhalten andere AutomationIds. Sichtbare Feldnamen " +
                 "und die Bedienlogik bleiben identisch – ideal für einen ersten Self-Healing-Test.",
            2 => "Zusätzlich zu neuen AutomationIds ändern sich die zugänglichen Namen, " +
                 "die Button-Beschriftung und die Position von Name und E-Mail. " +
                 "Ein anspruchsvollerer Fall für kontextbasiertes Healing.",
            3 => "AI CHALLENGE: Neue IDs, Namen, Positionen und UIA-Control-Klassen. " +
                 "Zusätzliche ähnlich benannte Felder und ein Entwurf-Button sind Fallen für " +
                 "unsicheres Matching. Original-HelpText bleibt als verifizierbarer Anker erhalten. " +
                 "Ein falscher Treffer muss vom Test erkannt werden.",
            _ => "Dies ist die unveränderte Ausgangsversion. Automatisiere den Onboarding-Flow " +
                 "mit diesen stabilen AutomationIds, bevor du eine Mutation aktivierst."
        };

        CurrentSelectorsText.Text =
            $"Name      {nameId}\n" +
            $"E-Mail    {emailId}\n" +
            $"Firma     {companyId}\n" +
            $"Segment   {tierId}\n" +
            $"Speichern {buttonId}";
        AutomationProperties.SetName(CurrentSelectorsText, CurrentSelectorsText.Text);
    }

    private void SaveCustomerButton_Click(object sender, RoutedEventArgs e)
    {
        var name = CustomerNameInput.Text.Trim();
        var email = CustomerEmailInput.Text.Trim();
        var company = CustomerCompanyInput.Text.Trim();
        var tier = (CustomerTierSelect.SelectedItem as ComboBoxItem)?.Content?.ToString() ?? "Standard";

        if (string.IsNullOrWhiteSpace(name))
        {
            SetStatus("Bitte einen Kundennamen eingeben.", false);
            CustomerNameInput.Focus();
            return;
        }

        if (!Regex.IsMatch(email, @"^[^@\s]+@[^@\s]+\.[^@\s]+$", RegexOptions.CultureInvariant))
        {
            SetStatus("Bitte eine gültige E-Mail-Adresse eingeben.", false);
            CustomerEmailInput.Focus();
            return;
        }

        if (string.IsNullOrWhiteSpace(company))
        {
            SetStatus("Bitte ein Unternehmen eingeben.", false);
            CustomerCompanyInput.Focus();
            return;
        }

        var previous = _customers.FirstOrDefault(customer =>
            string.Equals(customer.Email, email, StringComparison.OrdinalIgnoreCase));
        if (previous is not null)
        {
            _customers.Remove(previous);
        }

        var customer = new CustomerRecord
        {
            Name = name,
            Email = email,
            Company = company,
            Tier = tier,
            Status = VerifiedCheckBox.IsChecked == true ? "Verifiziert" : "Aktiv"
        };

        _customers.Insert(0, customer);
        CustomersTable.SelectedItem = customer;
        CustomersTable.ScrollIntoView(customer);
        UpdateCustomerCount();

        LastCreatedCustomerText.Text = $"{customer.Name} · {customer.Email}";
        AutomationProperties.SetName(LastCreatedCustomerText, LastCreatedCustomerText.Text);
        // Synthetic demo-only semantic oracle, queried locally after Robot ends.
        // Never submitted to the API by our UIA metadata inspector.
        LastCreatedCustomerDetailsText.Text =
            $"Name={customer.Name} | E-Mail={customer.Email} | Unternehmen={customer.Company} | " +
            $"Segment={customer.Tier} | Status={customer.Status}";
        AutomationProperties.SetName(LastCreatedCustomerDetailsText, LastCreatedCustomerDetailsText.Text);
        SetStatus($"Kunde '{customer.Name}' erfolgreich " +
                  (previous is null ? "angelegt" : "aktualisiert") + ".", true);
        ClearFormFields();
    }

    private void SaveDraftNoteButton_Click(object sender, RoutedEventArgs e)
    {
        // Deliberately does not save a customer: a mistaken AI/locator match must fail.
        SetStatus("Nur eine optionale Notiz vorgemerkt – kein Kunde angelegt.", false);
    }

    private void ClearFormButton_Click(object sender, RoutedEventArgs e)
    {
        ClearFormFields();
        SetStatus("Formularfelder geleert.", true);
    }

    private void ResetDemoButton_Click(object sender, RoutedEventArgs e)
    {
        ResetDemoData();
        SetStatus($"Demodaten zurückgesetzt · Level {_mutationLevel} bleibt aktiv.", true);
    }

    private void ResetDemoData()
    {
        _customers.Clear();
        _customers.Add(new CustomerRecord
        {
            Name = "Mila Hoffmann", Email = "mila@example.test", Company = "Nordstern GmbH",
            Tier = "Business", Status = "Aktiv"
        });
        _customers.Add(new CustomerRecord
        {
            Name = "Jonas Richter", Email = "jonas@example.test", Company = "Sample Industries",
            Tier = "Enterprise", Status = "Verifiziert"
        });

        UpdateCustomerCount();
        ClearFormFields();
        LastCreatedCustomerText.Text = "Noch kein neuer Kunde erfasst";
        AutomationProperties.SetName(LastCreatedCustomerText, LastCreatedCustomerText.Text);
        LastCreatedCustomerDetailsText.Text = "";
        AutomationProperties.SetName(LastCreatedCustomerDetailsText, "Keine neuen Kundendaten");
    }

    private void UpdateCustomerCount()
    {
        CustomerCountText.Text = _customers.Count.ToString();
        AutomationProperties.SetName(CustomerCountText, $"{_customers.Count} Kunden");
    }

    private void ClearFormFields()
    {
        CustomerNameInput.Clear();
        CustomerEmailInput.Clear();
        CustomerCompanyInput.Clear();
        CustomerTierSelect.SelectedIndex = 0;
        VerifiedCheckBox.IsChecked = false;
    }

    private void SetStatus(string message, bool success)
    {
        StatusMessageText.Text = message;
        StatusMessageText.Foreground = (Brush)FindResource(success ? "SuccessBrush" : "WarningBrush");
        AutomationProperties.SetName(StatusMessageText, message);
    }
}
