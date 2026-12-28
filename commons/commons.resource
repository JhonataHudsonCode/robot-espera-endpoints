*** Settings ***
Library    br.robot.EndpointWait

*** Variables ***
${TIMEOUT_ENDPOINTS}    30s

*** Keywords ***
Clicar E Aguardar Endpoints
    [Documentation]    Usa Get Webdriver e Click Element da biblioteca de automação da suíte.
    [Arguments]    ${locator}    @{endpoints}    ${timeout}=${TIMEOUT_ENDPOINTS}
    Should Not Be Empty    ${endpoints}    Informe pelo menos um endpoint.
    ${limite}=    Validar Espera    ${timeout}
    ${driver}=    Get Webdriver
    ${resultado}=    Monitorar Clique    ${driver}    ${locator}    ${limite}    @{endpoints}
    [Return]    ${resultado}

Monitorar Clique
    [Arguments]    ${driver}    ${locator}    ${limite}    @{endpoints}
    [Teardown]    Run Keyword And Ignore Error    Encerrar Monitor    ${driver}
    ${nomes}=    Instalar Monitor    ${driver}    @{endpoints}
    Log    Aguardando endpoints (${limite} ms) - ${nomes}    console=yes
    Click Element    ${locator}
    ${resultado}=    Aguardar Respostas    ${driver}    ${limite}
    Log    ${resultado}    console=yes
    Should Start With    ${resultado}    OK |    msg=${resultado}    values=False
    [Return]    ${resultado}
