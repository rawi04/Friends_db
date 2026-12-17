import {BindingScope, injectable} from '@loopback/core';
import {repository} from '@loopback/repository';
import {HttpErrors} from '@loopback/rest';
import * as jwt from 'jsonwebtoken';
import {v4 as uuidv4} from 'uuid';
import {FriendsUser} from '../models';
import {FriendsUserRepository} from '../repositories';

@injectable({scope: BindingScope.TRANSIENT})
export class JwtService {
  private get secret(): string {
    // A hard-coded secret would let anyone forge tokens, so it must be set
    const secret = process.env.JWT_SECRET;
    if (!secret) {
      throw new HttpErrors.InternalServerError('JWT_SECRET is not set');
    }
    return secret;
  }

  constructor(
    @repository(FriendsUserRepository)
    private userRepository: FriendsUserRepository,
  ) {}

  async generateToken(friendsUser: FriendsUser): Promise<string> {
    const payload = await this.generatePayload(friendsUser);
    const token = jwt.sign(payload, this.secret);
    return token;
  }

  async verifyToken(token: string, userId?: number) {
    try {
      const decoded = jwt.verify(token, this.secret) as jwt.JwtPayload;

      if (userId !== undefined && decoded.sub !== String(userId)) {
        throw new HttpErrors.Unauthorized('Unauthorized - wrong subject');
      }

      return decoded;
    } catch (error) {
      if (error instanceof jwt.TokenExpiredError) {
        console.log(error);
        throw new HttpErrors.Unauthorized('Token is expired');
      } else if (error instanceof jwt.JsonWebTokenError) {
        console.log(error);
        throw new HttpErrors.Unauthorized('Token is invalid');
      } else {
        console.log(error);
        throw new HttpErrors.Unauthorized('You are not authorized');
      }
    }
  }

  async refreshToken(token: string): Promise<string> {
    const decodedToken = await this.verifyToken(token);
    const userId = Number(decodedToken.sub);
    const user: FriendsUser = await this.userRepository.findById(userId);
    return this.generateToken(user);
  }

  async generatePayload(friendsUser: FriendsUser): Promise<jwt.JwtPayload> {
    const oneHourInSeconds = 60 * 60;
    const expirationTime = Math.floor(Date.now() / 1000) + oneHourInSeconds;

    return {
      iss: 'https://friendsfinderapp.com',
      exp: expirationTime,
      sub: String(friendsUser.id),
      iat: Math.floor(Date.now() / 1000),
      jti: uuidv4(),
    };
  }
}
