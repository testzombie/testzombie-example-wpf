*** Settings ***
Documentation       Separate advanced UIA runtime checks. Run with -Extended; baseline six tests remain unchanged.
Library             Collections
Library             testzombie_windows.robot_library.TestZombieWindows
Suite Setup         Verify Showcase Started

*** Variables ***
${APP_PID}          ${NONE}

*** Test Cases ***
01 Grid structure and first cell
    ${caps}=    TZ UIA Get State    DataGrid    ShowcaseDataGrid
    Should Be True    ${caps}[rowCount] >= 3
    Should Be True    ${caps}[columnCount] >= 3
    ${cell}=    TZ UIA Get Grid Cell    DataGrid    ShowcaseDataGrid    0    0
    Should Be Equal As Integers    ${cell}[row]    0
    Should Be Equal As Integers    ${cell}[column]    0

02 Tree hierarchy contains realized nodes
    TZ UIA Expand    TreeItem    CustomerTreeRoot
    ${tree}=    TZ UIA Get Tree Structure    Tree    ShowcaseTree
    Should Be True    len($tree['nodes']) >= 2
    Should Be Equal    ${tree}[realizedOnly]    ${TRUE}

03 Checkbox state can be toggled
    TZ UIA Select    TabItem    OptionsTab
    ${before}=    TZ UIA Get State    CheckBox    AutoApproveCheckbox
    TZ UIA Toggle    CheckBox    AutoApproveCheckbox
    ${after}=    TZ UIA Get State    CheckBox    AutoApproveCheckbox
    Should Not Be Equal    ${before}[checked]    ${after}[checked]

04 Edit supports ValuePattern without collecting text
    TZ UIA Select    TabItem    StandardControlsTab
    ${state}=    TZ UIA Get State    Edit    ShowcaseEdit
    List Should Contain Value    ${state}[supportedPatterns]    Value
    Dictionary Should Not Contain Key    ${state}    value
    TZ UIA Set Value    Edit    ShowcaseEdit    UIA smoke

05 RadioButton and ComboBox expose supported patterns
    TZ UIA Select    TabItem    StandardControlsTab
    ${radio}=    TZ UIA Get Capabilities    RadioButton    ChoiceSecond
    List Should Contain Value    ${radio}[supportedPatterns]    SelectionItem
    TZ UIA Select    RadioButton    ChoiceSecond
    ${combo}=    TZ UIA Get Capabilities    ComboBox    ShowcaseCombo
    List Should Contain Value    ${combo}[supportedPatterns]    ExpandCollapse
    TZ UIA Expand    ComboBox    ShowcaseCombo
    TZ UIA Collapse    ComboBox    ShowcaseCombo

06 Button invokes and Calendar is available
    TZ UIA Select    TabItem    StandardControlsTab
    TZ UIA Invoke    Button    ShowcaseActionButton
    ${calendar}=    TZ UIA Get Capabilities    Calendar    ShowcaseCalendar
    Should Be Equal As Strings    ${calendar}[controlType]    Calendar

07 ProgressBar exposes numeric state
    TZ UIA Select    TabItem    SettingsTab
    ${progress}=    TZ UIA Get State    ProgressBar    QualityProgress
    Should Be Equal As Numbers    ${progress}[minimum]    0
    Should Be Equal As Numbers    ${progress}[maximum]    100

08 List selection reports only technical identities
    TZ UIA Select    TabItem    OptionsTab
    TZ UIA Select    ListItem    OptionBusiness
    ${selection}=    TZ UIA Get Selection    List    ShowcaseOptionsList
    Should Be Equal As Integers    ${selection}[count]    1
    Dictionary Should Not Contain Key    ${selection}    names

09 DatePicker opens calendar and selects a date
    TZ UIA Select    TabItem    SettingsTab
    ${date}=    TZ UIA Get Capabilities    DatePicker    ReviewDatePicker
    Should Be Equal As Strings    ${date}[controlType]    Custom
    List Should Contain Value    ${date}[supportedPatterns]    Value
    List Should Contain Value    ${date}[supportedPatterns]    ExpandCollapse
    ${picked}=    TZ UIA Pick Date    DatePicker    ReviewDatePicker
    Should Be True    ${picked}[calendarOpened]
    Should Be True    ${picked}[dayClicked]
    Should Be True    ${picked}[dateChanged]
    Should Be True    ${picked}[calendarClosed]
    ${after}=    TZ UIA Get State    DatePicker    ReviewDatePicker
    Should Be Equal    ${after}[expandCollapseState]    collapsed

*** Keywords ***
Verify Showcase Started
    Should Not Be Equal As Strings    ${APP_PID}    ${NONE}
    Wait Until Keyword Succeeds    20s    500ms    TZ UIA Get Capabilities    TabItem    UiShowcasePageTab
    TZ UIA Select    TabItem    UiShowcasePageTab
    Log To Console    [TestZombie Windows] Extended UIA Control Lab detected in PID ${APP_PID}.
