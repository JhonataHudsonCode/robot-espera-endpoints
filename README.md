# Espera de endpoints com Robot Framework

Pacote independente para Python, Robot Framework 7 e SeleniumLibrary. O projeto de destino com Java/Maven não foi fornecido. Não há pom.xml nem vínculo com o Pulso. A versão 4.28.1 do exemplo fornecido é do Selenium. O arquivo requirements.txt define faixas de versões, não versões validadas neste computador.

## Executar no Windows

Com Python e Edge instalados, abra o PowerShell nesta pasta e execute:

```powershell
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe -m robot -d results/edge tests/endpoints.robot
.\.venv\Scripts\python.exe -m robot -v BROWSER:chrome -d results/chrome tests/endpoints.robot
```

O servidor de teste abre uma porta local temporária em 127.0.0.1 e fecha ao terminar a suíte. Disponibilize o driver correspondente no PATH ou permita que o Selenium Manager o obtenha. Consulte log.html, report.html e output.xml em cada pasta de resultados.

## Integração

Copie commons, elements e pages mantendo os caminhos. A suíte de destino deve abrir uma sessão com SeleniumLibrary antes de usar a Page. Substitua os seletores e rotas pelos do sistema. Não mantenha um segundo clique.

```robotframework
*** Settings ***
Resource    ../commons/commons.resource
Resource    ../elements/demo.resource

*** Keywords ***
Salvar Sinistro
    ${resumo}=    Clicar E Aguardar Endpoints
    ...    ${BTN_SALVAR}
    ...    POST /api/sinistro 201
    ...    GET /api/documentos
    ...    timeout=45s
    RETURN    ${resumo}
```

Uma célula por rota, com espaço simples entre método, alvo e status. Sem status, vale 2xx. URLs absolutas restringem a origem. Use caminhos sem parâmetros, fragmentos, dados pessoais ou credenciais. O Robot pode registrar argumentos informados na suíte. O monitor não registra os parâmetros das requisições observadas.

A espera usa um prazo global de 30 s após o clique, com consultas a cada 200 ms. O resumo vai para o console e o relatório. O Python usa o driver ativo para interromper imediatamente em erros de sessão. O JavaScript é lido do disco e precisa acompanhar a resource. Este pacote não é compatível diretamente com Robot 4 ou com um driver externo à SeleniumLibrary.

O monitor considera a primeira requisição correspondente após o clique no documento atual. Requisições de fundo iguais podem coincidir. Outros frames, workers e funções salvas anteriormente podem escapar. Navegar pode apagar o monitor. O status do fetch pode chegar antes do corpo. Aguarde também o elemento necessário na Page, como em Pesquisar Clientes.
