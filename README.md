# Projeto de Banco de Dados para E-commerce no Supabase

Este projeto contém o esquema de banco de dados, funções, gatilhos e políticas de segurança para um aplicativo de e-commerce desenvolvido na plataforma Supabase.

## Filosofia do Projeto

O ideal por trás deste projeto é fornecer uma base de código simples, clara e de fácil entendimento para um sistema de e-commerce. Todo o banco de dados, bem como o sistema que contempla as nossas edge functions, foi projetado com a simplicidade em mente, para que qualquer pessoa que venha a estudar a implementação possa compreendê-la facilmente.

## Visão Geral do Projeto

Este repositório foi projetado para fornecer uma base sólida para a construção de um aplicativo de e-commerce. Ele inclui:

*   **Esquema de Tabela:** Tabelas para produtos, pedidos, usuários e muito mais.
*   **Funções e Gatilhos:** Lógica de banco de dados para automatizar tarefas como cálculo de totais de pedidos e atualização de carimbos de data/hora.
*   **Segurança em Nível de Linha (RLS):** Políticas para garantir que os usuários só possam acessar e modificar os dados que lhes são permitidos.
*   **Visualizações (Views):** Consultas pré-construídas para simplificar o acesso a dados comumente necessários.
*   **Funções de Borda (Edge Functions):** Funções do lado do servidor para tarefas como exportar dados e enviar e-mails.

## Estrutura do Projeto

```
├── 📁 edge functions/
│   ├── 📄 export-csv.ts
│   └── 📄 send-email.ts
├── 🗄️ create_table.sql
├── 🗄️ functions_and_triggers.sql
├── 🗄️ rls_policy.sql
└── 🗄️ views.sql
```

*   `create_table.sql`: A escolha de um banco de dados relacional simples foi feita para exibir as funcionalidades esperadas no projeto. Cada tabela é implementada de forma eficiente, buscando trazer os dados essenciais e necessários para uma primeira implementação de um banco de dados simples para um e-commerce.
*   `functions_and_triggers.sql`: As funções e gatilhos foram implementados com o intuito de agilizar e automatizar tarefas importantes não somente para o banco de dados, mas para a API como um todo, pois é nesta seção que se encontra a função responsável pelo envio de e-mails para os nossos clientes.
*   `rls_policy.sql`: As Políticas de Segurança em Nível de Linha (RLS) são desenvolvidas com o intuito de proteger dados sensíveis e privados de cada cliente. Por meio do `client_id`, o cliente só tem acesso restrito às suas informações, não sendo possível visualizar informações de demais clientes, nem mesmo consultar informações importantes de pedidos de outros clientes e nem modificar deliberadamente as informações do banco de dados.
*   `views.sql`: As nossas views foram implementadas com o intuito de trazer consultas de alta relevância e que agilizem o processo de análise de dados.
*   `edge functions/`: Contém o código TypeScript para as Funções de Borda do Supabase.

## Políticas de Segurança em Nível de Linha (RLS) em Detalhes

As políticas de RLS são um recurso de segurança do PostgreSQL que permite controlar o acesso aos dados em um nível de linha. Em nosso projeto, usamos o RLS para garantir que os clientes só possam acessar e manipular seus próprios dados.

### Tabela `client`

*   **`customers can view their own data`**: Garante que um cliente possa visualizar apenas seus próprios dados na tabela `client`.
    *   **Por quê?** Para garantir a privacidade e a segurança dos dados do cliente, impedindo que um cliente acesse as informações de outro.
*   **`customers can insert their own data`**: Permite que um cliente insira seus próprios dados na tabela `client`.
    *   **Por quê?** Para permitir que novos clientes se cadastrem no sistema.
*   **`customers can update their own data`**: Permite que um cliente atualize apenas seus próprios dados na tabela `client`.
    *   **Por quê?** Para permitir que os clientes atualizem suas próprias informações, sem a necessidade de intervenção de um administrador.

### Tabela `ordered`

*   **`allow insert ordered`**: Permite que um usuário autenticado insira um novo pedido.
    *   **Por quê?** Para permitir que clientes autenticados possam realizar novos pedidos e impedir não autenticados.
*   **`clients only see their orders`**: Garante que um cliente possa ver apenas seus próprios pedidos na tabela `ordered`.
    *   **Por quê?** Para garantir que um cliente possa ver apenas o histórico de seus próprios pedidos, protegendo a privacidade de suas compras.

### Tabela `ordered_item`

*   **`clients only see items of their orders`**: Garante que um cliente possa ver apenas os itens de seus próprios pedidos.
    *   **Por quê?** Para garantir que um cliente possa ver apenas os itens de seus próprios pedidos, mantendo a confidencialidade dos detalhes da compra.
*   **`allow insert ordered item`**: Permite que um cliente insira itens em seus próprios pedidos.
    *   **Por quê?** Para permitir que os clientes adicionem produtos aos seus carrinhos de compras (pedidos).

### Tabela `product`

*   **`allow view products`**: Permite que qualquer pessoa (autenticada ou não) visualize os produtos.
    *   **Por quê?** Para permitir que qualquer cliente, mesmo que não esteja autenticado, possa ver os produtos disponíveis para compra.
*   **`deny all management to customers`**: Impede que usuários autenticados (clientes) realizem operações de escrita (inserir, atualizar, excluir) na tabela `product`.
    *   **Por quê?** Para impedir que clientes modifiquem, adicionem ou removam produtos do catálogo, uma ação que deve ser restrita aos administradores do sistema.

## Configuração do Supabase

Para implantar este projeto em sua instância do Supabase, siga estas etapas:

1.  **Crie um novo projeto no Supabase:** Se ainda não o fez, crie uma nova conta e um novo projeto em [supabase.com](https://supabase.com).

2.  **Execute os scripts SQL:** Execute os scripts SQL na ordem correta no Editor de SQL do seu projeto Supabase.

    *   Vá para o **Editor de SQL** no painel do seu projeto Supabase.
    *   Copie e cole o conteúdo de `create_table.sql` no editor e execute-o.
    *   Faça o mesmo para `views.sql`.
    *   Em seguida, execute o conteúdo de `functions_and_triggers.sql`.
    *   Finalmente, execute `rls_policy.sql` para aplicar as políticas de segurança.


## Funções de Borda (Edge Functions)

**IMPORTANTE:** Para que as funções de borda funcionem corretamente, você deve desabilitar a opção "Verify JWT with legacy secret" nas configurações da sua função no painel do Supabase. Além disso, certifique-se de que os nomes dos arquivos das funções de borda no supabase correspondam exatamente aos nomes dos arquivos no repositório do GitHub (`export-csv.ts` e `send-email.ts`).

### `export-csv.ts`

**Para que serve?**

Esta função de borda permite exportar os detalhes de um pedido específico para um arquivo CSV. Isso é útil para gerar relatórios, para fins de contabilidade ou para compartilhar dados de pedidos em um formato universalmente aceito.

**Como funciona?**

A função recebe um `client_id` e um `order_id` como parâmetros de consulta. Ela então usa o cliente de administração do Supabase para consultar o banco de dados e obter os detalhes do pedido, incluindo os itens do pedido e os detalhes do produto. Se o pedido for encontrado e pertencer ao cliente especificado, a função gera uma string CSV com os dados do pedido e a retorna como um arquivo para download.

**Como usar:**

Você pode chamar esta função de borda usando um cliente HTTP como o `curl` ou o `Invoke-WebRequest` do PowerShell.

**Linux/macOS (usando `curl`):**

```bash
FUNCTION_URL="https://<SEU_PROJETO_REF>.supabase.co/functions/v1/export-csv"
CLIENT_ID="<ID DO SEU CLIENTE>"
ORDER_ID="<ID DO PEDIDO>"
curl -X GET   "${FUNCTION_URL}?client_id=${CLIENT_ID}&order_id=${ORDER_ID}"   -o "pedido_${ORDER_ID}_prod.csv"
```

**Windows (usando PowerShell):**

```powershell
$FUNCTION_URL = "https://<SEU_PROJETO_REF>.supabase.co/functions/v1/export-csv"
$CLIENT_ID = "<ID DO SEU CLIENTE>"
$ORDER_ID="<ID DO PEDIDO>"
Invoke-WebRequest -Uri "$FUNCTION_URL?client_id=$CLIENT_ID&order_id=$ORDER_ID" -OutFile "pedido_${ORDER_ID}_prod.csv"
```

### `send-email.ts`

**Para que serve?**

Esta função de borda envia um e-mail de confirmação para um cliente quando o status do seu pedido muda para 'confirmado'. Isso fornece feedback imediato ao cliente e melhora a experiência do usuário.

**Como funciona?**

Esta função é projetada para ser acionada por um webhook do Supabase que monitora as alterações na tabela `ordered`. Quando um pedido é atualizado e seu status se torna `confirmed`, o webhook aciona esta função. A função então obtém os detalhes do cliente (nome e e-mail) e envia um e-mail de confirmação usando a API do Resend.

**Como configurar e usar:**

1.  **Crie uma conta no Resend:** Você precisará de uma conta no [Resend](https://resend.com/) para enviar e-mails.
2.  **Obtenha uma chave de API do Resend:** Gere uma chave de API no painel do Resend.
3.  **Adicione a chave de API aos segredos do Supabase:** Armazene sua chave de API do Resend como um segredo no seu projeto Supabase com o nome `RESEND_API_KEY`.
4.  **Cadastre um e-mail de teste:** Como você estará executando em um ambiente de teste, cadastre um e-mail de cliente que corresponda ao e-mail que você cadastrou e verificou no Resend.

Depois de configurado, sempre que o status de um pedido for atualizado para `confirmed`, automaticamente a função `send-email` será ativada, e seu cliente receberá um e-mail de confirmação.
## Schema do Banco de Dados
![supabase-schema-ffubrrogguwiayrrchcn.png](supabase-schema-ffubrrogguwiayrrchcn.png)
