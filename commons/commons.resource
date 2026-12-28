*** Settings ***
Library    SeleniumLibrary
Library    OperatingSystem
Library    EndpointWait.py

*** Variables ***
${TIMEOUT_ENDPOINTS}    30s

*** Keywords ***
Clicar E Aguardar Endpoints
    [Documentation]    Um clique na sessão atual. Cada rota ocupa uma célula MÉTODO /caminho [status].
    [Arguments]    ${locator}    @{endpoints}    ${timeout}=${TIMEOUT_ENDPOINTS}
    ${limite}=    Validar Espera    ${timeout}    ${endpoints}
    ${script}=    Get File    ${CURDIR}/monitor.js
    TRY
        ${nomes}=    Execute Javascript    ${script}    ARGUMENTS    ${endpoints}
        Log    Aguardando endpoints (${timeout}) - ${nomes}    console=yes
        Click Element    ${locator}
        ${resultado}=    Aguardar Respostas    ${limite}
        RETURN    ${resultado}
    FINALLY
        Run Keyword And Ignore Error    Execute Javascript    window.__rfEsperaApi?.encerrar();
    END
