*** Settings ***
Documentation    Test aggressive fill Business Unit Code dengan login otomatis, search, pilih AHG_PIE, dan klik OK
Library          SeleniumLibrary
Library          Dialogs
Library          String
Library          Collections

*** Variables ***
${URL}           https://mingle-portal.eu3.inforcloudsuite.com/v2/XLR2LYG2SRF8NK3A_TST
${BROWSER}       Chrome
${USERNAME}      yohanes.liverto@aryaduta.com
${PASSWORD}      Ahg@2025!
${BU_CODE}       AJK
${BU_DESC}       Aryaduta Jakarta
${TRANSACTION_TYPE}    DML_FB

*** Test Cases ***
Aggressive Fill Business Unit AJK
    [Documentation]    Login otomatis, pause setelah login, search pie, langsung isi Business Unit dengan AJK
    Open SunSystems
    Login To SunSystems
    Verify Login Successful
    Pause Execution    Login sukses? Klik OK untuk lanjut
    Search With Pie With Retry
    Direct Fill Business Unit Code    ${BU_CODE}
    Press Enter After BU Code
    Select AHG PIE With Enter
    Fill Purchase Transaction Type    ${TRANSACTION_TYPE}
    Sleep    2s
    Close Browser

*** Keywords ***
Open SunSystems
    Open Browser    ${URL}    ${BROWSER}
    Maximize Browser Window
    Set Selenium Timeout    20s

Login To SunSystems
    Wait Until Page Contains Element    id=username    20s
    Input Text    id=username    ${USERNAME}
    ${status}    ${msg}=    Run Keyword And Ignore Error    Input Text    id=password    ${PASSWORD}
    Run Keyword If    '${status}' == 'FAIL'    Run Keyword And Ignore Error    Input Text    name=password    ${PASSWORD}
    Run Keyword If    '${status}' == 'FAIL'    Run Keyword And Ignore Error    Input Text    //input[@type="password"]    ${PASSWORD}
    Press Keys    None    ENTER
    Wait Until Page Contains    Home    20s

Verify Login Successful
    ${url}    Get Location
    Log    Current URL: ${url}
    ${home_visible}    Run Keyword And Return Status    Page Should Contain    Home
    ${dashboard_visible}    Run Keyword And Return Status    Page Should Contain    Dashboard
    Run Keyword If    not ${home_visible} and not ${dashboard_visible}
    ...    Log    WARNING: Login may not have been successful - no expected page elements found
    ...    ELSE
    ...    Log    Login verified successfully

Pause Execution
    [Arguments]    ${message}
    Dialogs.Pause Execution    ${message}

Search With Pie Improved
    Log    Mencari field search untuk input "pie"...
    Sleep    2s
    
    # Coba isi search field dengan cepat
    ${search_inputs}    Get WebElements    //input[@type='search'] | //input[contains(@placeholder, 'search')] | //input[contains(@class, 'search')]
    
    FOR    ${input}    IN    @{search_inputs}
        ${visible}    Run Keyword And Return Status    Element Should Be Visible    ${input}
        Continue For Loop If    not ${visible}
        
        Click Element    ${input}
        Clear Element Text    ${input}
        Input Text    ${input}    pie
        Press Keys    ${input}    ENTER
        Sleep    1s
        Return From Keyword
    END
    
    # Fallback: langsung tekan keyboard
    Press Keys    None    p
    Press Keys    None    i
    Press Keys    None    e
    Sleep    1s
    Press Keys    None    ENTER

Search With Pie With Retry
    [Arguments]    ${retries}=2    ${delay}=3s
    FOR    ${attempt}    IN RANGE    ${retries}
        Log    Search attempt ${attempt + 1} of ${retries}
        ${success}    Run Keyword And Return Status    Search With Pie Improved
        Return From Keyword If    ${success}    Search successful on attempt ${attempt + 1}
        Sleep    ${delay}
    END
    Fail    Failed to search after ${retries} attempts

Direct Fill Business Unit Code
    [Arguments]    ${bu_code}
    Log    Mengisi Business Unit Code dengan ${bu_code}...
    Sleep    2s
    
    # Cari field Business Unit dengan selector yang paling umum
    ${bu_selectors}    Create List
    ...    //input[contains(@id, 'businessunit')]
    ...    //input[contains(@name, 'businessunit')]
    ...    //input[contains(@id, 'bu')]
    ...    //input[contains(@name, 'bu')]
    ...    //input[@placeholder='Business Unit']
    ...    //input[@placeholder='BU']
    
    FOR    ${selector}    IN    @{bu_selectors}
        ${count}    Get Element Count    ${selector}
        Continue For Loop If    ${count} == 0
        
        ${element}    Get WebElement    ${selector}
        ${visible}    Run Keyword And Return Status    Element Should Be Visible    ${element}
        Continue For Loop If    not ${visible}
        
        Click Element    ${element}
        Clear Element Text    ${element}
        Input Text    ${element}    ${bu_code}
        Sleep    0.5s
        Return From Keyword
    END
    
    # Jika tidak ditemukan field spesifik, coba field input pertama yang terlihat
    ${visible_inputs}    Get WebElements    //input[not(@type='hidden') and not(@readonly) and not(@disabled)]
    FOR    ${input}    IN    @{visible_inputs}
        ${visible}    Run Keyword And Return Status    Element Should Be Visible    ${input}
        Continue For Loop If    not ${visible}
        
        Click Element    ${input}
        Clear Element Text    ${input}
        Input Text    ${input}    ${bu_code}
        Sleep    0.5s
        Return From Keyword
    END
    
    # Ultimate fallback: tekan keyboard langsung
    Press Keys    None    A
    Press Keys    None    J
    Press Keys    None    K
    Sleep    1s

Press Enter After BU Code
    Log    Menekan Enter setelah mengisi BU Code...
    Press Keys    None    ENTER
    Sleep    2s

Select AHG PIE With Enter
    Log    Memilih AHG_PIE dengan Enter...
    Sleep    2s
    
    # Tekan Enter untuk memilih item pertama (asumsi AHG_PIE adalah yang pertama)
    Press Keys    None    ENTER
    Sleep    1s
    
    # Tekan Enter lagi untuk konfirmasi
    Press Keys    None    ENTER
    Sleep    2s

Fill Purchase Transaction Type
    [Arguments]    ${transaction_type}
    Log    Mengisi Purchase Transaction Type dengan ${transaction_type}...
    Sleep    2s
    
    # Cari field transaction type
    ${transaction_selectors}    Create List
    ...    //input[contains(@id, 'transaction')]
    ...    //input[contains(@name, 'transaction')]
    ...    //input[contains(@id, 'R1')]
    ...    //input[contains(@name, 'R1')]
    ...    //input[@placeholder='Transaction Type']
    
    FOR    ${selector}    IN    @{transaction_selectors}
        ${count}    Get Element Count    ${selector}
        Continue For Loop If    ${count} == 0
        
        ${element}    Get WebElement    ${selector}
        ${visible}    Run Keyword And Return Status    Element Should Be Visible    ${element}
        Continue For Loop If    not ${visible}
        
        Click Element    ${element}
        Clear Element Text    ${element}
        Input Text    ${element}    ${transaction_type}
        Press Keys    ${element}    TAB
        Sleep    2s
        Return From Keyword
    END
    
    # Fallback: cari field input dan isi
    ${visible_inputs}    Get WebElements    //input[not(@type='hidden') and not(@readonly) and not(@disabled)]
    FOR    ${input}    IN    @{visible_inputs}
        ${visible}    Run Keyword And Return Status    Element Should Be Visible    ${input}
        Continue For Loop If    not ${visible}
        
        Click Element    ${input}
        Clear Element Text    ${input}
        Input Text    ${input}    ${transaction_type}
        Press Keys    ${input}    TAB
        Sleep    2s
        Return From Keyword
    END
    
    # Ultimate fallback: keyboard
    Press Keys    None    D
    Press Keys    None    M
    Press Keys    None    L
    Press Keys    None    _
    Press Keys    None    F
    Press Keys    None    B
    Sleep    10s
    Press Keys    None    TAB