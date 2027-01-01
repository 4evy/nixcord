import './app.css';
import { mount } from 'svelte';
import App from './App.svelte';

mount(App, {
  target: document.getElementById('app')!,
});

function revealSection(initial = false) {
  const target = document.getElementById(location.hash.slice(1));
  if (!target) return;

  const guide = target.closest<HTMLDetailsElement>('details[data-guide]');
  if (guide) guide.open = true;
  if (guide || initial) target.scrollIntoView({ behavior: 'instant' });
}

// The initial fragment predates the client-side headings
revealSection(true);
window.addEventListener('hashchange', () => revealSection());
