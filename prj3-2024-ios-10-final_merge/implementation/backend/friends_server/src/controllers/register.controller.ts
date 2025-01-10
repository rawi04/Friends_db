import {inject} from '@loopback/core';
import {repository} from '@loopback/repository';
import {
  getModelSchemaRef,
  HttpErrors,
  post,
  requestBody,
  response,
} from '@loopback/rest';
import {RegisterRequest} from '../dtos/register/register_request.dto';
import {SettingsRequest} from '../dtos/settings_request.dto';
import {ServiceError} from '../errors/service-error.error';
import {FriendsUser, FriendsUserRelations, Settings} from '../models';
import {FriendsUserRepository, SettingsRepository} from '../repositories';
import {Hasher, Validator} from '../services';
import {JwtService} from '../services/jwt.service';

export class RegisterController {
  constructor(
    @repository(FriendsUserRepository)
    private friendsUserRepository: FriendsUserRepository,
    @repository(SettingsRepository)
    private settingsRepository: SettingsRepository,
    @inject('services.Validator') private validator: Validator,
    @inject('services.Hasher') private hasher: Hasher,
    @inject('services.JWT') private jwtService: JwtService,
  ) { }

  @post('/register')
  @response(201, {
    description: 'User registration succsefull',
    content: {'application/json': {schema: getModelSchemaRef(FriendsUser)}},
  })
  async create(
    @requestBody({
      content: {
        'application/json': {
          schema: getModelSchemaRef(RegisterRequest),
        },
      },
    })
    registerRequest: RegisterRequest,
  ): Promise<FriendsUser> {
    try {
      registerRequest = this.validator.validateRegister(registerRequest);
      registerRequest.password = await this.hasher.hashPassword(
        registerRequest.password,
      );
      return await this.friendsUserRepository.registerNewUser(registerRequest);
    } catch (error) {
      if (error instanceof ServiceError) {
        error.throwHttp();
      }
      throw error;
    }
  }

  async createSettings(userId: number): Promise<SettingsRequest> {
    let found: FriendsUser & FriendsUserRelations;

    try {
      found = await this.friendsUserRepository.findById(userId);
    } catch (error) {
      throw new HttpErrors.NotFound(
        'Unable to retrieve user from the database',
      );
    }

    const newSettings = await this.settingsRepository.create({
      friendsUserId: userId,
      canChangePassword: true,
    });
    const mappedSettings = this.mapSettingsToResponse(newSettings);

    return mappedSettings;
  }

  private mapSettingsToResponse(settings: Settings): SettingsRequest {
    return {
      userId: settings.friendsUserId,
      canChangePassword: settings.canChangePassword,
    };
  }
}
