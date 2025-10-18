-- Implementação de Row-Level Security

ALTER TABLE client ENABLE ROW LEVEL SECURITY;

-- Permite que o cliente veja apenas seu próprio 
CREATE POLICY "customers can view their own data"
ON client
FOR SELECT
TO authenticated
USING (client_id = auth.uid());

-- Permite que o cliente insira seu próprio registro
CREATE POLICY "customers can insert their own data"
ON client
FOR INSERT
TO authenticated
WITH CHECK (client_id = auth.uid());

-- Permite que o cliente atualize apenas seu próprio registro 
CREATE POLICY "customers can update their own data"
ON client
FOR UPDATE
TO authenticated
USING (client_id = auth.uid()); 

-- Para a tabela de pedidos

ALTER TABLE ordered ENABLE ROW LEVEL SECURITY;

-- Permite o cadastro de pedido somente se o usuário estiver autenticado
CREATE POLICY "allow insert ordered" ON ordered
FOR INSERT
TO authenticated
WITH CHECK (client_id = auth.uid());

-- Permite que o cliente veja seus próprios pedidos
CREATE POLICY "clients only see their orders" ON ordered
FOR SELECT
TO authenticated
USING (client_id = auth.uid());

-- Para a tabela Pedido item

ALTER TABLE ordered_item ENABLE ROW LEVEL SECURITY;

-- Permite que o cliente veja os itens se o pedido for dele 
CREATE POLICY "clients only see items of their orders" ON ordered_item
FOR SELECT
TO authenticated
USING (
    ordered_id IN (
        SELECT ordered_id
        FROM ordered
        WHERE client_id = auth.uid()
    )
);

-- Permite a inserção de itens se o pedido for dele
CREATE POLICY "allow insert ordered item" ON ordered_item
FOR INSERT
TO authenticated
WITH CHECK (
    ordered_id IN (
        SELECT ordered_id
        FROM ordered
        WHERE client_id = auth.uid()
    )
);

-- Para a tabela Produtos

ALTER TABLE product ENABLE ROW LEVEL SECURITY;

-- Permite que todos (autênticados ou não) vejam os produtos
CREATE POLICY "allow view products" ON product
FOR SELECT
TO public
USING (TRUE);

-- Nega operações de escrita para usuários comuns
CREATE POLICY "deny all management to customers" ON product
FOR ALL
TO authenticated
USING (FALSE);