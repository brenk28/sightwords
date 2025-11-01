import type { CapacitorConfig } from '@capacitor/cli';

const config: CapacitorConfig = {
  appId: 'com.mysightwords.app',
  appName: 'MySightWords',
  // Vite outputs the client build into dist/public — point Capacitor to that directory
  webDir: 'dist/public'
};

export default config;
