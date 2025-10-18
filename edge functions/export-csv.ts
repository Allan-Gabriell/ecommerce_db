// Para fazer uso desta função você deve seguir os seguintes comando na sua máquina: 
//       (linux)
//           - FUNCTION_URL="https://ffubrrogguwiayrrchcn.supabase.co/functions/v1/export-csv"
//           - CLIENT_ID="<ID DO SEU CLIENTE>"
//           - ORDER_ID="<ID DO PEDIDO>"
//           - curl -X GET   "${FUNCTION_URL}?client_id=${CLIENT_ID}&order_id=${ORDER_ID}"   -o "pedido_${ORDER_ID}_prod.csv"
//       (Windows)
//           - $FUNCTION_URL = "https://ffubrrogguwiayrrchcn.supabase.co/functions/v1/export-csv"
//           - $CLIENT_ID = "<ID DO SEU CLIENTE>"
//           - $ORDER_ID="<ID DO PEDIDO>"
//           - Invoke-WebRequest -Uri "$FUNCTION_URL?client_id=$CLIENT_ID&order_id=$ORDER_ID" -OutFile "pedido_${ORDER_ID}_prod.csv"
import { createClient } from "npm:@supabase/supabase-js";
const SUPABASE_URL = Deno.env.get("SUPABASE_URL");
const SUPABASE_SERVICE_ROLE_KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
const supabaseAdmin = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY);
function toCsvString(data, fields, separator) {
  const headers = fields.map((f)=>f.header).join(separator);
  const rows = data.map((item)=>{
    return fields.map((f)=>{
      const value = item[f.key] !== null && item[f.key] !== undefined ? String(item[f.key]) : '';
      return value;
    }).join(separator);
  }).join('\n');
  return headers + '\n' + rows;
}
Deno.serve(async (req)=>{
  const { searchParams } = new URL(req.url);
  const clientId = searchParams.get('client_id');
  const orderId = searchParams.get('order_id');
  if (!clientId || !orderId) {
    return new Response(JSON.stringify({
      error: "Parâmetros 'client_id' (UUID) e 'order_id' são obrigatórios."
    }), {
      status: 400,
      headers: {
        "Content-Type": "application/json"
      }
    });
  }
  try {
    const { data: order, error } = await supabaseAdmin.from('ordered').select(`
        ordered_id,
        ordered_date,
        total_ordered,
        ordered_item (
          quantity,
          product (
            product_name,
            product_price
          )
        )
      `).eq('ordered_id', orderId).eq('client_id', clientId).single();
    if (error || !order) {
      console.error("Erro na busca ou pedido não encontrado/não pertence ao cliente:", error?.message);
      return new Response(JSON.stringify({
        error: `Pedido ${orderId} não encontrado ou acesso negado para o cliente ${clientId}.`
      }), {
        status: 404,
        headers: {
          "Content-Type": "application/json"
        }
      });
    }
    const csvData = order.ordered_item.map((item)=>({
        pedido_id: order.ordered_id,
        data_pedido: new Date(order.ordered_date).toLocaleDateString('pt-BR'),
        produto: item.product.product_name,
        preco_unitario: item.product.product_price,
        quantidade: item.quantity,
        subtotal: (item.quantity * item.product.product_price).toFixed(2)
      }));
    if (csvData.length === 0) {
      return new Response("Pedido sem itens.", {
        status: 404
      });
    }
    const fields = [
      {
        key: "pedido_id",
        header: "ID do Pedido"
      },
      {
        key: "data_pedido",
        header: "Data do Pedido"
      },
      {
        key: "produto",
        header: "Produto"
      },
      {
        key: "preco_unitario",
        header: "Preço Unitário"
      },
      {
        key: "quantidade",
        header: "Quantidade"
      },
      {
        key: "subtotal",
        header: "Subtotal"
      }
    ];
    const csvString = toCsvString(csvData, fields, ';');
    return new Response(csvString, {
      status: 200,
      headers: {
        "Content-Type": "text/csv; charset=utf-8",
        "Content-Disposition": `attachment; filename="pedido_${orderId}_cliente_${clientId.substring(0, 4)}.csv"`
      }
    });
  } catch (err) {
    console.error("Erro interno catastrófico na função CSV:", err);
    return new Response(JSON.stringify({
      error: "Erro interno do servidor. Falha na lógica ou na conexão."
    }), {
      status: 500,
      headers: {
        "Content-Type": "application/json"
      }
    });
  }
});
