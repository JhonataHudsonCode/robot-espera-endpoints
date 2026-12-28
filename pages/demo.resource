*** Settings ***
Resource    ../commons/commons.resource
Resource    ../elements/demo.resource

*** Keywords ***
Pesquisar Clientes
    Clicar E Aguardar Endpoints    ${BTN_PESQUISAR}    GET /api/clientes
    Wait Until Element Contains    id=resultado    Clientes carregados

Salvar Sinistro
    ${resultado}=    Clicar E Aguardar Endpoints
    ...    ${BTN_SALVAR}
    ...    POST /api/sinistro 201
    ...    GET /api/documentos
    ...    GET /api/segurado 200
    ...    timeout=45s
    [Return]    ${resultado}

Validar Rejeicao Do Cadastro
    Clicar E Aguardar Endpoints    ${BTN_REJEITAR}    POST /api/sinistro 422
