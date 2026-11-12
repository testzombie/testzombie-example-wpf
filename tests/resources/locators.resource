*** Variables ***
# Original Level-0 XPath locators. DO NOT change these for Level 1:
# the missing elements demonstrate the break without Self-Healing.
${CUSTOMER_NAME}       //Edit[@AutomationId='CustomerNameInput']
${CUSTOMER_EMAIL}      //Edit[@AutomationId='CustomerEmailInput']
${CUSTOMER_COMPANY}    //Edit[@AutomationId='CustomerCompanyInput']
${CUSTOMER_TIER}       //ComboBox[@AutomationId='CustomerTierSelect']
${SAVE_CUSTOMER}       //Button[@AutomationId='SaveCustomerButton']

# Stable IDs across mutation levels
${RESET_DEMO}          //Button[@AutomationId='ResetDemoButton']
${ACTIVE_IDS}          //Text[@AutomationId='CurrentAutomationIds']
${OPERATION_STATUS}    //Text[@AutomationId='OperationStatus']
${LAST_CREATED}        //Text[@AutomationId='LastCreatedCustomer']
${CUSTOMER_COUNT}      //Text[@AutomationId='CustomerCountValue']
${VERIFIED_CUSTOMER}   //CheckBox[@AutomationId='VerifiedCustomerCheckbox']
