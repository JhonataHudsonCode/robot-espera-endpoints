# Espera de endpoints com Robot Framework e Java 11

A keyword Clicar E Aguardar Endpoints usa o WebDriver aberto pela suíte.
A biblioteca de espera e o servidor local são Java 11. O monitor JavaScript roda no navegador.
O exemplo Maven usa o JAR do Robot Framework 4.1.2, que incorpora Jython.
Não é necessário instalar Python, pip ou SeleniumLibrary. A versão 4.28.1 é do Selenium Java.

## Executar a demonstração

Use o JDK 11, Maven 3.9 e Edge ou Chrome. Confirme o JDK em uso com
`mvn -version`. Configure o driver correspondente no PATH ou permita que
o Selenium Manager obtenha o executável. A primeira execução precisa de acesso
aos artefatos do Maven Central.

```sh
mvn clean test-compile
mvn verify
mvn verify -Dbrowser=chrome
```

O primeiro comando compila. A suíte roda na fase integration-test de verify.
Edge é o padrão. Os relatórios ficam em target/robot. Cada execução usa a mesma
pasta de relatórios. A demonstração abre um servidor em 127.0.0.1 numa porta
temporária, cria um navegador sem janela e fecha ambos no fim da suíte.

## Usar em uma Page

Exemplo em pages/demo.resource, com o caminho relativo à Page:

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
    [Return]    ${resumo}
```

## Integrar no projeto Java existente

1. Inclua src/main/java/br/robot/EndpointWait.java e commons/commons.resource.
   Empacote commons/monitor.js no classpath como /commons/monitor.js, conforme
   o bloco resources do pom.xml. A biblioteca usa JavascriptExecutor do Selenium.
2. Mantenha a biblioteca que a suíte já usa para Click Element. Exponha a keyword
   Get Webdriver devolvendo o objeto WebDriver Java ativo que implementa JavascriptExecutor.
   Se o getter tiver outro nome, ajuste essa chamada em commons.resource.
   O clique e o monitor precisam usar o mesmo driver, janela e frame.
3. Substitua o clique da Page pela keyword. Use uma célula por rota, com espaço
   simples entre método, alvo e status. Sem status, aceita 2xx. Uma URL absoluta
   também restringe a origem. Troque os IDs e rotas pelos do sistema.
4. DemoBrowser, tests/demo.html e a configuração de execução do exemplo servem
   apenas para a demonstração. A biblioteca da suíte real deve fornecer seus
   próprios seletores e a espera de interface usada na Page.

## Comportamento e limites

A captura começa no clique e considera a primeira chamada de cada rota. A espera
após o clique usa 30s por padrão e aceita timeout em ms, s ou m. Só o estado
pendente é consultado novamente, em intervalos de até 200 ms. O log distingue
rotas não iniciadas e em andamento. Use rotas sem dados pessoais, credenciais ou
parâmetros, pois o Robot pode registrar os argumentos da suíte.

Requisições de fundo iguais podem coincidir. Outros frames, workers e funções
salvas anteriormente podem escapar. Navegar pode apagar o monitor. O status do
fetch pode chegar antes do corpo. Mantenha uma espera pelo elemento renderizado
quando necessário, como em Pesquisar Clientes.
