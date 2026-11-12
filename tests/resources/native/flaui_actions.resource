*** Settings ***
Resource    ../locators.resource

*** Keywords ***
Enter Customer Fields Using Native FlaUI
    Set Text To Textbox    ${CUSTOMER_NAME}    Max Mustermann
    Set Text To Textbox    ${CUSTOMER_EMAIL}    max.mustermann@example.test
    Set Text To Textbox    ${CUSTOMER_COMPANY}    Muster AG
    Select Combobox Item By Name    ${CUSTOMER_TIER}    Business
    Set Checkbox State    ${VERIFIED_CUSTOMER}    ${True}

Save Customer Using Native FlaUI
    Click    ${SAVE_CUSTOMER}
