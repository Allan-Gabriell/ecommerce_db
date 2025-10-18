-- Views para consultas de forma eficiente

-- Lista todos os pedidos com as informações do cliente
CREATE OR REPLACE VIEW view_client_ordereds AS
SELECT
  o.ordered_id,
  c.client_name,
  c.client_email,
  o.ordered_date,
  o.total_ordered,
  o.status_ordered
FROM ordered o
JOIN client c ON o.client_id = c.client_id;

-- Exibe todos os itens do pedido inclindo, quantidade e totais parciais

CREATE OR REPLACE VIEW view_ordered_details AS
SELECT 
  o.ordered_id,
  c.client_name,
  p.product_name,
  oi.quantity,
  p.product_price,
  (oi.quantity * p.product_price) AS subtotal,
  o.total_ordered,
  o.status_ordered,
  o.ordered_date
FROM ordered_item oi
JOIN ordered o ON oi.ordered_id = o.ordered_id
JOIN client c ON o.client_id = c.client_id
JOIN product p ON oi.product_id = p.product_id;

-- Exibe o total de vendas e quantidade vendida por produto

CREATE OR REPLACE VIEW view_product_sales AS 
SELECT
  p.product_id,
  p.product_name,
  SUM(oi.quantity) AS total_quantity_sold,
  SUM(oi.quantity * p.product_price) AS total_revenue
FROM product p
JOIN ordered_item oi ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name;

-- Exibe apenas pedidos pendentes

CREATE OR REPLACE VIEW view_pending_ordered AS
SELECT 
  o.ordered_id,
  c.client_name,
  o.ordered_date,
  o.total_ordered,
  o.status_orderedselect * from  view_product_sales;

FROM ordered o
JOIN client c ON o.client_id = c.client_id
WHERE o.status_ordered = 'pending';

-- Exibe apenas pedidos confirmados

CREATE OR REPLACE VIEW view_confirmed_ordered AS
SELECT 
  o.ordered_id,
  c.client_name,
  o.ordered_date,
  o.total_ordered,
  o.status_ordered
FROM ordered o
JOIN client c ON o.client_id = c.client_id
WHERE o.status_ordered = 'confirmed';

-- Exibe estoque atual e indica produtos sem estoque

CREATE OR REPLACE VIEW view_stock_overview AS
SELECT 
  product_id,
  product_name,
  product_price,
  product_stock,
  CASE 
    WHEN product_stock = 0 THEN 'out of stock'
    WHEN product_stock < 15 THEN 'low stock'
    ELSE 'available'
  END AS stock_status
FROM product;

-- Uso das views

select * from  view_client_ordereds;

select * from  view_ordered_details;

select * from  view_product_sales;

select * from  view_pending_ordered;

select * from  view_confirmed_ordered;

select * from view_stock_overview;