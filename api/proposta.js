// Link da proposta para o cliente: /api/proposta?id=<uuid>
// Lê a proposta salva no Supabase e devolve a página pronta (gerada por
// proposta-moderna.js). Aberto pelo link, o WhatsApp manda para o navegador do
// celular, onde a capa animada funciona; o arquivo HTML anexado não anima.
const htmlPropostaModerna = require('../proposta-moderna.js');

// Mesmos valores padrão do index.html (chave publicável do Supabase: é pública por natureza).
const SUPABASE_URL = process.env.SUPABASE_URL || 'https://zfoatchkgfkilfymtyli.supabase.co';
const SUPABASE_KEY = process.env.SUPABASE_KEY || 'sb_publishable_jlMgcpLUuLam23t0ZZW_rg_pRDQgqi-';

const pagina = (titulo, texto, status) => `<!DOCTYPE html><html lang="pt-BR"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><meta name="robots" content="noindex"><title>${titulo}</title>
<style>body{margin:0;min-height:100vh;display:grid;place-items:center;background:#211D19;color:#F7F4EE;font:16px/1.6 system-ui,sans-serif;text-align:center;padding:24px}h1{font:400 32px Georgia,serif;margin:0 0 8px}p{color:#D9CDBA;margin:0}</style></head>
<body><div><h1>${titulo}</h1><p>${texto}</p><p style="margin-top:18px">Alpha Planejados · (31) 99772-7693</p></div></body></html>`;

module.exports = async (req, res) => {
  const id = String((req.query && req.query.id) || '').trim();
  res.setHeader('Content-Type', 'text/html; charset=utf-8');
  res.setHeader('X-Robots-Tag', 'noindex');

  if (!/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(id)) {
    res.status(404).send(pagina('Proposta não encontrada', 'Confira se o link foi copiado inteiro.'));
    return;
  }

  try {
    const r = await fetch(`${SUPABASE_URL}/rest/v1/propostas?id=eq.${id}&select=dados,cliente_nome,updated_at,created_at`, {
      headers: { apikey: SUPABASE_KEY, Accept: 'application/json' }
    });
    if (!r.ok) throw new Error('Supabase ' + r.status);
    const linhas = await r.json();
    if (!linhas.length) {
      res.status(404).send(pagina('Proposta não encontrada', 'Ela pode ter sido removida. Fale com a gente para receber uma nova.'));
      return;
    }
    const p = linhas[0];
    const dados = Object.assign({}, p.dados || {});
    if (!dados.cliente) dados.cliente = p.cliente_nome;
    const base = `https://${req.headers['x-forwarded-host'] || req.headers.host}`;

    // A capa e um video que toca sozinho, servido por este mesmo deploy.
    // A sequencia de quadros exigia JavaScript para pintar o canvas e por isso
    // nao aparecia nas previas de arquivo do celular; <video autoplay> nao exige.
    const html = htmlPropostaModerna(dados, {
      emitidaEm: p.updated_at || p.created_at,
      video: `${base}/proposta-midia/`,
      imagemOg: `${base}/proposta-og.jpg`
    });
    // Curto de propósito: se a proposta for corrigida no sistema, o link mostra a versão nova.
    res.setHeader('Cache-Control', 'public, s-maxage=60, stale-while-revalidate=300');
    res.status(200).send(html);
  } catch (e) {
    res.status(502).send(pagina('Não foi possível abrir a proposta agora', 'Tente de novo em alguns instantes.'));
  }
};
