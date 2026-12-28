*** Settings ***
Resource    ../commons/commons.resource

*** Variables ***
${BTN_SALVAR}     id=salvar
${MSG_SUCESSO}    id=mensagem-sucesso

*** Keywords ***
Salvar Cadastro
    [Documentation]    Substitui o Click Element por Clicar E Aguardar Endpoints e aguarda a UI.
    Clicar E Aguardar Endpoints
    ...    ${BTN_SALVAR}
    ...    POST /api/cadastro 201
    ...    GET /api/resumo
    ...    timeout=30s
    Wait Until Element Is Visible    ${MSG_SUCESSO}
