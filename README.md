# PlaybookAIssistant

Assistente de IA para Salesforce que integra com n8n para fornecer respostas automáticas sobre processos operacionais, para auxiliar usuários Salesforce durante as tarefas diárias. Esse assistente é utilizado através de um componente Lightning Web Component (LWC).

---

## Índice

- [Sobre o Projeto](#sobre-o-projeto)
- [Arquitetura do Componente](#arquitetura-do-componente)
- [Pré-requisitos](#pré-requisitos)
- [Como Clonar e Configurar](#como-clonar-e-configurar)
- [Configuração da Org Salesforce](#configuração-da-org-salesforce)
- [Como Utilizar o Componente](#como-utilizar-o-componente)
- [Estrutura do Projeto](#estrutura-do-projeto)
- [Desenvolvimento](#desenvolvimento)

---

## Sobre o Projeto

O **PlaybookAIssistant** é uma solução Salesforce que permite aos usuários fazer perguntas sobre processos de atendimento ao cliente e receber respostas automatizadas através de integração com workflows n8n, que realiza a consulta em uma base de conhecimento plugada ao n8n, como forma de automatizar a geração de respostas e facilitar as consultas de dúvidas operacionais. O componente apresenta uma interface amigável de chat diretamente nas páginas do Salesforce, o que garante que o usuário não precise alternar entre novas abas ou sistemas, garantindo eficiência e agilidade no dia a dia.

### Principais Funcionalidades

- Interface de chat intuitiva em Lightning Web Component
- Integração com n8n para processamento de IA
- Suporte a Rich Text nas respostas
- Gerenciamento de credenciais via Custom Metadata Type
- Tratamento robusto de erros e logging
- Disponível em Record Pages, App Pages e Home Pages

---

## Arquitetura do Componente

### 1. Classe Apex: `N8nHttpClient`

**Localização:** `force-app/main/default/classes/N8nHttpClient.cls`

Esta classe é responsável pela comunicação HTTP com o servidor n8n.

#### Funcionalidade Principal

```apex
@AuraEnabled
public static String sendRequest(String prompt)
```

- **Entrada:** Recebe a pergunta do usuário (prompt)
- **Processo:**
  1. Recupera credenciais do n8n do Custom Metadata Type `N8nCredential__mdt`
  2. Constrói requisição HTTP POST com o prompt no corpo
  3. Envia a requisição para o endpoint n8n configurado
  4. Valida a resposta HTTP (espera status 200)
  5. Retorna o corpo da resposta em formato JSON
- **Saída:** String JSON com a resposta do n8n

#### Métodos Auxiliares

| Método | Descrição |
|--------|-----------|
| `getConfiguration()` | Busca credenciais do Custom Metadata (`AuthRequest`) |
| `buildHttpRequest()` | Monta objeto HttpRequest com headers e corpo JSON |
| `buildRequestBody()` | Cria payload JSON com campo `agentAnswer` |
| `executeRequest()` | Executa a requisição HTTP |
| `handleResponse()` | Valida status 200, lança exceção em caso de erro |
| `logError()` | Registra erros detalhados no debug log |

#### Configuração Necessária

A classe espera um Custom Metadata Type chamado `N8nCredential__mdt` com um registro nomeado `AuthRequest` contendo:
- **Url__c**: URL base do servidor n8n
- **Path__c**: Caminho do endpoint/webhook
- **Timeout__c** (opcional): Timeout em milissegundos (padrão: 120000ms)

---

### 2. Lightning Web Component: `playbookAIssistantTool`

**Localização:** `force-app/main/default/lwc/playbookAIssistantTool/`

Este componente fornece a interface de usuário para interação com o assistente de IA.

#### Estrutura de Arquivos

```
playbookAIssistantTool/
├── playbookAIssistantTool.js         # Lógica do componente
├── playbookAIssistantTool.html       # Template/UI
├── playbookAIssistantTool.css        # Estilos customizados
├── playbookAIssistantTool.js-meta.xml # Configuração de exposição
└── __tests__/
    └── playbookAIssistantTool.test.js # Testes unitários
```

#### Propriedades Reativas

| Propriedade | Tipo | Descrição |
|-------------|------|-----------|
| `prompt` | String | Armazena a pergunta digitada pelo usuário |
| `response` | String | Armazena a resposta recebida do n8n |
| `isLoading` | Boolean | Controla o estado de carregamento |

#### Fluxo de Execução

1. **Entrada do Usuário:** `handlePromptChange(event)`
   - Captura o texto digitado no campo de input
   - Atualiza a propriedade `prompt`

2. **Envio da Pergunta:** `handleClick()`
   - Valida se o prompt não está vazio
   - Ativa o estado de loading (`isLoading = true`)
   - Chama método Apex `N8nHttpClient.sendRequest(prompt)`
   - Processa a resposta através de `parseResponse()`
   - Exibe toast de sucesso
   - Desativa loading e limpa o campo de input

3. **Processamento da Resposta:** `parseResponse(result)`
   - Tenta fazer parse do JSON retornado
   - Espera formato de array: `[{"agentAnswer": "resposta aqui"}]`
   - Extrai o campo `agentAnswer` do primeiro elemento
   - Fallback para resultado bruto se parsing falhar

4. **Tratamento de Erros:** `handleError(error)`
   - Loga erro no console
   - Extrai mensagem de erro do objeto Apex exception
   - Exibe toast de erro
   - Mostra mensagem de erro na interface

#### Componentes Salesforce Utilizados

- **lightning-card**: Container principal com título
- **lightning-input**: Campo de texto para entrada do prompt
- **lightning-button**: Botão "Enviar"
- **lightning-spinner**: Indicador de carregamento
- **lightning-formatted-rich-text**: Exibição da resposta com suporte a rich text

#### Estilos Customizados

```css
.custom-chat-message_outbound {
  border-radius: 10px;
  background-color: #0070d2;  /* Azul Salesforce */
  color: white;
  align-self: flex-end;
}
```

---

## Pré-requisitos

Antes de começar, certifique-se de ter instalado:

1. **Node.js** (versão 18 ou superior)
   - Download: https://nodejs.org/

2. **Salesforce CLI** (sf ou sfdx)
   ```bash
   npm install -g @salesforce/cli
   ```

3. **Git**
   - Download: https://git-scm.com/

4. **Visual Studio Code** (recomendado)
   - Download: https://code.visualstudio.com/
   - Extensão: Salesforce Extension Pack

5. **Acesso a uma Org Salesforce**
   - Developer Edition, Sandbox ou Scratch Org

6. **Servidor n8n configurado** (para integração funcionar)
   - URL e webhook endpoint configurados

---

## Como Clonar e Configurar

### 1. Clonar o Repositório

```bash
# Clone o repositório
git clone <URL_DO_REPOSITORIO>

# Entre no diretório do projeto
cd PlaybookAIssistant
```

### 2. Instalar Dependências

```bash
# Instalar dependências NPM para desenvolvimento
npm install
```

### 3. Autenticar na Org Salesforce

Você pode usar uma Scratch Org ou uma Sandbox/Developer Org:

#### Opção A: Criar Scratch Org (Desenvolvimento)

```bash
# Criar scratch org com duração de 7 dias
sf org create scratch -f config/project-scratch-def.json -a PlaybookAssistant -d 7

# Definir como org padrão
sf config set target-org PlaybookAssistant
```

#### Opção B: Conectar a Sandbox/Developer Org

```bash
# Autenticar com uma org existente
sf org login web -a MyOrgAlias

# Definir como org padrão
sf config set target-org MyOrgAlias
```

### 4. Deploy do Código

```bash
# Deploy de todo o código fonte
sf project deploy start -d force-app/main/default

# OU usando manifest (package.xml)
sf project deploy start -x manifest/package.xml
```

### 5. Verificar Deploy

```bash
# Verificar status do deploy
sf project deploy report

# Abrir a org
sf org open
```

---

## Configuração da Org Salesforce

### 1. Criar Custom Metadata Type

Navegue para **Setup → Custom Metadata Types → New Custom Metadata Type**

**Configurações:**

- **Label:** N8n Credential
- **Plural Label:** N8n Credentials
- **Object Name:** N8nCredential
- **API Name:** N8nCredential__mdt

**Campos Customizados:**

| Field Label | Field Name | Data Type | Length |
|-------------|------------|-----------|--------|
| URL | Url__c | Text | 255 |
| Path | Path__c | Text | 255 |
| Timeout | Timeout__c | Number | 18,0 |

### 2. Criar Registro de Custom Metadata

Navegue para **Setup → Custom Metadata Types → N8n Credentials → Manage Records → New**

**Valores:**

- **Label:** AuthRequest
- **N8n Credential Name:** AuthRequest
- **URL:** `https://seu-servidor-n8n.com` (URL base do n8n)
- **Path:** `/webhook/seu-endpoint` (caminho do webhook)
- **Timeout:** `120000` (opcional, padrão 120 segundos)

### 3. Configurar Remote Site Settings

Navegue para **Setup → Remote Site Settings → New Remote Site**

**Configurações:**

- **Remote Site Name:** n8n_server
- **Remote Site URL:** `https://seu-servidor-n8n.com`
- **Active:** ✓ (marcado)
- **Description:** Permite comunicação com servidor n8n

---

## Como Utilizar o Componente

### 1. Adicionar à Lightning Page

1. Navegue para qualquer página Lightning (Home, App ou Record Page)
2. Clique no ícone de engrenagem → **Edit Page**
3. No Lightning App Builder, localize o componente **playbookAIssistantTool** no painel de componentes
4. Arraste o componente para a área desejada da página
5. Clique em **Save**
6. Clique em **Activate** (se necessário) e defina como padrão da organização/app/perfil

### 2. Usar o Assistente

1. Na página Lightning, localize o card **"Dúvidas no processo? Pergunte ao PA!"**
2. Digite sua pergunta no campo **Prompt**
3. Clique no botão **Enviar**
4. Aguarde o processamento (spinner de loading aparecerá)
5. A resposta será exibida na seção **Resposta do PA:**

### 3. Exemplo de Uso

**Pergunta:**
```
Como devo proceder quando um cliente solicita reembolso?
```

**Resposta esperada:**
```
Para processar um reembolso, siga estes passos:
1. Verifique a política de reembolso aplicável
2. Valide o prazo de solicitação
3. Confirme o método de pagamento original
4. Preencha o formulário de autorização...
```

---

## Estrutura do Projeto

```
PlaybookAIssistant/
│
├── force-app/main/default/          # Código fonte principal
│   ├── classes/                     # Classes Apex
│   │   ├── N8nHttpClient.cls        # Cliente HTTP para n8n
│   │   └── N8nHttpClient.cls-meta.xml
│   │
│   └── lwc/                         # Lightning Web Components
│       └── playbookAIssistantTool/  # Componente principal
│           ├── playbookAIssistantTool.js
│           ├── playbookAIssistantTool.html
│           ├── playbookAIssistantTool.css
│           ├── playbookAIssistantTool.js-meta.xml
│           └── __tests__/
│               └── playbookAIssistantTool.test.js
│
├── manifest/
│   └── package.xml                  # Manifest de deploy
│
├── config/
│   └── project-scratch-def.json     # Definição de scratch org
│
├── scripts/                         # Scripts auxiliares
│   ├── apex/hello.apex              # Exemplo Apex
│   └── soql/account.soql            # Exemplo SOQL
│
├── sfdx-project.json                # Configuração SFDX
├── package.json                     # Dependências NPM
├── jest.config.js                   # Configuração de testes
├── eslint.config.js                 # Linting
├── .prettierrc                      # Formatação de código
└── README.md                        # Este arquivo
```

---

## Desenvolvimento

### Executar Testes

```bash
# Executar todos os testes
npm test

# Executar testes em modo watch
npm run test:unit:watch

# Gerar relatório de cobertura
npm run test:unit:coverage
```

### Linting e Formatação

```bash
# Verificar problemas de linting
npm run lint

# Verificar formatação
npm run prettier:verify

# Formatar automaticamente todos os arquivos
npm run prettier
```

### Scripts Disponíveis

| Comando | Descrição |
|---------|-----------|
| `npm run lint` | Executa ESLint em todos os arquivos |
| `npm test` | Executa testes Jest |
| `npm run test:unit:debug` | Executa testes em modo debug |
| `npm run prettier` | Formata código com Prettier |
| `npm run prettier:verify` | Verifica se código está formatado |

### Deploy Incremental

```bash
# Deploy de um componente específico
sf project deploy start -m LightningComponentBundle:playbookAIssistantTool

# Deploy de uma classe específica
sf project deploy start -m ApexClass:N8nHttpClient
```

### Visualizar Logs

```bash
# Ver logs da org
sf apex tail log

# Ver logs de debug específicos
sf apex get log --log-id <LOG_ID>
```

---

## Configuração do n8n

Para que a integração funcione completamente, você precisa configurar um workflow n8n que:

1. **Receba requisições POST** no endpoint configurado
2. **Processe o campo** `agentAnswer` do body JSON
3. **Execute a lógica de IA/processamento** (GPT, Claude, ou outra IA)
4. **Retorne array JSON** no formato:
   ```json
   [
     {
       "agentAnswer": "Sua resposta aqui com suporte a rich text"
     }
   ]
   ```

---

## Troubleshooting

### Erro: "Unauthorized endpoint"

**Solução:** Verifique se você adicionou o Remote Site Settings corretamente em Setup.

### Erro: "Custom metadata not found"

**Solução:** Certifique-se de que o registro `AuthRequest` existe no Custom Metadata Type `N8nCredential__mdt`.

### Componente não aparece no App Builder

**Solução:** Verifique se o componente está com `isExposed=true` no arquivo `js-meta.xml` e se o deploy foi bem-sucedido.

### Timeout nas requisições

**Solução:** Aumente o valor do campo `Timeout__c` no Custom Metadata (valor em milissegundos).

---

## Versões

- **API Salesforce:** 64.0 (Summer '24)
- **Node.js:** ≥ 18.x
- **Salesforce CLI:** Latest

---

## Licença

Este projeto está licenciado sob a **MIT License** - veja o arquivo [LICENSE](LICENSE) para mais detalhes.

A MIT License permite que você:
- ✅ Use comercialmente
- ✅ Modifique o código
- ✅ Distribua
- ✅ Use privativamente

A única exigência é manter o aviso de copyright e a licença em todas as cópias.

---

## Possíveis evoluções

- [ ] Adicionar histórico de conversas
- [ ] Permitir exportar a conversa
- [ ] Implementar testes unitários completos
- [ ] Suporte a anexos/imagens
- [ ] Tradução para outros idiomas
