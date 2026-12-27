// CLI do Prisma só com os comandos do ORM, usado na imagem de produção:
//   node orm-cli.js db update
// O pacote `prisma` completo traz mais de 1 GB de dependências de cloud que não usamos.
import { runOrmBin } from '@prisma/orm-toolchain/cli';

await runOrmBin();
