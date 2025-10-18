-- Triggers e Funções

-- Calcula o total do pedido 
CREATE OR REPLACE FUNCTION update_ordered_total()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE ordered
  SET total_ordered = COALESCE((
    SELECT SUM(oi.quantity * p.product_price)
    FROM ordered_item oi
    JOIN product p ON oi.product_id = p.product_id
    WHERE oi.ordered_id = COALESCE(NEW.ordered_id, OLD.ordered_id)
  ), 0)
  WHERE ordered_id = COALESCE(NEW.ordered_id, OLD.ordered_id);

  RETURN NULL;
END
$$ LANGUAGE plpgsql;

-- Trigger que automatiza a função update_ordered_total
CREATE TRIGGER trg_update_ordered_total
AFTER INSERT OR UPDATE OR DELETE
ON ordered_item
FOR EACH ROW
EXECUTE FUNCTION update_ordered_total();


-- Função que ajusta o status do pedido
CREATE OR REPLACE FUNCTION public.check_and_update_order_status()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.total_ordered > 0 AND NEW.status_ordered = 'pending' THEN
        UPDATE ordered
        SET status_ordered = 'confirmed'
        WHERE ordered_id = NEW.ordered_id;
    ELSIF NEW.total_ordered = 0 AND NEW.status_ordered <> 'pending' THEN
        UPDATE ordered
        SET status_ordered = 'pending'
        WHERE ordered_id = NEW.ordered_id;
    END IF;

    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

-- Trigger que automatiza a função check_and_update_order_status
CREATE TRIGGER trg_check_and_update_status
AFTER UPDATE OF total_ordered
ON ordered
FOR EACH ROW
WHEN (NEW.total_ordered IS DISTINCT FROM OLD.total_ordered)
EXECUTE FUNCTION public.check_and_update_order_status();


-- Função que chama a edge function do send-email
CREATE OR REPLACE FUNCTION notify_edge_function()
RETURNS trigger AS $$
DECLARE
    edge_function_url TEXT := 'https://ffubrrogguwiayrrchcn.supabase.co/functions/v1/send-email';
    payload JSONB := jsonb_build_object(
        'record', row_to_json(NEW)
    );
BEGIN
    IF NEW.status_ordered = 'confirmed' AND OLD.status_ordered <> 'confirmed' THEN
        PERFORM net.http_post(
            url := edge_function_url,
            body := payload,
            headers := jsonb_build_object('Content-Type', 'application/json')
        );
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger que automatiza a função notify_edge_function
DROP TRIGGER IF EXISTS trg_webhook_email_notification ON ordered;
CREATE TRIGGER trg_webhook_email_notification
AFTER UPDATE ON ordered
FOR EACH ROW
WHEN (NEW.status_ordered IS DISTINCT FROM OLD.status_ordered)
EXECUTE FUNCTION notify_edge_function();

-- Função para atualizar o estoque ao adicionar um item no pedido
CREATE OR REPLACE FUNCTION update_product_stock()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE product
  SET product_stock = product_stock - NEW.quantity
  WHERE product_id = NEW.product_id;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger que chama a função após inserir um item no pedido
CREATE TRIGGER trg_update_product_stock
AFTER INSERT ON ordered_item
FOR EACH ROW
EXECUTE FUNCTION update_product_stock();
