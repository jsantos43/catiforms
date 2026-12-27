import path from 'node:path';
import express, { type Express } from 'express';

type WebOptions = {
  dir: string;
  basePath: string;
  apiPath: string;
};

// Em produção um único servidor atende tudo: a API em <base>/api e o front-end no restante.
// Em desenvolvimento o Vite faz esse papel.
const withWeb = (api: Express, { dir, basePath, apiPath }: WebOptions) => {
  const server = express();
  const web = express.Router();

  server.disable('x-powered-by');
  server.use(apiPath, api);

  // Os arquivos de /assets têm hash no nome, então podem ficar em cache para sempre.
  web.use(
    '/assets',
    express.static(path.join(dir, 'assets'), { immutable: true, maxAge: '1y', fallthrough: false }),
  );
  web.use(express.static(dir, { cacheControl: false, setHeaders: noCache }));

  // As rotas do React são resolvidas no navegador, sempre a partir do index.html.
  web.get('/{*path}', (req, res) => {
    noCache(res);
    res.sendFile('index.html', { root: dir, cacheControl: false });
  });

  server.use(basePath || '/', web);

  return server;
};

const noCache = (res: { setHeader: (name: string, value: string) => unknown }) => {
  res.setHeader('Cache-Control', 'no-cache');
};

export default withWeb;
