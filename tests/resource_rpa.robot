*** Settings ***
Documentation    Native RPA.Windows calls inside imported resources. No TestZombie keywords.
Library    RPA.Windows
Resource    resources/native/rpa_bridge.resource

*** Variables ***
${WINDOW}    name:TestZombie WPF Demo

*** Test Cases ***
Customer Onboarding With Imported Resources
    Set Global Timeout    5
    Control Window    ${WINDOW}
    Complete Imported RPA Onboarding
    ${status}=    Get Element    id:OperationStatus
    Should Not Be Equal    ${status}    ${None}
