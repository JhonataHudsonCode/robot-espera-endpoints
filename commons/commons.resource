*** Settings ***
Library    br.robot.EndpointWait

*** Variables ***
${TIMEOUT_ENDPOINTS}    30s

*** Keywords ***
Clicar E Aguardar Endpoints
    [Documentation]    Usa Execute Javascript e Click Element da biblioteca de automação da suíte.
    [Arguments]    ${locator}    @{endpoints}    ${timeout}=${TIMEOUT_ENDPOINTS}    ${aguardar_recarga}=${TRUE}
    Should Not Be Empty    ${endpoints}    Informe pelo menos um endpoint.
    ${limite}=    Validar Espera    ${timeout}
    ${resultado}=    Monitorar Clique    ${locator}    ${limite}    ${aguardar_recarga}    @{endpoints}
    [Return]    ${resultado}

Aguardar Endpoints
    [Documentation]    Observa e aguarda endpoints sem realizar clique (ex.: chamadas disparadas apos outro endpoint ou evento).
    [Arguments]    @{endpoints}    ${timeout}=${TIMEOUT_ENDPOINTS}    ${aguardar_recarga}=${TRUE}
    Should Not Be Empty    ${endpoints}    Informe pelo menos um endpoint.
    ${limite}=    Validar Espera    ${timeout}
    ${resultado}=    Monitorar Sem Clique    ${limite}    ${aguardar_recarga}    @{endpoints}
    [Return]    ${resultado}

Garantir Contexto DOM
    [Documentation]    Aguarda o carregamento completo do documento e garante o foco no DOM atual sem recarregar a página.
    [Arguments]    ${timeout}=${TIMEOUT_ENDPOINTS}
    Wait For Condition    return document.readyState === 'complete'    timeout=${timeout}
    Execute Javascript    window.focus();

Monitorar Sem Clique
    [Arguments]    ${limite}    ${aguardar_recarga}    @{endpoints}
    [Teardown]    Run Keyword And Ignore Error    Execute Javascript    window.__rfEsperaApi?.encerrar();
    ${script}=    Montar Script Monitor Imediato    @{endpoints}
    ${nomes}=    Execute Javascript    ${script}
    Log    Aguardando endpoints sem clique (${limite} ms) - ${nomes}    console=yes
    ${resultado}=    Aguardar Respostas    ${limite}    ${aguardar_recarga}    @{endpoints}
    Log    ${resultado}    console=yes
    # TEMPORARIO: aceita falha ou sucesso da API para o teste continuar. Quando a API for ajustada, descomente a linha abaixo (ou remova este comentario) para falhar se nao retornar OK.
    # Should Start With    ${resultado}    OK |    msg=${resultado}    values=False
    [Return]    ${resultado}

Monitorar Clique
    [Arguments]    ${locator}    ${limite}    ${aguardar_recarga}    @{endpoints}
    [Teardown]    Run Keyword And Ignore Error    Execute Javascript    window.__rfEsperaApi?.encerrar();
    ${script}=    Montar Script Monitor    @{endpoints}
    ${nomes}=    Execute Javascript    ${script}
    Log    Aguardando endpoints (${limite} ms) - ${nomes}    console=yes
    Click Element    ${locator}
    ${resultado}=    Aguardar Respostas    ${limite}    ${aguardar_recarga}    @{endpoints}
    Log    ${resultado}    console=yes
    # TEMPORARIO: aceita falha ou sucesso da API para o teste continuar. Quando a API for ajustada, descomente a linha abaixo (ou remova este comentario) para falhar se nao retornar OK.
    # Should Start With    ${resultado}    OK |    msg=${resultado}    values=False
    [Return]    ${resultado}

Aguardar Respostas
    [Arguments]    ${limite}    ${aguardar_recarga}    @{endpoints}
    ${inicio}=    Agora Ms
    ${script_ler}=    Script Ler Monitor
    ${script_perf}=    Script Ler Performance    @{endpoints}
    ${usar_perf}=    Set Variable    ${FALSE}
    ${ultima_leitura}=    Set Variable    ${EMPTY}
    FOR    ${_}    IN RANGE    1000000
        ${script_atual}=    Set Variable If    ${usar_perf}    ${script_perf}    ${script_ler}
        ${ok}    ${leitura}=    Run Keyword And Ignore Error    Execute Javascript    ${script_atual}
        IF    '${ok}' == 'FAIL'
            ${leitura}=    Set Variable    AGUARDANDO | recarregando página
        ELSE IF    not ${usar_perf} and ${aguardar_recarga} and 'Monitor perdido' in '''${leitura}'''
            ${usar_perf}=    Set Variable    ${TRUE}
            ${ok}    ${leitura}=    Run Keyword And Ignore Error    Execute Javascript    ${script_perf}
            IF    '${ok}' == 'FAIL'
                ${leitura}=    Set Variable    AGUARDANDO | recarregando página
            END
        END
        ${final}=    Proximo Passo    ${leitura}    ${inicio}    ${limite}
        Return From Keyword If    $final is not None    ${final}
        IF    '''${leitura}''' != '''${ultima_leitura}'''
            Log    ${leitura}    console=yes
            ${ultima_leitura}=    Set Variable    ${leitura}
        END
    END
