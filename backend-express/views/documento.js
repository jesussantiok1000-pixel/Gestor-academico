// Plantilla base de los documentos imprimibles (boleta y acta). HTML estático,
// sin scripts en línea: el botón de impresión usa /js/imprimir.js.
const entities = { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' };
const escape = (value) => String(value ?? '').replace(/[&<>"']/g, (char) => entities[char]);
const grade = (value) => (value === null || value === undefined ? '—' : Number(value).toFixed(2));
const date = (value) => new Intl.DateTimeFormat('es-PE', { dateStyle: 'long', timeZone: 'America/Lima' }).format(value ? new Date(value) : new Date());

function documento({ titulo, subtitulo, contenido, institucion }) {
  const nombre = institucion?.nombre ?? 'ERP Académico';
  const logo = institucion?.logo_personalizado ? '/api/institucion/logo' : '/media/logo-erp.webp';
  return `<!doctype html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${escape(titulo)} · ${escape(nombre)}</title>
<style>
  :root { --ink: #182639; --muted: #53637a; --line: #cfd9e6; --accent: #204ca4; }
  * { box-sizing: border-box; }
  body { margin: 0; padding: 32px; color: var(--ink); font: 14px/1.5 "Segoe UI", system-ui, sans-serif; background: #f4f7fb; }
  .sheet { max-width: 960px; margin: 0 auto; padding: 36px 40px; background: white; border: 1px solid var(--line); border-radius: 10px; }
  header { display: flex; justify-content: space-between; gap: 20px; align-items: flex-start; border-bottom: 3px solid var(--accent); padding-bottom: 16px; margin-bottom: 22px; }
  .brand { font-size: 22px; font-weight: 800; letter-spacing: -.03em; }
  .brand img { display: block; width: 170px; max-width: 100%; height: 44px; object-fit: contain; object-position: left; margin-bottom: 4px; }
  .brand small { display: block; font-size: 12px; font-weight: 500; color: var(--muted); letter-spacing: 0; }
  h1 { margin: 0; font-size: 20px; text-align: right; }
  h1 small { display: block; font-size: 13px; font-weight: 500; color: var(--muted); }
  h2 { font-size: 15px; margin: 26px 0 8px; }
  dl { display: grid; grid-template-columns: repeat(auto-fit, minmax(180px, 1fr)); gap: 10px 20px; margin: 0; }
  dt { color: var(--muted); font-size: 12px; }
  dd { margin: 0; font-weight: 600; }
  table { width: 100%; border-collapse: collapse; margin-top: 8px; }
  th, td { border: 1px solid var(--line); padding: 7px 9px; text-align: left; }
  th { background: #edf3fa; font-size: 12px; }
  td.num, th.num { text-align: right; white-space: nowrap; }
  .ok { color: #13684f; font-weight: 700; }
  .bad { color: #9a2b33; font-weight: 700; }
  .muted { color: var(--muted); }
  .totals { display: flex; flex-wrap: wrap; gap: 12px; margin-top: 18px; }
  .totals div { flex: 1 1 160px; border: 1px solid var(--line); border-radius: 8px; padding: 10px 14px; }
  .totals b { display: block; font-size: 20px; }
  .signatures { display: flex; gap: 60px; margin-top: 70px; }
  .signatures div { flex: 1; border-top: 1px solid var(--ink); padding-top: 6px; text-align: center; font-size: 12px; }
  footer { margin-top: 30px; color: var(--muted); font-size: 11px; display: flex; justify-content: space-between; }
  .toolbar { max-width: 960px; margin: 0 auto 14px; text-align: right; }
  .toolbar button { font: inherit; font-weight: 700; color: white; background: var(--accent); border: 0; border-radius: 7px; padding: 9px 16px; cursor: pointer; }
  @media print {
    body { background: white; padding: 0; }
    .sheet { border: 0; padding: 0; }
    .toolbar { display: none; }
  }
</style>
</head>
<body>
<div class="toolbar"><button type="button" id="imprimir">Imprimir o guardar PDF</button></div>
<main class="sheet">
  <header>
    <div class="brand"><img src="${logo}" alt="">${escape(nombre)}<small>Sistema de gestión académica</small></div>
    <h1>${escape(titulo)}<small>${escape(subtitulo)}</small></h1>
  </header>
  ${contenido}
  <footer><span>Documento generado por el servicio de reportes (Express.js).</span><span>Emitido el ${escape(date())}</span></footer>
</main>
<script src="/js/imprimir.js"></script>
</body>
</html>`;
}

module.exports = { date, documento, escape, grade };
