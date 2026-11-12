*** Settings ***
Library    RPA.Windows

*** Variables ***
${WINDOW}    name:TestZombie WPF Demo

*** Test Cases ***
Windows UIA Capture And Healing
    Set Global Timeout    5
    Log To Console    [RPA Probe] STEP 1: Control Window
    Control Window    ${WINDOW}
    Log To Console    [RPA Probe] STEP 2: Window ready; entering customer data
    # Level 0 IDs; on Level 1 TestZombie remaps them through /findWindowsElement.
    Set Value    id:CustomerNameInput       Max Mustermann
    Set Value    id:CustomerEmailInput      max.mustermann@example.test
    Set Value    id:CustomerCompanyInput    Muster AG
    Click        id:VerifiedCustomerCheckbox
    Click        id:SaveCustomerButton
    Log To Console    [RPA Probe] STEP 3: Save clicked; checking status element
    ${status}=    Get Element    id:OperationStatus
    Should Not Be Equal    ${status}    ${None}
    Log To Console    [RPA Probe] STEP 4: Status control available
