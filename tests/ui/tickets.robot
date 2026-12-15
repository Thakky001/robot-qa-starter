*** Settings ***
Documentation    Ticket creation and required-field validation.
Resource         ../../resources/web.resource
Library          DateTime
Test Setup       Open QA Lab
Test Teardown    Close QA Lab

*** Test Cases ***
User Can Create A Ticket
    [Tags]    ui    smoke    tickets
    Login With Demo Account
    ${suffix}=    Get Current Date    result_format=%Y%m%d%H%M%S%f
    ${title}=    Set Variable    QA ticket ${suffix}
    Create Ticket    ${title}
    Wait Until Element Contains    css:[data-testid="ticket-list"]    ${title}
    Element Text Should Be    css:[data-testid="ticket-status"]    Ticket created

Empty Title Is Rejected
    [Tags]    ui    regression    tickets    negative
    Login With Demo Account
    ${before}=    Get Element Count    css:[data-testid="ticket-row"]
    Create Ticket    ${EMPTY}
    Wait Until Element Is Visible    css:[data-testid="ticket-error"]
    Element Text Should Be    css:[data-testid="ticket-error"]    Title is required
    ${after}=    Get Element Count    css:[data-testid="ticket-row"]
    Should Be Equal As Integers    ${after}    ${before}

Title Longer Than Limit Is Rejected
    [Tags]    ui    regression    boundary
    Login With Demo Account
    ${before}=    Get Element Count    css:[data-testid="ticket-row"]
    ${title}=    Evaluate    "A" * 81
    Create Ticket    ${title}
    Wait Until Element Contains    css:[data-testid="ticket-error"]    Title must be 80 characters or fewer
    ${after}=    Get Element Count    css:[data-testid="ticket-row"]
    Should Be Equal As Integers    ${after}    ${before}

TC-UI-01 Minimum 1-Character Title Is Accepted
    [Tags]    ui    regression    boundary
    Login With Demo Account
    ${before}=    Get Element Count    css:[data-testid="ticket-row"]
    ${expected_id}=    Evaluate        ${before} + 1
    ${title}=          Set Variable         A
    Create Ticket    ${title}
    Wait Until Element Is Visible           css:[data-testid="ticket-status"]
    Element Text Should Be    css:[data-testid="ticket-status"]    Ticket created
    Element Should Not Be Visible           css:[data-testid="ticket-error"]
    ${after}=          Get Element Count    css:[data-testid="ticket-row"]
    Should Be Equal As Integers             ${after}    ${expected_id}
    Element Text Should Be    css:[data-testid="ticket-row"]:last-child    \#${expected_id} · ${title} · open

TC-UI-02 Maximum 80-Character Title Is Accepted
    [Tags]    ui    regression    boundary
    Login With Demo Account
    ${before}=    Get Element Count    css:[data-testid="ticket-row"]
    ${expected_id}=    Evaluate        ${before} + 1
    ${title}=          Evaluate        "A" * 80
    Create Ticket    ${title}
    Wait Until Element Is Visible           css:[data-testid="ticket-status"]
    Element Text Should Be    css:[data-testid="ticket-status"]    Ticket created
    Element Should Not Be Visible           css:[data-testid="ticket-error"]
    ${after}=          Get Element Count    css:[data-testid="ticket-row"]
    Should Be Equal As Integers             ${after}    ${expected_id}
    Element Text Should Be    css:[data-testid="ticket-row"]:last-child    \#${expected_id} · ${title} · open

TC-UI-03 Over-Limit 81-Character Title Is Rejected
    [Tags]    ui    regression    boundary
    Login With Demo Account
    ${before}=    Get Element Count    css:[data-testid="ticket-row"]
    ${title}=    Evaluate    "A" * 81
    Create Ticket    ${title}
    Wait Until Element Contains    css:[data-testid="ticket-error"]    Title must be 80 characters or fewer
    ${after}=    Get Element Count    css:[data-testid="ticket-row"]
    Should Be Equal As Integers    ${after}    ${before}
