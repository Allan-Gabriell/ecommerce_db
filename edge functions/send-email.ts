// Para fazer uso desta função:
//     - Você precisar criar uma conta no resend api, esta será nossa api responsável pelo envio de emails;
//     - Você deve gerar uma api key e cadastrar na seção secrets do edge functions como RESEND_API_KEY;
//     - você deve cadastrar um pedido com um cliente com o mesmo e-mail cadastrado no resend por que estamos rodando no estado de teste
//     - Ao pedido trocar do estado peding para confirmed ele será enviado automaticamente;

import { createClient } from "npm:@supabase/supabase-js";
const supabaseAdmin = createClient(Deno.env.get("SUPABASE_URL"), Deno.env.get("SUPABASE_SERVICE_ROLE_KEY"));
const RESEND_API_KEY = Deno.env.get("RESEND_API_KEY");
if (!RESEND_API_KEY) throw new Error("RESEND_API_KEY não está definido");
async function enviarEmail(to, client_name, order_id, total_ordered) {
  const subject = `Confirmação do Pedido #${order_id}`;
  const html = `
    <p>Olá <strong>${client_name}</strong>,</p>
    <p>Seu pedido <strong>#${order_id}</strong> foi confirmado.</p>
    <p>Total: <strong>R$${total_ordered.toFixed(2)}</strong></p>
  `;
  const response = await fetch("https://api.resend.com/emails", {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      Authorization: `Bearer ${RESEND_API_KEY}`
    },
    body: JSON.stringify({
      from: "onboarding@resend.dev",
      to,
      subject,
      html
    })
  });
  const result = await response.json().catch(()=>({}));
  if (!response.ok) {
    console.error("Erro no Resend:", result);
    throw new Error(`Falha ao enviar e-mail: ${JSON.stringify(result)}`);
  }
  console.log("Resposta do Resend:", result);
}
Deno.serve(async (req)=>{
  try {
    const payload = await req.json();
    const order = payload.record;
    if (!order || order.status_ordered !== 'confirmed') {
      return new Response(JSON.stringify({
        success: true,
        message: "Evento ignorado."
      }), {
        status: 200
      });
    }
    const { ordered_id, client_id, total_ordered } = order;
    const { data: client, error: clientError } = await supabaseAdmin.from("client").select("client_name, client_email").eq("client_id", client_id).single();
    if (clientError || !client) {
      console.error("Cliente não encontrado ou erro na busca Admin:", clientError?.message || "Registro nulo.");
      return new Response(JSON.stringify({
        success: true,
        error: "Cliente não encontrado"
      }), {
        status: 200
      });
    }
    await enviarEmail(client.client_email, client.client_name, ordered_id, parseFloat(total_ordered));
    console.log(`E-mail de confirmação enviado para ${client.client_email}`);
    return new Response(JSON.stringify({
      success: true
    }), {
      headers: {
        "Content-Type": "application/json"
      }
    });
  } catch (err) {
    console.error("Erro na função:", err);
    return new Response(JSON.stringify({
      success: false,
      error: err.message
    }), {
      status: 500
    });
  }
});
