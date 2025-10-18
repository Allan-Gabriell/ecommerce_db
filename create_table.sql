-- Declaração da tabela cliente
CREATE TABLE client (
  client_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  client_name VARCHAR(100) NOT NULL,
  client_email VARCHAR(100) NOT NULL UNIQUE
);

-- Declaração da tabela produto
CREATE TABLE product (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    product_price NUMERIC(10,2) NOT NULL,
    product_stock INT DEFAULT 0 NOT NULL
);

-- Declaração da tabela pedido
CREATE TABLE ordered (
  ordered_id SERIAL PRIMARY key,
  client_id UUID NOT NULL,
  ordered_date TIMESTAMP DEFAULT CURRENT_DATE NOT NULL,
  total_ordered NUMERIC(10,2) DEFAULT 0 NOT NULL,
  status_ordered VARCHAR(50) DEFAULT 'pending' NOT NULL,
  FOREIGN KEY (client_id) REFERENCES client(client_id)
);

-- Declaração da tabela item pedido

CREATE TABLE ordered_item(
  ordered_item_id SERIAL PRIMARY key,
  ordered_id INT NOT NULL,
  product_id INT NOT NULL,
  quantity INT NOT NULL,
  FOREIGN KEY (ordered_id) REFERENCES ordered(ordered_id),
  FOREIGN KEY (product_id) REFERENCES product(product_id)
);