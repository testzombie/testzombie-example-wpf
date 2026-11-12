*** Settings ***
Documentation       Phase 1: native Robot Framework + FlaUILibrary, no TestZombie wrapper and no Healing.
...                 Run exactly the same .robot file against WPF mutation Level 0 and Level 1.
Library             FlaUILibrary    uia=UIA3    timeout=2000    screenshot_on_failure=True    screenshot_mode=FILE    screenshot_suffix=png
Library             OperatingSystem
Resource            resources/locators.resource
Suite Setup         Start WPF Playground
Suite Teardown      Stop WPF Playground

*** Variables ***
${APP_EXE}           ${EMPTY}
${UI_LEVEL}          0
${APP_PID}           ${NONE}

*** Test Cases ***
01 Playground ist erreichbar und Mutation ist aktiv
    [Documentation]    Stable control and visible AutomationIds confirm that the expected WPF UI is running.
    [Tags]    smoke    stable
    Element Should Exist    ${RESET_DEMO}
    ${expected}=    Set Variable If    '${UI_LEVEL}' == '0'    CustomerNameInput    '${UI_LEVEL}' == '1'    ContactFullNameBox    AccountOwnerTextBox
    Name Contains Text    ${expected}    ${ACTIVE_IDS}

02 Kunden Onboarding mit bestehenden Level-0-Locatoren
    [Documentation]    Level 0 should PASS. Level 1 should FAIL at the first old AutomationId.
    ...                Intentional negative proof: original test does not know new locators.
    [Tags]    onboarding    locator-sensitive    phase1
    Set Text To Textbox          ${CUSTOMER_NAME}       Max Mustermann
    Set Text To Textbox          ${CUSTOMER_EMAIL}      max.mustermann@example.test
    Set Text To Textbox          ${CUSTOMER_COMPANY}    Muster AG
    Select Combobox Item By Name    ${CUSTOMER_TIER}    Business
    Set Checkbox State          ${VERIFIED_CUSTOMER}   ${True}
    Click                       ${SAVE_CUSTOMER}
    Wait Until Keyword Succeeds    8s    500ms    Name Contains Text    max.mustermann@example.test    ${LAST_CREATED}
    Name Contains Text          erfolgreich    ${OPERATION_STATUS}
    Name Contains Text          3 Kunden    ${CUSTOMER_COUNT}

*** Keywords ***
Start WPF Playground
    Should Not Be Empty    ${APP_EXE}    APP_EXE must point to the built Windows exe (use run.ps1).
    File Should Exist    ${APP_EXE}
    ${pid}=    Launch Application With Args    ${APP_EXE}    --mutation-level ${UI_LEVEL}
    Set Suite Variable    ${APP_PID}    ${pid}
    Wait Until Element Exist    ${RESET_DEMO}    20x    500ms

Stop WPF Playground
    IF    $APP_PID is not None
        Run Keyword And Ignore Error    Close Application    ${APP_PID}
    END
