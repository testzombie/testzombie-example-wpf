*** Settings ***
Documentation       PID-scoped UIA Pattern showcase (no FlaUI helper process). Uses separately pip-installed TestZombie Windows Library.
Library             Collections
Library             testzombie_windows.robot_library.TestZombieWindows
Suite Setup         Verify Showcase Started

*** Variables ***
${APP_PID}          ${NONE}

*** Test Cases ***
01 DataGrid is discoverable
    ${caps}=    TZ UIA Get Capabilities    DataGrid    ShowcaseDataGrid
    Dictionary Should Contain Key    ${caps}    supportedPatterns
    List Should Contain Value    ${caps}[supportedPatterns]    Grid
    Log    ${caps}

02 Tree can expand and collapse
    TZ UIA Collapse    TreeItem    CustomerTreeRoot
    TZ UIA Expand      TreeItem    CustomerTreeRoot
    ${caps}=    TZ UIA Get Capabilities    TreeItem    CustomerTreeRoot
    List Should Contain Value    ${caps}[availableActions]    expand

03 Tabs can be selected
    TZ UIA Select    TabItem    OptionsTab
    TZ UIA Select    TabItem    SettingsTab

04 Slider accepts numeric range values
    TZ UIA Select              TabItem    SettingsTab
    TZ UIA Set Range Value     Slider     QualitySlider    55

05 Menu supports UIA discovery
    ${caps}=    TZ UIA Get Capabilities    MenuItem    NavigationMenu
    Dictionary Should Contain Key    ${caps}    supportedPatterns

06 List items are discoverable
    TZ UIA Select    TabItem    OptionsTab
    ${caps}=    TZ UIA Get Capabilities    ListItem    OptionBusiness
    Dictionary Should Contain Key    ${caps}    controlType

*** Keywords ***
Verify Showcase Started
    Should Not Be Equal As Strings    ${APP_PID}    ${NONE}    APP_PID must be supplied by run-control-lab.ps1.
    Wait Until Keyword Succeeds    20s    500ms    TZ UIA Get Capabilities    TabItem    UiShowcasePageTab
    TZ UIA Select    TabItem    UiShowcasePageTab
    ${marker}=    TZ UIA Get Capabilities    Text    UiShowcaseMarker
    Should Be Equal As Strings    ${marker}[automationId]    UiShowcaseMarker
    Log To Console    [TestZombie Windows] UIA Control Lab detected in PID ${APP_PID}.
