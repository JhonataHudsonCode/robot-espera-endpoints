*** Settings ***
Resource          ../pages/demo.resource
Library           LocalServer.py
Suite Setup       Abrir Ambiente
Suite Teardown    Fechar Ambiente
Test Setup        Go To    ${BASE}
Test Teardown     Conferir Limpeza

*** Variables ***
${BROWSER}    edge

*** Test Cases ***
Resposta imediata preserva corpo e ignora query
    Pesquisar Clientes
    Element Text Should Be    id=contador    1

POST e GET paralelo aguardam inclusive XHR lento
    ${resumo}=    Salvar Sinistro
    Should Contain    ${resumo}    POST /api/sinistro -> HTTP 201
    Should Contain    ${resumo}    GET /api/documentos -> HTTP 204
    Element Text Should Be    id=contador    1

Ordem inversa
    Cenario    sequencia
    Clicar E Aguardar Endpoints    id=executar    GET /a    GET /b

Erro HTTP interrompe mesmo com pendencia
    [Timeout]    10s
    Cenario    erro
    Run Keyword And Expect Error    ERRO | *HTTP 500*    Clicar E Aguardar Endpoints
    ...    id=executar    GET /erro    GET /ausente

Rejeicao esperada
    Validar Rejeicao Do Cadastro

Status exato divergente
    Run Keyword And Expect Error    *HTTP 201 (esperado 200)*    Clicar E Aguardar Endpoints
    ...    id=salvar    POST /api/sinistro 200

Metodo e caminho exatos
    Cenario    parecido
    Run Keyword And Expect Error    Timeout | GET /item -> não iniciado    Clicar E Aguardar Endpoints
    ...    id=executar    GET /item    timeout=500ms

Origem diferente nao satisfaz URL absoluta
    Run Keyword And Expect Error    Timeout | *não iniciado    Clicar E Aguardar Endpoints
    ...    id=pesquisar    GET https://example.invalid/api/clientes    timeout=500ms

Timeout mostra os dois estados
    Cenario    parado
    Run Keyword And Expect Error    Timeout | *em andamento*não iniciado    Clicar E Aguardar Endpoints
    ...    id=executar    GET /lento    GET /ausente    timeout=400ms

Cancelamento XHR
    Cenario    cancelar
    Run Keyword And Expect Error    ERRO | *cancelado*    Clicar E Aguardar Endpoints    id=executar    GET /lento

Falha de rede fetch
    Cenario    rede
    Run Keyword And Expect Error    ERRO | *falha de rede*    Clicar E Aguardar Endpoints    id=executar    GET /offline

Recarga perde monitor
    Cenario    recarga
    Run Keyword And Expect Error    ERRO | *    Clicar E Aguardar Endpoints    id=executar    GET /ausente

Erro do clique preservado
    Run Keyword And Expect Error    *ausente*    Clicar E Aguardar Endpoints    id=ausente    GET /item

Validacao antes do clique
    Run Keyword And Expect Error    *pelo menos um endpoint*    Clicar E Aguardar Endpoints    id=executar
    Run Keyword And Expect Error    *inválido*    Clicar E Aguardar Endpoints    id=executar    GET /item 999
    Run Keyword And Expect Error    *inválido*    Clicar E Aguardar Endpoints    id=executar    GET item
    Run Keyword And Expect Error    *ambíguo*    Clicar E Aguardar Endpoints    id=executar    GET /item    GET /item
    Run Keyword And Expect Error    *ambíguo*    Clicar E Aguardar Endpoints    id=executar    GET /item    GET ${BASE}/item
    Element Text Should Be    id=contador    0

Primeira requisicao prevalece
    Cenario    primeira
    Run Keyword And Expect Error    *HTTP 500*    Clicar E Aguardar Endpoints    id=executar    GET /item

Isolamento na mesma sessao
    Cenario    repetir
    Run Keyword And Expect Error    *HTTP 500*    Clicar E Aguardar Endpoints    id=executar    GET /item
    Conferir Limpeza
    Clicar E Aguardar Endpoints    id=executar    GET ${BASE}/item 200
    Element Text Should Be    id=contador    2

*** Keywords ***
Abrir Ambiente
    ${url}=    Iniciar Servidor Local
    Set Suite Variable    ${BASE}    ${url}
    Register Keyword To Run On Failure    NONE
    Open Browser    ${BASE}    ${BROWSER}

Fechar Ambiente
    TRY
        Close All Browsers
    FINALLY
        Parar Servidor Local
    END

Conferir Limpeza
    ${ok}=    Execute Javascript    return window.limpo();
    Should Be True    ${ok}

Cenario
    [Arguments]    ${nome}
    Execute Javascript    window.cenario = arguments[0];    ARGUMENTS    ${nome}
