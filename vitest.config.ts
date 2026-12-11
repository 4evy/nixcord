import { defineConfig } from 'vitest/config';

export default defineConfig({
  // Vitest's fork pool uses Node IPC behavior Bun does not implement
  test: { pool: 'threads' },
});
