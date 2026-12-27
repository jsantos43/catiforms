import type { NextFunction, Request, Response } from 'express';
import { env } from '../config/env.js';
import { Unauthorized } from '../errors/index.js';
import type { LoginData } from '../schemas/Auth.js';
import Service from '../services/Auth.js';

const refreshCookiePath = () => `${env.apiPublicPath}/auth`;

// `Secure` só quando o acesso é por HTTPS: em HTTP o navegador descartaria os cookies.
const setAuthCookies = (
  req: Pick<Request, 'secure'>,
  res: Response,
  tokens: { accessToken: string; refreshToken: string },
) => {
  res.cookie('accessToken', tokens.accessToken, {
    httpOnly: true,
    secure: req.secure,
    sameSite: 'lax',
    path: env.apiPublicPath,
    maxAge: env.accessTokenTtl * 1000,
  });

  res.cookie('refreshToken', tokens.refreshToken, {
    httpOnly: true,
    secure: req.secure,
    sameSite: 'lax',
    path: refreshCookiePath(),
    maxAge: env.refreshTokenTtl * 1000,
  });
};

const clearAuthCookies = (res: Response) => {
  res.clearCookie('accessToken', { path: env.apiPublicPath });
  res.clearCookie('refreshToken', { path: refreshCookiePath() });
};

class Auth {
  static async login(
    req: Request<Record<string, string>, unknown, LoginData>,
    res: Response,
    next: NextFunction,
  ) {
    try {
      const { user, accessToken, refreshToken } = await Service.login(
        req.body.username,
        req.body.password,
      );

      setAuthCookies(req, res, { accessToken, refreshToken });

      return res.status(200).json({ success: true, user });
    } catch (err) {
      return next(err);
    }
  }

  static async refresh(req: Request, res: Response, next: NextFunction) {
    try {
      const tokens = await Service.refresh(req.cookies?.['refreshToken']);

      setAuthCookies(req, res, tokens);

      return res.status(200).json({ success: true });
    } catch (err) {
      clearAuthCookies(res);
      return next(err);
    }
  }

  static async logout(req: Request, res: Response, next: NextFunction) {
    try {
      if (!req.user || req.sessionVersion === undefined) throw new Unauthorized();

      await Service.logout(req.user.id, req.sessionVersion);
      clearAuthCookies(res);

      return res.status(200).json({ success: true });
    } catch (err) {
      return next(err);
    }
  }
}

export default Auth;
