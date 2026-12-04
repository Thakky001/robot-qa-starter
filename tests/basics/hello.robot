*** Settings ***
Documentation    First test. No browser or demo server required.

*** Test Cases ***
First Robot Test
    [Tags]    basics    smoke
    ${actual}=    Set Variable    Hello QA
    Should Be Equal    ${actual}    Hello Robot
    Log    Robot is ready
