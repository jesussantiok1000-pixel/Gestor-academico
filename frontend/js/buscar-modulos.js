import { $, escape, icon } from './vista.js';

const normalize = (value) => value.normalize('NFD').replace(/\p{Diacritic}/gu, '').toLowerCase();

export function bindModuleSearch(modules) {
  const button = $('#open-navigation-search');
  const dialog = $('#navigation-search');
  const field = $('#navigation-query');
  const list = $('#navigation-results');
  const empty = $('#navigation-empty');

  function render() {
    const query = normalize(field.value.trim());
    const matches = modules.filter(({ label, group }) => normalize(`${label} ${group}`).includes(query));
    empty.hidden = matches.length > 0;
    list.innerHTML = matches.map(({ key, item, label, group }) => `
      <li><a href="#${key}" class="navigation-result">
        <span class="result-icon">${icon(item.icon)}</span>
        <span>${escape(label)}${group ? `<small>${escape(group)}</small>` : ''}</span>
        ${icon('arrow-up-right')}
      </a></li>`).join('');
  }

  function open() {
    if (dialog.open || document.querySelector('dialog[open]')) return;
    field.value = '';
    render();
    dialog.showModal();
    field.focus();
  }

  button.addEventListener('click', open);
  $('[data-close]', dialog).addEventListener('click', () => dialog.close());
  list.addEventListener('click', (event) => { if (event.target.closest('a')) dialog.close(); });
  field.addEventListener('input', render);
  dialog.addEventListener('keydown', (event) => {
    const links = Array.from(list.querySelectorAll('a'));
    if (!links.length) return;
    if (event.key === 'Enter' && event.target === field) {
      event.preventDefault();
      links[0].click();
    }
    if (event.key === 'ArrowDown' || event.key === 'ArrowUp') {
      event.preventDefault();
      const index = links.indexOf(document.activeElement);
      const next = index < 0 ? (event.key === 'ArrowDown' ? 0 : links.length - 1)
        : (index + (event.key === 'ArrowDown' ? 1 : -1) + links.length) % links.length;
      links[next].focus();
    }
  });

  document.addEventListener('keydown', (event) => {
    if ((event.ctrlKey || event.metaKey) && event.key.toLowerCase() === 'k' && !event.altKey) {
      if (document.querySelector('dialog[open]:not(#navigation-search)')) return;
      event.preventDefault();
      open();
    }
  });
}
