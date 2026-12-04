*** Settings ***
Documentation    Local API contract. Each test owns its session.
Library          RequestsLibrary
Library          Collections
Library          DateTime
Variables        ../../data/env.py
Test Setup       Create Session    lab    ${BASE_URL}
Test Teardown    Delete All Sessions

*** Test Cases ***
Service Is Healthy
    [Tags]    api    smoke
    ${response}=    GET On Session    lab    /api/health    expected_status=200
    ${body}=    Set Variable    ${response.json()}
    Should Be Equal    ${body}[status]    ok

Authenticated User Can Create Ticket
    [Tags]    api    smoke    tickets
    ${credentials}=    Create Dictionary    email=${DEMO_USER}    password=${DEMO_PASSWORD}
    ${login}=    POST On Session    lab    /api/login    json=${credentials}    expected_status=200
    ${token}=    Set Variable    ${login.json()}[token]
    ${headers}=    Create Dictionary    Authorization=Bearer ${token}
    ${suffix}=    Get Current Date    result_format=%Y%m%d%H%M%S%f
    ${payload}=    Create Dictionary    title=API ticket ${suffix}
    ${created}=    POST On Session    lab    /api/tickets    json=${payload}    headers=${headers}    expected_status=201
    ${body}=    Set Variable    ${created.json()}
    Dictionary Should Contain Key    ${body}    id
    Should Be Equal    ${body}[title]    ${payload}[title]
    Should Be Equal    ${body}[status]    open
    ${listed}=    GET On Session    lab    /api/tickets    headers=${headers}    expected_status=200
    Should Contain    ${listed.json()}    ${body}

Unauthenticated Request Is Rejected
    [Tags]    api    regression    negative
    ${payload}=    Create Dictionary    title=Unauthorized ticket
    ${response}=    POST On Session    lab    /api/tickets    json=${payload}    expected_status=401
    Should Be Equal    ${response.json()}[error]    Unauthorized

Authenticated Empty Title Is Rejected
    [Tags]    api    regression    negative
    ${credentials}=    Create Dictionary    email=${DEMO_USER}    password=${DEMO_PASSWORD}
    ${login}=    POST On Session    lab    /api/login    json=${credentials}    expected_status=200
    ${headers}=    Create Dictionary    Authorization=Bearer ${login.json()}[token]
    ${payload}=    Create Dictionary    title=${EMPTY}
    ${response}=    POST On Session    lab    /api/tickets    json=${payload}    headers=${headers}    expected_status=400
    Should Be Equal    ${response.json()}[error]    Title is required

TC-4-api Whitespace Title Is Rejected
    [Tags]    api    regression    negative
    ${credentials}=    Create Dictionary    email=${DEMO_USER}    password=${DEMO_PASSWORD}
    ${login}=    POST On Session    lab    /api/login    json=${credentials}    expected_status=200
    ${headers}=    Create Dictionary    Authorization=Bearer ${login.json()}[token]
    ${payload}=    Create Dictionary    title=${SPACE * 5}
    ${response}=    POST On Session    lab    /api/tickets    json=${payload}    headers=${headers}    expected_status=400
    Should Be Equal    ${response.json()}[error]    Title is required

TC-5-api Wrong Password Login Is Rejected
    [Tags]    api    regression    negative
    ${credentials}=    Create Dictionary    email=${DEMO_USER}    password=WrongPassword123!
    ${response}=    POST On Session    lab    /api/login    json=${credentials}    expected_status=401
    ${body}=    Set Variable    ${response.json()}
    Should Be Equal    ${body}[error]    Invalid email or password
    Dictionary Should Not Contain Key    ${body}    token
    
TC-6-api Token After Logout Is Rejected
    [Tags]    api    regression    security
    ${credentials}=    Create Dictionary    email=${DEMO_USER}    password=${DEMO_PASSWORD}
    ${login}=    POST On Session    lab    /api/login    json=${credentials}    expected_status=200
    ${headers}=    Create Dictionary    Authorization=Bearer ${login.json()}[token]
    ${empty}=    Create Dictionary
    POST On Session    lab    /api/logout    json=${empty}    headers=${headers}    expected_status=200
    ${response}=    GET On Session    lab    /api/tickets    headers=${headers}    expected_status=401
    Should Be Equal    ${response.json()}[error]    Unauthorized