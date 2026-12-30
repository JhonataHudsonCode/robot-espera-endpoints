*** Settings ***
Library    br.robot.EndpointWait

*** Variables ***
${TIMEOUT_ENDPOINTS}    30s

*** Keywords ***
Clicar E Aguardar Endpoints
    [Documentation]    Usa Execute Javascript e Click Element da biblioteca de automação da suíte.
    [Arguments]    ${locator}    @{endpoints}    ${timeout}=${TIMEOUT_ENDPOINTS}
    Should Not Be Empty    ${endpoints}    Informe pelo menos um endpoint.
    ${limite}=    Validar Espera    ${timeout}
    ${resultado}=    Monitorar Clique    ${locator}    ${limite}    @{endpoints}
    [Return]    ${resultado}

Monitorar Clique
    [Arguments]    ${locator}    ${limite}    @{endpoints}
    [Teardown]    Run Keyword And Ignore Error    Execute Javascript    window.__rfEsperaApi?.encerrar();
    ${script}=    Montar Script Monitor    @{endpoints}
    ${nomes}=    Execute Javascript    ${script}
    Log    Aguardando endpoints (${limite} ms) - ${nomes}    console=yes
    Click Element    ${locator}
    ${resultado}=    Aguardar Respostas    ${limite}
    Log    ${resultado}    console=yes
    Should Start With    ${resultado}    OK |    msg=${resultado}    values=False
    [Return]    ${resultado}

Aguardar Respostas
    [Arguments]    ${limite}
    ${inicio}=    Agora Ms
    ${script_ler}=    Script Ler Monitor
    FOR    ${_}    IN RANGE    1000000
        ${ok}    ${leitura}=    Run Keyword And Ignore Error    Execute Javascript    ${script_ler}
        IF    '${ok}' == 'FAIL'
            Return From Keyword    ERRO | Falha no WebDriver (${leitura})
        END
        ${final}=    Proximo Passo    ${leitura}    ${inicio}    ${limite}
        Return From Keyword If    $final is not None    ${final}
    END


Get-ChildItem -Path target -Recurse -Include "monitor.js","EndpointWait.class" | Select-Object FullName

Get-ChildItem -Recurse -Filter "monitor.js" | Select-Object FullName



Get-ChildItem "$env:USERPROFILE\.continue" -File |
    Select-String -Pattern "alwaysUseProxy|continue-proxy|model-proxy" |
    Select-Object Path, LineNumber


    $secure = Read-Host "Informe sua API Key" -AsSecureString

$token = [pscredential]::new("token", $secure).GetNetworkCredential().Password

$headers = @{
    Authorization = "Bearer $token"
}

$body = @{
    model = "gemma-4-31b-it"
    messages = @(
        @{ role = "user"; content = "Ola" }
    )
    max_tokens = 50
    stream = $false
} | ConvertTo-Json -Depth 5

Invoke-RestMethod `
    -Uri "https://ai4devs.group.echonet/api/v1/chat/completions" `
    -Method Post `
    -Headers $headers `
    -ContentType "application/json" `


-not [string]::IsNullOrWhiteSpace($token)

Invoke-RestMethod `
    -Uri "https://ai4devs.group.echonet/api/v1/models" `
    -Headers $headers `
    -Method Get


$body = @{
    model = "gemma-4-31b-it"
    messages = @(
        @{ role = "user"; content = "Hello" }
    )
} | ConvertTo-Json -Depth 10

Invoke-RestMethod `
    -Uri "https://ai4devs.group.echonet/api/v1/chat/completions" `
    -Headers $headers `
    -Method Post `
    -ContentType "application/json" `
    -Body $body

$body = @{
    model = "gemma-4-31b-it"
    messages = @(
        @{ role = "user"; content = "Hello" }
    )
    stream = $true
    max_tokens = 50
} | ConvertTo-Json -Depth 5

$response = Invoke-WebRequest `
    -Uri "https://ai4devs.group.echonet/api/v1/chat/completions" `
    -Method Post `
    -Headers $headers `
    -ContentType "application/json" `
    -Body $body `
    -UseBasicParsing `
    -TimeoutSec 45

$response.Content



Get-Content "$env:USERPROFILE\.continue\logs\core.log" -Tail 20 -Wait


[System.Net.WebRequest]::GetSystemWebProxy().GetProxy(
    [uri]"https://ai4devs.group.echonet"


$idea = (Get-Process idea64 | Select-Object -First 1).Path

$env:HTTP_PROXY = "http://mcproxy2:8080"
$env:HTTPS_PROXY = "http://mcproxy2:8080"

Start-Process -FilePath $idea