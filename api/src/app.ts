import cookieParser from 'cookie-parser';
import express from 'express';
import handleError from './middlewares/handleError.js';
import handleNotFound from './middlewares/handleNotFound.js';
import routes from './routes/index.js';

const app = express();

// O HTTPS termina no nginx, que avisa o protocolo original pelo X-Forwarded-Proto.
// Só é aceito de proxies na própria máquina ou em rede privada (como a do Docker).
app.set('trust proxy', ['loopback', 'linklocal', 'uniquelocal']);

app.use(express.json(), cookieParser());

routes(app);
app.use(handleNotFound);
app.use(handleError);

export default app;
