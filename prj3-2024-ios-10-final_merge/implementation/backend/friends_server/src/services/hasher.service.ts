import bcrypt from 'bcrypt';
import {ServiceError} from '../errors/service-error.error';
export class Hasher {
  private saltRounds: number = 8;

  async hashPassword(password: string): Promise<string> {
    const hashed = await bcrypt.hash(password, this.saltRounds);
    return hashed;
  }
  async comparePassword(
    password: string,
    hashedPassword: string,
  ): Promise<boolean> {
    return bcrypt.compare(password, hashedPassword);
  }

  async checkPassword(password: string, hashedPassword: string) {
    if (!(await bcrypt.compare(password, hashedPassword))) {
      throw ServiceError.INVALID_PASSWORD;
    }
  }
}
