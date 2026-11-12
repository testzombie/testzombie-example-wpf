*** Keywords ***
Enter Customer Fields Using Native RPA
    Set Value    id:CustomerNameInput    Max Mustermann
    Set Value    id:CustomerEmailInput    max.mustermann@example.test
    Set Value    id:CustomerCompanyInput    Muster AG

Save Customer Using Native RPA
    Click    id:SaveCustomerButton
