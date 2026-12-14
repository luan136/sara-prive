
// SARA PRIVÉ - conexão inicial com Supabase

const supabaseClient = window.supabase.createClient(
  CONFIG.SUPABASE_URL,
  CONFIG.SUPABASE_ANON_KEY
);

// Cadastro de cliente
async function cadastrarCliente(nome, email, senha) {
  const { data, error } = await supabaseClient.auth.signUp({
    email,
    password: senha,
    options: {
      data: { nome }
    }
  });

  if (error) throw error;
  return data;
}

// Login
async function entrarCliente(email, senha) {
  const { data, error } = await supabaseClient.auth.signInWithPassword({
    email,
    password: senha
  });

  if (error) throw error;
  return data;
}

// Sair da conta
async function sairCliente() {
  const { error } = await supabaseClient.auth.signOut();
  if (error) throw error;
}

// Consultar pedidos do cliente conectado
async function consultarPedidos() {
  const { data, error } = await supabaseClient
    .from("orders")
    .select("*")
    .order("created_at", { ascending: false });

  if (error) throw error;
  return data;
}
