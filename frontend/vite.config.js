import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'
import { nodePolyfills } from 'vite-plugin-node-polyfills'

// https://vite.dev/config/
export default defineConfig({
  plugins: [
    react(),
    nodePolyfills({
      globals: {
        Buffer: true,
        global: true,
        process: true,
      },
      protocolImports: true,
    }),
  ],
  build: {
    rollupOptions: {
      output: {
        manualChunks(id) {
          if (id.includes('node_modules')) {
            if (id.includes('snarkjs')) {
              return 'snarkjs';
            }
            if (id.includes('circomlibjs') || id.includes('ffjavascript')) {
              return 'crypto-core';
            }
            return 'vendor';
          }
        }
      }
    }
  }
})
