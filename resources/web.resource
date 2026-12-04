*** Settings ***
Documentation     Shared keywords for the Ticket Desk lab (demo/index.html).
Library           SeleniumLibrary
Variables         ../data/env.py

*** Keywords ***
Open QA Lab
    [Documentation]    Opens the lab page and applies the shared timeout.
    Open Browser    ${BASE_URL}    ${BROWSER}
    Set Window Size    1280    900
    Set Selenium Timeout    ${WAIT}
    Wait Until Element Is Visible    css:[data-testid="login-email"]

Close QA Lab
    Close All Browsers

Login As
    [Documentation]    Fills the login form and submits it without asserting the result.
    ...                Negative tests reuse this to check the error state.
    [Arguments]    ${email}    ${password}
    Wait Until Element Is Visible    css:[data-testid="login-email"]
    Input Text        css:[data-testid="login-email"]       ${email}
    Input Password    css:[data-testid="login-password"]    ${password}
    Click Button      css:[data-testid="login-submit"]

Login With Demo Account
    [Documentation]    Happy-path login: submits the demo account and waits for the dashboard.
    Login As    ${DEMO_USER}    ${DEMO_PASSWORD}
    Wait Until Element Is Visible    css:[data-testid="dashboard"]

Create Ticket
    [Documentation]    Submits a ticket title. Validation is asserted by the calling test.
    [Arguments]    ${title}
    Wait Until Element Is Visible    css:[data-testid="ticket-title"]
    Input Text      css:[data-testid="ticket-title"]    ${title}
    Click Button    css:[data-testid="ticket-submit"]
