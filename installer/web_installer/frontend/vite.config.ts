import { readFileSync } from 'node:fs'
import { fileURLToPath } from 'node:url'
import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'
import tailwindcss from '@tailwindcss/vite'

// Real bug found live (v4.49.0): App.tsx's installer VERSION constant was a
// hand-maintained string, correct only as of v4.5.0 and silently stale on
// every release since -- and EREZAGENT_VERSION, written from that constant
// into every fresh installer .env, is what docker-compose.yml's image tags
// (${EREZAGENT_VERSION}) actually pull. A stale constant here means
// a brand-new install silently runs a version many releases old. Read the
// single source of truth (installer/VERSION, the same file install.sh reads)
// at build time instead, so this can never drift out of sync again.
const installerVersion = readFileSync(
  fileURLToPath(new URL('../../VERSION', import.meta.url)),
  'utf-8'
).trim()

export default defineConfig({
  plugins: [react(), tailwindcss()],
  define: {
    __EREZAGENT_INSTALLER_VERSION__: JSON.stringify(installerVersion),
  },
  server: {
    port: 5173,
    // The installer backend accepts only its own Host and Origin (127.0.0.1 or
    // localhost on port 7373), so the dev proxy presents exactly those.
    proxy: {
      '/api': {
        target: 'http://localhost:7373',
        changeOrigin: true,
        headers: { Origin: 'http://localhost:7373' },
      },
    },
  },
  build: {
    outDir: 'dist',
    emptyOutDir: true,
  },
})
