import app from './app.js';
import { env } from './config/env.js';
import withWeb from './web.js';

const server = env.webDir
  ? withWeb(app, { dir: env.webDir, basePath: env.basePath, apiPath: env.apiPublicPath })
  : app;

server.listen(env.port, () => {
  console.log(`\x1b[32m${`✔ CatiForms API rodando em http://localhost:${env.port}`}\x1b[0m`);
});
