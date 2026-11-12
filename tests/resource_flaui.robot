*** Settings ***
Documentation    Native FlaUI calls inside deeply imported resources. No TestZombie keywords.
Library    FlaUILibrary    uia=UIA3    timeout=2000    screenshot_on_failure=True    screenshot_mode=FILE    screenshot_suffix=png
Library    OperatingSystem
Resource    resources/native/flaui_bridge.resource
Suite Setup    Start Local WPF App
Suite Teardown    Stop Local WPF App

*** Variables ***
${APP_EXE}    ${EMPTY}
${UI_LEVEL}    0
${APP_PID}    ${NONE}

*** Test Cases ***
Customer Onboarding With Imported Resources
    Complete Imported Customer Onboarding

*** Keywords ***
Start Local WPF App
    Should Not Be Empty    ${APP_EXE}
    File Should Exist    ${APP_EXE}
    ${pid}=    Launch Application With Args    ${APP_EXE}    --mutation-level ${UI_LEVEL}
    Set Suite Variable    ${APP_PID}    ${pid}
    Wait Until Element Exist    //Button[@AutomationId='ResetDemoButton']    20x    500ms

Stop Local WPF App
    IF    $APP_PID is not None
        Run Keyword And Ignore Error    Close Application    ${APP_PID}
    END
