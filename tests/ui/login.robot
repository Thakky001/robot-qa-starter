*** Settings ***
Documentation    Login behavior, including independent negative cases.
Resource         ../../resources/web.resource
Test Setup       Open QA Lab
Test Teardown    Close QA Lab

*** Test Cases ***
Valid User Can Login And Logout
    [Tags]    ui    smoke    login
    Login With Demo Account
    Click Button    css:[data-testid="logout"]
    Wait Until Element Is Visible    css:[data-testid="login-email"]
    Element Should Not Be Visible    css:[data-testid="dashboard"]

Wrong Password Is Rejected
    [Tags]    ui    regression    login    negative
    Login As    ${DEMO_USER}    wrong-password
    Wait Until Element Is Visible    css:[data-testid="login-error"]
    Element Text Should Be    css:[data-testid="login-error"]    Invalid email or password
    Element Should Not Be Visible    css:[data-testid="dashboard"]

Invalid Accounts Are Rejected
    [Tags]    ui    regression    login    data-driven
    [Template]    Login Should Fail
    wrong@example.test    wrong-password
    qa@example.test       wrong-password

*** Keywords ***
Login Should Fail
    [Arguments]    ${email}    ${password}
    Reload Page
    Wait Until Element Is Visible    css:[data-testid="login-email"]
    Login As    ${email}    ${password}
    Wait Until Element Is Visible    css:[data-testid="login-error"]
    Element Text Should Be    css:[data-testid="login-error"]    Invalid email or password
    Element Should Not Be Visible    css:[data-testid="dashboard"]
